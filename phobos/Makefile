# phobos, D's standard library (being ported)
C_CODE = errno.c
D_CODE = crc32.d gcstats.d object.d
CLEAN = phobos.a

all: phobos.a

LIB_NAME = phobos

CFLAGS += -I$(STAGING)/include

# The modules D programs import
.PHONY: install-imports
install-imports:
	@mkdir -p $(DESTDIR)/include/d/
	$(Q)cp $(D_CODE) $(DESTDIR)/include/d/

include $(BUILD_HELPERS)/Makefile.common
