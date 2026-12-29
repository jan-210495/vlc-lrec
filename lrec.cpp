#ifdef _WIN32
#include <winsock2.h>
extern "C" int poll(struct pollfd *, unsigned, int);
#endif
#include <algorithm>
#include <cmath>
#include <map>
#include <memory>
#include <string>
#include <vector>
#include <zlib.h>
extern "C" {
#include <libavcodec/avcodec.h>
}
#include <vlc_common.h>
#include <vlc_demux.h>
#include <vlc_plugin.h>

static int Open(vlc_object_t *);
static void Close(vlc_object_t *);
vlc_module_begin() set_description("Linktivity LREC lecture player")
    set_capability("demux", 90) add_shortcut("lrec") set_callbacks(Open, Close)
        vlc_module_end()

            using Bytes = std::vector<uint8_t>;
static void check(bool ok) {
  if (!ok)
    throw "Invalid or unsupported LREC packet";
}
struct Update {
  int64_t sample;
  Bytes data;
};
struct Speaker {
  AVCodecContext *ctx = nullptr;
  int64_t cursor = -10000;
  ~Speaker() { avcodec_free_context(&ctx); }
};
struct demux_sys_t {
  es_out_id_t *audio = nullptr, *video = nullptr;
  int64_t pos = 0, end = 0;
  std::vector<int32_t> mix;
  std::map<std::string, Speaker> speakers;
  std::vector<Update> updates;
  size_t next = 0;
  unsigned w = 0, h = 0;
  uint32_t palette[256] = {};
  std::vector<uint32_t> pixels;
  Bytes scratch;
  AVPacket *packet = av_packet_alloc();
  AVFrame *frame = av_frame_alloc();
  ~demux_sys_t() {
    av_frame_free(&frame);
    av_packet_free(&packet);
  }
  void speech(int64_t start, const Bytes &b) {
    auto &s =
        speakers[std::string((const char *)b.data() + 20, b.size() - 297)];
    check(speakers.size() <= 128);
    if (!s.ctx) {
      auto codec = avcodec_find_decoder(AV_CODEC_ID_TRUESPEECH);
      check(codec);
      s.ctx = avcodec_alloc_context3(codec);
      check(s.ctx);
      s.ctx->sample_rate = 8000;
      s.ctx->block_align = 32;
#if LIBAVCODEC_VERSION_MAJOR >= 59
      av_channel_layout_default(&s.ctx->ch_layout, 1);
#else
      s.ctx->channels = 1;
#endif
      check(avcodec_open2(s.ctx, codec, nullptr) >= 0);
    }
    if (std::abs(s.cursor - start) > 480)
      s.cursor = start;
    if (mix.size() < size_t(s.cursor + 1920))
      mix.resize(s.cursor + 1920);
    av_packet_unref(packet);
    check(av_new_packet(packet, 256) == 0);
    memcpy(packet->data, b.data() + b.size() - 256, 256);
    check(avcodec_send_packet(s.ctx, packet) == 0);
    auto before = s.cursor;
    while (avcodec_receive_frame(s.ctx, frame) == 0) {
      check(frame->format == AV_SAMPLE_FMT_S16 &&
            frame->nb_samples <= 1920 - (s.cursor - before));
      auto samples = (int16_t *)frame->data[0];
      for (int i = 0; i < frame->nb_samples; i++)
        mix[s.cursor++] += samples[i];
    }
    check(s.cursor - before == 1920);
    end = std::max(end, start + 1920);
  }
  void load(stream_t *stream) {
    check(packet && frame);
    uint8_t head[13];
    size_t total = 0;
    for (;;) {
      auto n = vlc_stream_Read(stream, head, 13);
      if (!n)
        break;
      check(n == 13 && GetWLE(head + 8) == 1040 && GetQWLE(head) <= 14400000);
      int64_t t = GetQWLE(head) * 8;
      end = std::max(end, t);
      unsigned size = GetDWLE(head + 9) >> 8;
      total += size + 13;
      check(size >= 12 && total <= 256 * 1024 * 1024);
      Bytes b(size + 5);
      memcpy(b.data(), head + 8, 5);
      check(vlc_stream_Read(stream, b.data() + 5, size) == size);
      if (b[5] == 2 && b.size() >= 297 &&
          GetDWLE(b.data() + b.size() - 277) == 0x01100410)
        speech(t, b);
      if (b[5] != 3)
        continue;
      if (b[7] == 140 && b[16] == 11) {
        check(b.size() >= 25 && !w);
        w = GetDWLE(b.data() + 17);
        h = GetDWLE(b.data() + 21);
        check(w && h && w <= 4096 && h <= 4096);
      } else if (b[7] == 140 && b[16] == 2) {
        check(b.size() >= 1041 && updates.empty());
        for (int i = 0; i < 256; i++)
          palette[i] = GetDWLE(b.data() + 17 + i * 4) | 0xff000000;
      } else if (b[7] == 142) {
        check(updates.size() < 100000);
        updates.push_back({t, Bytes(b.begin() + 16, b.end())});
      }
    }
    check(w && !updates.empty() && !mix.empty());
    speakers.clear();
    mix.resize(end);
    pixels.resize(w * h);
    scratch.resize(w * h + 1024 * 1024);
    updates.front().sample = 0;
  }
  // Each screen packet is a sequence of indexed-color rectangles.
  void render() {
    while (next < updates.size() && updates[next].sample <= pos) {
      auto &data = updates[next++].data;
      uLongf len = scratch.size();
      check(uncompress(scratch.data(), &len, data.data(), data.size()) == Z_OK);
      for (size_t p = 0; p < len;) {
        check(len - p >= 21);
        auto q = scratch.data() + p;
        unsigned x = GetDWLE(q + 1), y = GetDWLE(q + 5), a = GetDWLE(q + 9),
                 b = GetDWLE(q + 13);
        p += 21;
        check(!*q && x <= w && y <= h && a <= w - x && b <= h - y &&
              a * b == GetDWLE(q + 17) && a * b <= len - p);
        for (unsigned j = 0; j < b; j++)
          for (unsigned i = 0; i < a; i++)
            pixels[(y + j) * w + x + i] = palette[scratch[p++]];
      }
    }
  }
};
static int Control(demux_t *d, int query, va_list args) {
  auto &s = *d->p_sys;
  int64_t target;
  switch (query) {
  case DEMUX_CAN_PAUSE:
  case DEMUX_CAN_SEEK:
  case DEMUX_CAN_CONTROL_PACE:
    *va_arg(args, bool *) = true;
    return VLC_SUCCESS;
  case DEMUX_SET_PAUSE_STATE:
    return VLC_SUCCESS;
  case DEMUX_GET_PTS_DELAY:
    *va_arg(args, int64_t *) = DEFAULT_PTS_DELAY;
    return VLC_SUCCESS;
  case DEMUX_GET_LENGTH:
    *va_arg(args, int64_t *) = s.end * 125;
    return VLC_SUCCESS;
  case DEMUX_GET_TIME:
    *va_arg(args, int64_t *) = s.pos * 125;
    return VLC_SUCCESS;
  case DEMUX_GET_POSITION:
    *va_arg(args, double *) = double(s.pos) / s.end;
    return VLC_SUCCESS;
  case DEMUX_SET_TIME:
    target = va_arg(args, int64_t) / 125;
    break;
  case DEMUX_SET_POSITION: {
    double f = va_arg(args, double);
    if (!(f >= 0 && f <= 1))
      return VLC_EGENERIC;
    target = f * s.end;
    break;
  }
  default:
    return VLC_EGENERIC;
  }
  if (target < s.pos) {
    s.next = 0;
    std::fill(s.pixels.begin(), s.pixels.end(), 0);
  }
  s.pos = std::clamp<int64_t>(target, 0, s.end);
  es_out_Control(d->out, ES_OUT_RESET_PCR);
  return VLC_SUCCESS;
}
static int Demux(demux_t *d) {
  auto &s = *d->p_sys;
  if (s.pos >= s.end)
    return 0;
  try {
    s.render();
  } catch (...) {
    msg_Err(d, "Invalid screen data");
    return -1;
  }
  auto pts = VLC_TS_0 + s.pos * 125;
  auto n = std::min<int64_t>(800, s.end - s.pos);
  es_out_SetPCR(d->out, pts);
  auto v = block_Alloc(s.pixels.size() * 4);
  if (!v)
    return -1;
  memcpy(v->p_buffer, s.pixels.data(), v->i_buffer);
  v->i_pts = v->i_dts = pts;
  v->i_length = n * 125;
  es_out_Send(d->out, s.video, v);
  auto a = block_Alloc(n * 2);
  if (!a)
    return -1;
  for (int i = 0; i < n; i++)
    ((int16_t *)a->p_buffer)[i] =
        std::clamp(s.mix[s.pos + i] * 2, -32768, 32767);
  a->i_nb_samples = n;
  a->i_pts = a->i_dts = pts;
  a->i_length = n * 125;
  es_out_Send(d->out, s.audio, a);
  s.pos += n;
  return 1;
}
static int Open(vlc_object_t *obj) {
  auto d = (demux_t *)obj;
  const uint8_t *p;
  // Decimal packet count and duration fields move the signature.
  auto n = vlc_stream_Peek(d->s, &p, 128);
  if (n < 35 || GetWLE(p + 8) != 1040 || p[13] != 8)
    return VLC_EGENERIC;
  size_t end = std::min<size_t>(n, 13 + (GetDWLE(p + 9) >> 8));
  size_t offset = 24;
  while (offset + 11 <= end &&
         (p[offset - 1] != 0 || memcmp(p + offset, "Linktivity", 11)))
    ++offset;
  if (offset + 11 > end) {
    msg_Warn(d, "Missing Linktivity signature in first packet");
    return VLC_EGENERIC;
  }
  msg_Dbg(d, "Linktivity signature at offset %zu", offset);
  try {
    auto s = std::make_unique<demux_sys_t>();
    s->load(d->s);
    es_format_t f;
    es_format_Init(&f, AUDIO_ES, VLC_CODEC_S16N);
    f.audio.i_rate = 8000;
    f.audio.i_channels = 1;
    f.audio.i_bitspersample = 16;
    f.audio.i_blockalign = 2;
    f.audio.i_physical_channels = AOUT_CHAN_CENTER;
    s->audio = es_out_Add(d->out, &f);
    es_format_Clean(&f);
    es_format_Init(&f, VIDEO_ES, VLC_CODEC_RGB32);
    video_format_Setup(&f.video, VLC_CODEC_RGB32, s->w, s->h, s->w, s->h, 1, 1);
    f.video.i_frame_rate = 10;
    f.video.i_frame_rate_base = 1;
    s->video = es_out_Add(d->out, &f);
    es_format_Clean(&f);
    check(s->audio && s->video);
    d->p_sys = s.release();
    d->pf_demux = Demux;
    d->pf_control = Control;
    return VLC_SUCCESS;
  } catch (...) {
    msg_Err(d, "Unsupported LREC or insufficient resources");
    return VLC_EGENERIC;
  }
}
static void Close(vlc_object_t *obj) { delete ((demux_t *)obj)->p_sys; }
