/**
 * What druntime and D programs use of our libc's sys/os.h (os.ipc has the
 * messages). This is ours, not druntime's.
 */
module core.sys.bfos.os;

extern (C) nothrow @nogc:

/// sys/cap.h's. It's a union there, so a function that returns one doesn't do
/// it in a register as it would a uint
struct cap_id
{
    uint id;
}

cap_id thread_selfid(); /// the calling thread's cap
bool yield();
bool get_time(ulong* time); /// in 100ths of a second
void set_description(const char* description);

/// The top of the main thread's stack (libc's libraries.c)
extern __gshared void* tos_addr;
