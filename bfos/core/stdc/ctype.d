/**
 * Our libc's ctype.h, whose functions are all inline there, for D. This is
 * ours, not druntime's.
 */
module core.stdc.ctype;

extern (C) pragma(inline, true) @safe pure nothrow @nogc:

pragma(mangle, "_d_iscntrl") int iscntrl(int c)
{
    return c == 127 || ( c >= 0 && c <= 31 );
}

pragma(mangle, "_d_isdigit") int isdigit(int c)
{
    return c >= '0' && c <= '9';
}

pragma(mangle, "_d_isspace") int isspace(int c)
{
    return c == ' ' || c == '\f' || c == '\n' || c == '\r' || c == '\t' || c == '\v';
}

pragma(mangle, "_d_isblank") int isblank(int c)
{
    return c == ' ' || c == '\t';
}

pragma(mangle, "_d_islower") int islower(int c)
{
    return c >= 'a' && c <= 'z';
}

pragma(mangle, "_d_isupper") int isupper(int c)
{
    return c >= 'A' && c <= 'Z';
}

pragma(mangle, "_d_isalpha") int isalpha(int c)
{
    return isupper(c) || islower(c);
}

pragma(mangle, "_d_isalnum") int isalnum(int c)
{
    return isalpha(c) || isdigit(c);
}

pragma(mangle, "_d_isprint") int isprint(int c)
{
    return c >= 0x20 && c <= 0x7E;
}

pragma(mangle, "_d_isgraph") int isgraph(int c)
{
    return isprint(c) && c != ' ';
}

pragma(mangle, "_d_ispunct") int ispunct(int c)
{
    return isprint(c) && !isspace(c) && !isalnum(c);
}

pragma(mangle, "_d_isxdigit") int isxdigit(int c)
{
    return isdigit(c) || ( c >= 'A' && c <= 'F' ) || ( c >= 'a' && c <= 'f' );
}

pragma(mangle, "_d_tolower") int tolower(int c)
{
    if (isupper(c))
    {
        return 'a' - 'A' + c;
    }
    return c;
}

pragma(mangle, "_d_toupper") int toupper(int c)
{
    if (islower(c))
    {
        return 'A' - 'a' + c;
    }
    return c;
}
