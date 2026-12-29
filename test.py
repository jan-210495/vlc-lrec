"""Optional headless integration check. Run with python3 test.py sample.lrec"""
import ctypes
import sys
import time
from pathlib import Path
import vlc

levels = []

@vlc.CallbackDecorators.AudioPlayCb
def capture(_, data, count, pts):
    samples = (ctypes.c_int16 * count).from_address(data)
    levels.append(max(map(abs, samples), default=0))

instance = vlc.Instance('--no-plugins-cache', '--vout=dummy', '--no-video-title-show')
player = instance.media_player_new()
player.audio_set_callbacks(capture, None, None, None, None, None)
player.audio_set_format('S16N', 8000, 1)
player.set_media(instance.media_new_path(str(Path(sys.argv[1]).resolve())))
player.play()
try:
    for _ in range(300):
        time.sleep(.1)
        if player.get_time() > 0:
            break
    length = player.get_length()
    assert length > 0 and player.is_seekable()
    print('Duration (ms)', length, 'Size', player.video_get_size())
    for fraction in [.49, .98, .006]:
        player.set_position(fraction)
        time.sleep(.5)
        levels.clear()
        time.sleep(1)
        now = player.get_time()
        print(fraction, now, 'PCM peak', max(levels, default=0))
        assert abs(now - fraction * length) < 3000 and levels
finally:
    player.stop()
