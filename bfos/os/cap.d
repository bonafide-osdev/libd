/**
 * What a program's allowed to use (svn r1515's, from its lib/d/os).
 */
module os.cap;

public import core.sys.bfos.os : cap_id;

extern (C) nothrow @nogc:

/// Another two caps for what this one's for (an ipc cap: the other end gets the
/// second one)
bool create_cap(cap_id cap, cap_id* caps);

/// We don't need it any more
bool cap_destroy(cap_id cap);
