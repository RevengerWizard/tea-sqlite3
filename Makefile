MODULE = sqlite3

# env: TEA_SRC, TEA_INC, TEA_LIBDIR, TEA_DESTDIR, TEA_LIBNAME

CC ?= gcc
CFLAGS ?= -O2 -Wall
LDFLAGS ?=

ifeq ($(OS),Windows_NT)
  EXT = dll
  SHARED = -shared
  PIC =
  STRIP ?= strip --strip-unneeded
else ifeq ($(shell uname -s),Darwin)
  EXT = so
  SHARED = -dynamiclib -undefined dynamic_lookup
  PIC = -fPIC
  STRIP ?= strip -x
else
  EXT = so
  SHARED = -shared
  PIC = -fPIC
  STRIP ?= strip --strip-unneeded
endif

LIBS = $(if $(TEA_LIBNAME),-L"$(TEA_LIBDIR)" -l$(TEA_LIBNAME))
ALL_CFLAGS = $(CFLAGS) $(PIC) -DTEA_BUILD_AS_DLL -I"$(TEA_INC)" -Ilib

TARGET = $(MODULE).$(EXT)
OBJS = src/tea_sqlite3.o lib/sqlite3.o

Q = @
E = @echo

.PHONY: all clean install

all: $(TARGET)

$(TARGET): $(OBJS)
	$(E) "LINK          $@"
	$(Q)$(CC) $(SHARED) $(LDFLAGS) -o $@ $(OBJS) $(LIBS)
	$(E) "STRIP         $@"
	$(Q)$(STRIP) $@

src/tea_sqlite3.o: src/tea_sqlite3.c lib/sqlite3.h
	$(E) "CC            $@"
	$(Q)$(CC) $(ALL_CFLAGS) -c -o $@ $<

lib/sqlite3.o: lib/sqlite3.c lib/sqlite3.h
	$(E) "CC            $@"
	$(Q)$(CC) $(ALL_CFLAGS) -DSQLITE_THREADSAFE=1 -DSQLITE_OMIT_LOAD_EXTENSION -c -o $@ $<

install: $(TARGET)
	$(E) "INSTALL       $(TARGET)  ->  $(TEA_DESTDIR)"
	$(Q)mkdir -p "$(TEA_DESTDIR)"
	$(Q)cp $(TARGET) "$(TEA_DESTDIR)/"

clean:
	rm -f $(TARGET) $(OBJS)