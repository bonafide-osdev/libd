/**
 * D's view of our libc's stdio.h. This is ours, not druntime's.
 *
 * Programs have no files yet, and what they print goes to the debug port. So
 * there's nothing to read, and stdout and stderr (which druntime prints its errors to)
 * are that port too.
 */
module core.stdc.stdio;

public import core.stdc.stddef;
import core.stdc.stdarg : va_list;

extern (C):
@system:
nothrow:
@nogc:

struct FILE;

enum EOF = -1;

pragma(printf)
{
    int sprintf(scope char* s, scope const char* format, scope const ...);
    int snprintf(scope char* s, size_t n, scope const char* format, scope const ...);
    int vsprintf(scope char* s, scope const char* format, va_list arg);
    int vsnprintf(scope char* s, size_t n, scope const char* format, va_list arg);

    /// To the debug port
    int debug_printf(scope const char* format, scope const ...);
    pragma(mangle, "debug_printf") int printf(scope const char* format, scope const ...);
}
/// (libc's doesn't do anything yet: it always returns EOF)
int sscanf(scope const char* s, scope const char* format, scope ...);

int debug_puts(scope const char* s);
int debug_putchar(int c);

extern (D):

/// There are no such files: they're only for passing to these functions
enum FILE* stderr = null;
/// ditto
enum FILE* stdout = null;
/// ditto
enum FILE* stdin = null;

pragma(printf)
extern (C) pragma(mangle, "_d_stderr_printf") int fprintf(FILE* f, scope const char* format, scope const ...)
{
    import core.stdc.stdarg : va_end, va_start;
    char[256] line = void; // (what doesn't fit is lost)
    va_list args;
    va_start(args, format);
    const n = vsnprintf(line.ptr, line.length, format, args);
    va_end(args);
    if (n > 0)
        fwrite(line.ptr, 1, n < line.length ? n : line.length - 1, f);
    return n;
}

size_t fwrite(scope const void* ptr, size_t size, size_t count, FILE* f)
{
    foreach (c; (cast(const(char)*) ptr)[0 .. size * count])
        debug_putchar(c);
    return count;
}

int fputs(scope const char* s, FILE* f)
{
    import core.stdc.string : strlen;
    fwrite(s, 1, strlen(s), f);
    return 0;
}

int fflush(FILE* f)
{
    return 0; // (nothing's kept)
}
