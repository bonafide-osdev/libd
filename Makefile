# D support: the start code that calls a D program's main, the object
# module gdc needs, and phobos (D's standard library, empty so far)
ASM_CODE = startd.s
CLEAN = libd.a

all: $(OBJECTS) libd.a phobos/phobos.a

LIB_NAME = libd

INSTALL_LIBS = libd.a phobos/phobos.a

.PHONY: phobos/phobos.a phobos-clean
phobos/phobos.a:
	$(Q)$(MAKE) -C phobos phobos.a

phobos-clean:
	$(Q)$(MAKE) -C phobos clean

# The template D programs include, a wrapper around lib's, and the
# object module they are compiled against
install-dev-extras:
	@mkdir -p $(DESTDIR)/build/ $(DESTDIR)/include/d/
	@cp Makefile.user $(DESTDIR)/build/Makefile.user-d
	@cp include/object.d $(DESTDIR)/include/d/

install-dev: install-dev-extras

clean: phobos-clean

include $(BUILD_HELPERS)/Makefile.common
