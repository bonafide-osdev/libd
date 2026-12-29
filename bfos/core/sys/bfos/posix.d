// SPDX-FileCopyrightText: 2026 Scott Parlane
// SPDX-License-Identifier: LGPL-3.0-only

/**
 * The functions for files that newlib and our libc have from Posix. (druntime only has them in core.sys.posix for
 * systems that are Posix to the compiler, and BFOS isn't.) This is ours, not druntime's.
 */
module core.sys.bfos.posix;

public import core.stdc.stdlib;

import core.stdc.config : c_long, c_ulong;

extern (C) nothrow @nogc:

// (the layouts are for x86: the asserts are what newlib's headers say)
struct timespec
{
    align(4) long tv_sec;
    c_long tv_nsec;
}

struct stat_t
{
    short st_dev;
    ushort st_ino;
    uint st_mode;
    ushort st_nlink, st_uid, st_gid;
    short st_rdev;
    c_long st_size;
    timespec st_atim, st_mtim, st_ctim;
    c_long st_blksize, st_blocks;
    c_long[2] st_spare4;
}

struct dirent
{
    ushort d_ino;
    ubyte d_type;
    char[256] d_name;
}

version (X86)
{
    static assert(stat_t.sizeof == 72 && stat_t.st_mode.offsetof == 4 && stat_t.st_rdev.offsetof == 14);
    static assert(stat_t.st_size.offsetof == 16 && stat_t.st_mtim.offsetof == 32 && stat_t.st_blocks.offsetof == 60);
    static assert(dirent.sizeof == 260 && dirent.d_name.offsetof == 3);
}

struct DIR;

enum
{
    O_RDONLY = 0,
    O_WRONLY = 1,
    O_RDWR = 2,
    O_CREAT = 0x200,
    O_TRUNC = 0x400,
    O_EXCL = 0x800,
}

enum
{
    S_IFMT = 0xF000,
    S_IFDIR = 0x4000,
    S_IFREG = 0x8000,
    S_IRUSR = 0x100,
    S_IWUSR = 0x80,
    S_IRGRP = 0x20,
    S_IROTH = 4,
}

extern (D) bool S_ISDIR(uint mode) pure @safe { return (mode & S_IFMT) == S_IFDIR; }
extern (D) bool S_ISREG(uint mode) pure @safe { return (mode & S_IFMT) == S_IFREG; }

int open(scope const char* path, int flags, ...);
ptrdiff_t read(int fd, void* to, size_t count);
ptrdiff_t write(int fd, scope const void* from, size_t count);
int close(int fd) @trusted;
int fstat(int fd, stat_t* s) @trusted;
int stat(scope const char* path, stat_t* s);
int lstat(scope const char* path, stat_t* s);
int unlink(scope const char* path);
int ftruncate(int fd, c_long size) @trusted;
int utimes(scope const char* path, const void* times); // (only to now, so times is null)
alias utime = utimes;
int mkdir(scope const char* path, uint mode);
char* getcwd(char* to, size_t size);
char* realpath(scope const char* path, char* to);
DIR* opendir(scope const char* path);
dirent* readdir(DIR* dir);
int closedir(DIR* dir);

alias ssize_t = ptrdiff_t;
