# The D runtime: GCC's druntime with our changes (druntime/), and the parts of
# it that are for BFOS (bfos/). README.md says where it all came from.
BFOS_CODE = \
	bfos/core/stdc/ctype.d \
	bfos/core/stdc/errno.d \
	bfos/core/stdc/stdio.d \
	bfos/core/stdc/time.d \
	bfos/core/sys/bfos/mutex.d \
	bfos/core/sys/bfos/os.d \
	bfos/core/sys/bfos/time.d \
	bfos/core/thread/osthread.d \
	bfos/gcc/sections/bfos.d \
	bfos/os/ipc.d

# (these only have declarations, and what they declare isn't all in our libc)
NOT_BUILT = druntime/core/cpuid.d druntime/core/stdc/signal.d \
	druntime/core/stdc/wchar_.d druntime/core/internal/attributes.d \
	druntime/gcc/attributes.d \
	druntime/core/stdc/ctype.d druntime/core/stdc/errno.d \
	druntime/core/stdc/stdio.d

D_CODE = $(BFOS_CODE) $(filter-out $(NOT_BUILT),$(sort \
	$(wildcard $(addprefix druntime/,*.d */*.d */*/*.d */*/*/*.d */*/*/*/*.d */*/*/*/*/*.d))))
DFLAGS += -Ibfos -Idruntime

LIB_NAME = libd
INSTALL_LIBS = libd.a
CLEAN = libd.a

all: $(OBJECTS) libd.a

# The template that D programs include, their link script, and the modules
# that they import
install-dev-extras:
	@mkdir -p $(DESTDIR)/build $(DESTDIR)/include/d
	@cp Makefile.user $(DESTDIR)/build/Makefile.user-d
	@cp elf-d.ld $(DESTDIR)/build/
	$(Q)for d in druntime bfos; do \
		(cd $$d && find . -name '*.d' -exec cp --parents -t $(abspath $(DESTDIR))/include/d {} +) || exit 1; \
	done

install-dev: install-dev-extras

include $(BUILD_HELPERS)/Makefile.common
