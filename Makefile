PLUGIN = liblrec_plugin.so
PLUGINDIR ?= $(shell pkg-config --variable=pluginsdir vlc-plugin)/demux
$(PLUGIN): lrec.cpp
	$(CXX) -O2 -std=c++17 -fPIC -shared -Wall -Wl,-z,defs -DMODULE_STRING='"lrec"' -DMODULE_NAME=lrec $(shell pkg-config --cflags vlc-plugin libavutil) $< -o $@ $(shell pkg-config --libs vlc-plugin) -lavcodec -lavutil -lz
install: $(PLUGIN)
	install -Dm755 $(PLUGIN) "$(DESTDIR)$(PLUGINDIR)/$(PLUGIN)"
