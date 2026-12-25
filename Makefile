# The D runtime: GCC's druntime with our changes (druntime/), and the parts of
# it that are for BFOS (bfos/). README.md says where it all came from.
BFOS_CODE = \
	bfos/core/stdc/time.d \
	bfos/core/sys/bfos/mutex.d \
	bfos/core/sys/bfos/os.d \
	bfos/core/sys/bfos/posix.d \
	bfos/core/sys/bfos/time.d \
	bfos/core/thread/osthread.d \
	bfos/gcc/sections/bfos.d \
	bfos/os/cap.d \
	bfos/os/ipc.d

# (these only have declarations, and what they declare isn't all in our libc)
NOT_BUILT = druntime/core/cpuid.d druntime/core/stdc/signal.d \
	druntime/core/stdc/wchar_.d druntime/core/internal/attributes.d \
	druntime/gcc/attributes.d

D_CODE = $(BFOS_CODE) $(filter-out $(NOT_BUILT),$(sort \
	$(wildcard $(addprefix druntime/,*.d */*.d */*/*.d */*/*/*.d */*/*/*/*.d */*/*/*/*/*.d))))
DFLAGS += -Ibfos -Idruntime

LIB_NAME = libd
INSTALL_LIBS = libd.a crt/dso.o
CLEAN = libd.a crt/dso.o crt/dso.deps

# (each program has its own dso.o, so it isn't in libd.a. libd.so has one too)
SHARED_LIB = libd
SHARED_DEPS = crt/dso.o $(STAGING)/lib/libc.so
SHARED_LDOPTS = -T elf-shared-d.ld -Ttext-segment=0 $(shell $(GCC) -print-libgcc-file-name)

all: $(OBJECTS) libd.a crt/dso.o

# The template that D programs include, their link script, and the modules
# that they import
install-dev-extras:
	@mkdir -p $(DESTDIR)/build $(DESTDIR)/include/d
	@cp Makefile.user $(DESTDIR)/build/Makefile.user-d
	@cp elf-d.ld elf-shared-d.ld $(DESTDIR)/build/
	$(Q)for d in druntime bfos; do \
		(cd $$d && find . -name '*.d' -exec cp --parents -t $(abspath $(DESTDIR))/include/d {} +) || exit 1; \
	done

install-dev: install-dev-extras

include $(BUILD_HELPERS)/Makefile.common

libd.so: elf-shared-d.ld
