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

The files were first committed exactly as they are in GCC, in "Import the D
runtime from GCC 16.2.0". So this shows every change that we've made to them:

    git diff $(git log --format=%h --grep='^Import the D runtime from GCC') -- druntime
