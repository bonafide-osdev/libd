# D support: the start code that calls a D program's main, and phobos
# (D's standard library, being ported), which has the object module
# (dl_iterate_phdr is a stub for the unwinder in libgcc_eh)
C_CODE = dl_iterate_phdr.c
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

# The template D programs include, a wrapper around lib's, and phobos's
# modules, which they import (svn pointed them at libd/phobos)
install-dev-extras:
	@mkdir -p $(DESTDIR)/build/
	@cp Makefile.user $(DESTDIR)/build/Makefile.user-d
	$(Q)$(MAKE) -C phobos install-imports

install-dev: install-dev-extras

clean: phobos-clean

include $(BUILD_HELPERS)/Makefile.common
