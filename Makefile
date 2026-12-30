CC       ?= gcc
CXX      ?= g++
PKGS      = gtk+-3.0 gstreamer-1.0 sqlite3 libnotify

TAGLIB_CFLAGS := $(shell pkg-config --cflags taglib)
TAGLIB_LIBS   := $(shell pkg-config --libs taglib)

CFLAGS   += -O2 -g -Wall -Wextra -Wno-unused-parameter -std=gnu11 -fPIC \
            $(shell pkg-config --cflags $(PKGS)) $(TAGLIB_CFLAGS)
CXXFLAGS += -O2 -g -Wall -Wextra -Wno-unused-parameter -std=gnu++17 -fPIC \
            $(shell pkg-config --cflags glib-2.0 gio-2.0) $(TAGLIB_CFLAGS)
LDLIBS   += $(shell pkg-config --libs $(PKGS)) $(TAGLIB_LIBS) -lm

SRCS = src/util.c src/library.c src/playlist.c src/player.c \
       src/mpris.c src/notify.c src/ui.c src/main.c
CPPS = src/tags.cpp
OBJS = $(SRCS:.c=.o) $(CPPS:.cpp=.o)

PREFIX  ?= /usr
DESTDIR ?=

all: dbmusic

dbmusic: $(OBJS)
	$(CXX) -o $@ $(OBJS) $(LDLIBS)

src/%.o: src/%.c
	$(CC) $(CFLAGS) -c -o $@ $<

src/%.o: src/%.cpp
	$(CXX) $(CXXFLAGS) -c -o $@ $<

clean:
	rm -f $(OBJS) dbmusic

install: dbmusic
	install -d $(DESTDIR)$(PREFIX)/bin
	install -m 0755 dbmusic $(DESTDIR)$(PREFIX)/bin/dbmusic
	install -d $(DESTDIR)$(PREFIX)/share/applications
	install -m 0644 data/dbmusic.desktop $(DESTDIR)$(PREFIX)/share/applications/dbmusic.desktop
	install -d $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps
	install -m 0644 data/dbmusic.svg $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/dbmusic.svg
	install -d $(DESTDIR)$(PREFIX)/share/dbmusic
	install -m 0644 data/dbmusic.svg $(DESTDIR)$(PREFIX)/share/dbmusic/dbmusic.svg

.PHONY: all clean install
