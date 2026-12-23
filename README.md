# libd

What programs written in D need: the D runtime (druntime), which has the
garbage collector, exceptions, arrays, classes and so on.

## Where the code came from

| Files | From | Licence |
| --- | --- | --- |
| `druntime/object.d`, `druntime/core`, `druntime/rt` | GCC's copy of the D Language Foundation's druntime (https://github.com/dlang/dmd) | Boost: `druntime/LICENSE.txt` |
| `druntime/gcc` | GCC (the Free Software Foundation) | GPL 3 or later, with the GCC Runtime Library Exception: `druntime/COPYING3`, `druntime/COPYING.RUNTIME` |
| everything else | BFOS | BFOS's |

A few of GCC's own files are outside `druntime/gcc`: go by the notice at the
top of each file.

`druntime` is part of **GCC 16.2.0**, the same version as our compiler (they
have to match):

- https://ftp.gnu.org/gnu/gcc/gcc-16.2.0/gcc-16.2.0.tar.xz
- sha256 `e6738e29597f733270731aa90600f37ffdc045079dfc27ec7e8192cc81085c3e`
- its folder `libphobos/libdruntime` (`druntime/MERGE` has the dmd commit
  that GCC took it from)

Only the files that we need are here.

## What we changed

Every file was first committed exactly as it is in GCC, in a commit called "Import
(more of) the D runtime from GCC 16.2.0". So this shows what we've changed in one:

    git diff $(git log --format=%h --diff-filter=A -- FILE) -- FILE

Each file that we've changed says so on its first line. Most of the changes are
`version (BFOS)` parts beside the ones for other systems.

`bfos/` is ours: the modules that druntime has a different version of for each
system (threads, the clock, where a program's data is).

Our libc is newlib, which druntime knows about (`version (CRuntime_Newlib)`), but
gdc doesn't let us set that version. So the files with parts for it have a
`Newlib` version instead, which BFOS sets.

## Shared libraries

If there are shared libraries (`SHARED_LIBS`), programs use `libd.so`: it has all
of the runtime, and the part of libgcc that does exceptions, as there can only be
one of that. Otherwise they have what they need of `libd.a`.

Each program, and each library with D in it, is linked with its own `dso.o`
(`crt/dso.c`). That has a constructor which tells the runtime where its modules,
data and exception tables are.

The garbage collector looks in those, and not in the data of libraries written in
C: something that only they have a pointer to can be freed.

## What doesn't work yet

- Only the main thread can use D. So thread-local variables are shared, and
  the link script refuses a program's own: make them `__gshared` (a D module's
  variables are thread-local unless they say otherwise).
- There are no backtraces.
- There's no Phobos (`std`).

A D program's Makefile includes `$(BUILD_HELPERS)/Makefile.user-d`.
