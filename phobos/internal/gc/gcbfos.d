
// Copyright (C) 2001-2002 by Digital Mars
// All Rights Reserved
// www.digitalmars.com
// Written by Walter Bright

import std.c.bfos.bfos;

alias int pthread_t;

/***********************************
 * Map memory.
 */

void *os_mem_map(uint nbytes)
{
    return virt_alloc(nbytes);
}

/***********************************
 * Commit memory.
 * Returns:
 *	0	success
 *	!=0	failure
 */

int os_mem_commit(void *base, uint offset, uint nbytes)
{
    return 0;
}


/***********************************
 * Decommit memory.
 * Returns:
 *	0	success
 *	!=0	failure
 */

int os_mem_decommit(void *base, uint offset, uint nbytes)
{
    return 0;
}

/***********************************
 * Unmap memory allocated with os_mem_map().
 * Memory must have already been decommitted.
 * Returns:
 *	0	success
 *	!=0	failure
 */

int os_mem_unmap(void *base, uint nbytes)
{
    virt_free(base, nbytes);
    return 0;
}


/**********************************************
 * Determine "bottom" of stack (actually the top on x86 systems).
 */

extern (C) extern void *tos_addr;
void *os_query_stackBottom()
{
    return tos_addr;
}

/**********************************************
 * Determine base address and size of static data segment.
 */

extern (C)
{
    extern int start_of_data;	// &_xi_a just happens to be start of data segment
    extern int end_of_data;	// &_edata is start of BSS segment
    extern int end_of_bss;	// &_end is past end of BSS
}

void os_query_staticdataseg(void **base, uint *nbytes)
{
    *base = cast(void *)&start_of_data;
    *nbytes = cast(uint)(cast(char *)&end_of_bss - cast(char *)&end_of_data);
}

