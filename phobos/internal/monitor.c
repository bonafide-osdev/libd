

// Copyright (c) 2000-2004 by Digital Mars
// All Rights Reserved
// written by Walter Bright
// www.digitalmars.com

/* NOTE: This file has been patched from the original DMD distribution to
   work with the GDC compiler.

   Modified by David Friedman, September 2004
*/

//#include "config.h"


#include <stdio.h>
#include <stdlib.h>
#include <assert.h>

/* =============================== BFOS ============================ */

#include <locks.h>

#include "mars.h"


static lock _monitor_critsec = 0;
static volatile int inited;

void _STI_monitor_staticctor(void)
{
    if (!inited)
    {	
	_monitor_critsec = 0;
	inited = 1;
    }
}

void _STD_monitor_staticdtor(void)
{
    if (inited)
    {	inited = 0;
    }
}

void _d_monitorenter(Object *h)
{
    //printf("_d_monitorenter(%p), %p\n", h, h->monitor);
    if (!h->monitor)
    {	lock *cs;

	cs = (lock *)malloc(sizeof(lock));
	assert(cs);
	grab_lock(&_monitor_critsec);
	if (!h->monitor)	// if, in the meantime, another thread didn't set it
	{
	    h->monitor = (unsigned)cs;
	    *cs = 0;
	    cs = NULL;
	}
	release_lock(&_monitor_critsec);
	if (cs)			// if we didn't use it
	    free(cs);
    }
    //printf("-_d_monitorenter(%p)\n", h);
    grab_lock((lock *)h->monitor);
    //printf("-_d_monitorenter(%p)\n", h);
}

void _d_monitorexit(Object *h)
{
    //printf("+_d_monitorexit(%p)\n", h);
    assert(h->monitor);
    release_lock((lock *)h->monitor);
    //printf("-_d_monitorexit(%p)\n", h);
}

/***************************************
 * Called by garbage collector when Object is free'd.
 */

void _d_monitorrelease(Object *h)
{
    if (h->monitor)
    {	

	// We can improve this by making a free list of monitors
	free((void *)h->monitor);

	h->monitor = 0;
    }
}

