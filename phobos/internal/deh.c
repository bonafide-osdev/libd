//
// Copyright (c) 1999-2003 by Digital Mars, www.digitalmars.com
// All Rights Reserved
// Written by Walter Bright

// Exception handling support

#include	<stdio.h>
#include	<string.h>
#include	<assert.h>
#include	<stdlib.h>

#include	"mars.h"

void _d_throw(Object *h)
{
    printf("Oh Noes! _d_throw was called! crapping out!\n");
    exit(1);
}
