/**
 * D's view of our libc's errno.h. This is ours, not druntime's (which has
 * every other system's error numbers, but not ours).
 */
module core.stdc.errno;

private extern (C) extern __gshared int __errno;

@property ref int errno() @trusted nothrow @nogc
{
    return __errno;
}

// (druntime's core.memory uses these)
extern (C) pragma(mangle, "getErrno") int getErrno() @trusted nothrow @nogc
{
    return __errno;
}

/// ditto
extern (C) pragma(mangle, "setErrno") int setErrno(int n) @trusted nothrow @nogc
{
    return __errno = n;
}

// The same as errno.h's
enum ENONE = 0;
enum E2BIG = 1;
enum EACCES = 2;
enum EADDRINUSE = 3;
enum EADDRNOTAVAIL = 4;
enum EAFNOSUPPORT = 5;
enum EAGAIN = 6;
enum EALREADY = 7;
enum EBADF = 8;
enum EBADMSG = 9;
enum EBUSY = 10;
enum ECANCELED = 11;
enum ECHILD = 12;
enum ECONNABORTED = 13;
enum ECONNREFUSED = 14;
enum ECONNRESET = 15;
enum EDEADLK = 16;
enum EDESTADDRREQ = 17;
enum EDOM = 18;
enum EDQUOT = 19;
enum EEXIST = 20;
enum EFAULT = 21;
enum EFBIG = 22;
enum EHOSTUNREACH = 23;
enum EIDRM = 24;
enum EILSEQ = 25;
enum EINPROGRESS = 26;
enum EINTR = 27;
enum EINVAL = 28;
enum EIO = 29;
enum EISCONN = 30;
enum EISDIR = 31;
enum ELOOP = 32;
enum EMFILE = 33;
enum EMLINK = 34;
enum EMSGSIZE = 35;
enum EMULTIHOP = 36;
enum ENAMETOOLONG = 37;
enum ENETDOWN = 38;
enum ENETRESET = 39;
enum ENETUNREACH = 40;
enum ENFILE = 41;
enum ENOBUFS = 42;
enum ENODATA = 43;
enum ENODEV = 44;
enum ENOENT = 45;
enum ENOEXEC = 46;
enum ENOLCK = 47;
enum ENOLINK = 48;
enum ENOMEM = 49;
enum ENOMSG = 50;
enum ENOPROTOOPT = 51;
enum ENOSPC = 52;
enum ENOSR = 53;
enum ENOSTR = 54;
enum ENOSYS = 55;
enum ENOTCONN = 56;
enum ENOTDIR = 57;
enum ENOTEMPTY = 58;
enum ENOTSOCK = 59;
enum ENOTSUP = 60;
enum ENOTTY = 61;
enum ENXIO = 62;
enum EOPPNOTSUPP = 63;
enum EOVERFLOW = 64;
enum EPERM = 65;
enum EPIPE = 66;
enum EPROTO = 67;
enum EPROTONOSUPPORT = 68;
enum EPROTOTYPE = 69;
enum ERANGE = 70;
enum EROFS = 71;
enum ESPIPE = 72;
enum ESRCH = 73;
enum ESTALE = 74;
enum ETIME = 75;
enum ETIMEDOUT = 76;
enum ETXTBUSY = 77;
enum EXDEV = 78;
enum EUNKNOWN = 79;
enum EBADMOUNT = 80;
enum EBADPATH = 81;

enum EWOULDBLOCK = EAGAIN;
enum EUNSUPP = ENOTSUP;
