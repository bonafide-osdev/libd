# phobos, D's standard library (being ported). Only the modules today's gdc
# compiles are built: std/, internal/ and gcc/ are written for the D of
# 2005 (svn listed them in STD_D_CODE, INTERNAL_GC_D_CODE, INTERNAL_D_CODE,
# GCC_D_CODE and C_CODE's internal/monitor.c and internal/deh.c)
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
