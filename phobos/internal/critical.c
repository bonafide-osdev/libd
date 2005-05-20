// Copyright (C) 2000-2004 by Digital Mars, www.digitalmars.com
// All Rights Reserved
// Written by Walter Bright

/* NOTE: This file has been patched from the original DMD distribution to
   work with the GDC compiler.

   Modified by David Friedman, September 2004
*/

#include "config.h"
#include <locks.h>
#include <stdlib.h>
/******************************************
 * Enter/exit critical section.
 */



/* We don't initialize critical sections unless we actually need them.
 * So keep a linked list of the ones we do use, and in the static destructor
 * code, walk the list and release them.
 */

typedef struct D_CRITICAL_SECTION
{
    struct D_CRITICAL_SECTION *next;
    lock cs;
} D_CRITICAL_SECTION;

static D_CRITICAL_SECTION *dcs_list;
static D_CRITICAL_SECTION critical_section;

void _STI_critical_init(void);
void _STD_critical_term(void);

void _d_criticalenter(D_CRITICAL_SECTION *dcs)
{
    if (!dcs_list)
    {	_STI_critical_init();
	atexit(_STD_critical_term);
    }
    //printf("_d_criticalenter(dcs = x%x)\n", dcs);
    if (!dcs->next)
    {
	grab_lock(&critical_section.cs);
	if (!dcs->next)	// if, in the meantime, another thread didn't set it
	{
	    dcs->next = dcs_list;
	    dcs_list = dcs;
	    dcs->cs = initial_lock;
	}
	release_lock(&critical_section.cs);
    }
    grab_lock(&dcs->cs);
}

void _d_criticalexit(D_CRITICAL_SECTION *dcs)
{
    //printf("_d_criticalexit(dcs = x%x)\n", dcs);
    release_lock(&dcs->cs);
}

void _STI_critical_init(void)
{
    if (!dcs_list)
    {	//printf("_STI_critical_init()\n");
	//pthread_mutexattr_init(&_criticals_attr);
	//pthread_mutexattr_settype(&_criticals_attr, PTHREAD_MUTEX_RECURSIVE);

	// The global critical section doesn't need to be recursive
	critical_section.cs = initial_lock;
	dcs_list = &critical_section;
    }
}

void _STD_critical_term(void)
{
    if (dcs_list)
    {	//printf("_STI_critical_term()\n");
	while (dcs_list)
	{
	    //printf("\tlooping... %x\n", dcs_list);
	    dcs_list = dcs_list->next;
	}
    }
}


