/**
 * D's view of newlib's time.h. This is ours, not druntime's (whose types are
 * other systems').
 */
module core.stdc.time;

extern (C) nothrow @nogc:

alias time_t = long; /// seconds since the start of 1970
alias clock_t = uint;

///
struct tm
{
    int tm_sec;   /// 0 - 60
    int tm_min;   /// 0 - 59
    int tm_hour;  /// 0 - 23
    int tm_mday;  /// 1 - 31
    int tm_mon;   /// 0 - 11
    int tm_year;  /// since 1900
    int tm_wday;  /// 0 - 6 (0 is Sunday)
    int tm_yday;  /// 0 - 365
    int tm_isdst; /// daylight saving time
}

time_t time(time_t* timer);
@system tm* localtime(scope const time_t* timer);
@system tm* gmtime(scope const time_t* timer);
@system char* asctime(scope const tm* timeptr);
@system char* ctime(scope const time_t* timer);
