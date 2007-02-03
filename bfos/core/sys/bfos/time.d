/**
 * The clock that druntime's core.time uses. This is ours, not druntime's.
 */
module core.sys.bfos.time;

import core.sys.bfos.os : get_time;

enum long bfosTicksPerSecond = 100;

long bfosTicks() @trusted nothrow @nogc
{
    ulong time;
    get_time(&time);
    return time;
}
