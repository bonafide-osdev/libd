
/*
 *  Copyright (C) 2001-2004 by Digital Mars, www.digitalmars.com
 * Written by Walter Bright, Christopher E. Miller, Andre Fornacon
 *
 *  This software is provided 'as-is', without any express or implied
 *  warranty. In no event will the authors be held liable for any damages
 *  arising from the use of this software.
 *
 *  Permission is granted to anyone to use this software for any purpose,
 *  including commercial applications, and to alter it and redistribute it
 *  freely, subject to the following restrictions:
 *
 *  o  The origin of this software must not be misrepresented; you must not
 *     claim that you wrote the original software. If you use this software
 *     in a product, an acknowledgment in the product documentation would be
 *     appreciated but is not required.
 *  o  Altered source versions must be plainly marked as such, and must not
 *     be misrepresented as being the original software.
 *  o  This notice may not be removed or altered from any source
 *     distribution.
 *
 */

/* NOTE: This file has been patched from the original DMD distribution to
   work with the GDC compiler.

   Modified by David Friedman, September 2004
*/

/* NOTE: modified to support BFOS instead of win32/unix(linux)

   Modified by Scott Parlane, May 2005
*/

module std.file;

private import std.c.stdio;
private import std.c.stdlib;
private import std.path;
private import std.string;
private import std.bfos.vfs;
private import std.c.bfos.bfos;

/***********************************
 */

class FileException : Exception
{
    private import std.syserror;

    uint errno;			// operating system error code

    this(char[] name)
    {
	this(name, "file I/O");
    }

    this(char[] name, char[] message)
    {
	super(name ~ ": " ~ message);
    }

    this(char[] name, uint errno)
    { char* s = strerror(errno);
	this(name, std.string.toString(s).dup);
	this.errno = errno;
    }
}

/***********************************
 * Basic File operations.
 * WARNING: interfaces directly with vfs (doesnt use things)
 */

/********************************************
 * Read a file.
 * Returns:
 *	array of bytes read
 */

void[] read(char[] name,mimetype_t mimetype)
{
    uint size;
    vfs_object *vo = vfs_open(name,mimetype,0x1); // get the file handler for RO mode
    byte[] buf;

    if (vo == null) // failed miserably
	goto err1;

    size = vfs_get_file_size(vo);
    if (size == -1)
	goto err2;

    buf = new byte[size];

    if (vfs_read(vo,buf,0,size) != size)
	goto err2;

    vfs_close(vo);

    return buf;

err2:
    vfs_close(vo);
err:
    delete buf;
err1:
    throw new FileException(name, __errno);
}

/*********************************************
 * Write a file.
 * Returns:
 *	0	success
 */

void write(char[] name, void[] buffer, mimetype_t mimetype)
{
    uint size;
    vfs_object *vo = vfs_open(name,mimetype,0x2); // get the file handler for RW mode
    
    if (vo == null) // failed miserably
	goto err;

    size = vfs_get_file_size(vo);
    if (size == -1)
	goto err2;

    // write to the file
    // if (vfs_write(vo,buf,0,size) != size)
    //	goto err2;

    vfs_close(vo);

    return;

err2:
    vfs_close(vo);
err:
    throw new FileException(name, __errno);
}

// the following are NOT supported currently
/*********************************************
 * Append to a file.
 */

void append(char[] name, void[] buffer)
{
/*    vfs_object vo;
    uint numwritten;

    if (h == INVALID_HANDLE_VALUE)
	goto err;

    SetFilePointer(h, 0, null, FILE_END);

    if (WriteFile(h,buffer,buffer.length,&numwritten,null) != 1)
	goto err2;

    if (buffer.length != numwritten)
	goto err2;
    
    if (!CloseHandle(h))
	goto err;
    return;

err2:
    CloseHandle(h);
err:
    throw new FileException(name, GetLastError());
*/
}


/***************************************************
 * Rename a file.
 */

void rename(char[] from, char[] to)
{
/*
    BOOL result;

    if (useWfuncs)
	result = MoveFileW(std.utf.toUTF16z(from), std.utf.toUTF16z(to));
    else
	result = MoveFileA(toMBSz(from), toMBSz(to));
    if (!result)
	throw new FileException(to, GetLastError());
*/
}


/***************************************************
 * Delete a file.
 */

void remove(char[] name)
{
/*    BOOL result;

    if (useWfuncs)
	result = DeleteFileW(std.utf.toUTF16z(name));
    else
	result = DeleteFileA(toMBSz(name));
    if (!result)
	throw new FileException(name, GetLastError());
*/
}


/***************************************************
 * Get file size.
 */

ulong getSize(char[] name, mimetype_t mimetype)
{
    vfs_object *vo = vfs_open(name,mimetype,0x2); // get the file handler for RW mode
    ulong result;

    if (vo == null) // failed miserably
	goto err1;

    result = vfs_get_file_size(vo);

    vfs_close(vo);
    return result;

err1:
    throw new FileException(name, __errno);
}

/***************************************************
 * Does file exist?
 */

int exists(char[] name,mimetype_t mimetype)
{
    vfs_object *vo = vfs_open(name, mimetype, 0x0); // open with no mode
    uint result;

    if(vo == null)
	result = 0;
    else
	result = 1;

    vfs_close(vo);

    return result;
}

/***************************************************
 * Get file attributes.
 */

uint getAttributes(char[] name)
{
/*    uint result;

    if (useWfuncs)
	result = GetFileAttributesW(std.utf.toUTF16z(name));
    else
	result = GetFileAttributesA(toMBSz(name));
    if (result == 0xFFFFFFFF)
    {
	throw new FileException(name, GetLastError());
    }
    return result;
*/
}

deprecated
{
    int isfile(char[] name);
    int isdir(char[] name);
}
/****************************************************
 * Is name a file?
 */

int isfile(char[] name)
{
//    return (getAttributes(name) & FILE_ATTRIBUTE_DIRECTORY) == 0;return 0;
}

/****************************************************
 * Is name a directory?
 */

int isdir(char[] name)
{
//    return (getAttributes(name) & FILE_ATTRIBUTE_DIRECTORY) != 0;
return 0;
}

/****************************************************
 * Change directory.
 */

void chdir(char[] pathname)
{/*   BOOL result;

    if (useWfuncs)
	result = SetCurrentDirectoryW(std.utf.toUTF16z(pathname));
    else
	result = SetCurrentDirectoryA(toMBSz(pathname));

    if (!result)
    {
	throw new FileException(pathname, GetLastError());
    }
*/
}

/****************************************************
 * Make directory.
 */

void mkdir(char[] pathname)
{/*   BOOL result;

    if (useWfuncs)
	result = CreateDirectoryW(std.utf.toUTF16z(pathname), null);
    else
	result = CreateDirectoryA(toMBSz(pathname), null);

    if (!result)
    {
	throw new FileException(pathname, GetLastError());
    }
*/
}

/****************************************************
 * Remove directory.
 */

void rmdir(char[] pathname)
{/*   BOOL result;

    if (useWfuncs)
	result = RemoveDirectoryW(std.utf.toUTF16z(pathname));
    else
	result = RemoveDirectoryA(toMBSz(pathname));

    if (!result)
    {
	throw new FileException(pathname, GetLastError());
    }
*/
}

/****************************************************
 * Get current directory.
 */

char[] getcwd()
{
/*    if (useWfuncs)
    {
	wchar[] dir;
	int len;
	wchar c;

	len = GetCurrentDirectoryW(0, &c);
	if (!len)
	    goto Lerr;
	dir = new wchar[len];
	len = GetCurrentDirectoryW(len, dir);
	if (!len)
	    goto Lerr;
	return std.utf.toUTF8(dir[0 .. len]); // leave off terminating 0
    }
    else
    {
	char[] dir;
	int len;
	char c;

	len = GetCurrentDirectoryA(0, &c);
	if (!len)
	    goto Lerr;
	dir = new char[len];
	len = GetCurrentDirectoryA(len, dir);
	if (!len)
	    goto Lerr;
	return dir[0 .. len];		// leave off terminating 0
    }

Lerr:
    throw new FileException("getcwd", GetLastError());
*/
}

/***************************************************
 * Return contents of directory.
 */

char[][] listdir(char[] pathname)
{
/*    char[][] result;
    
    bool listing(char[] filename)
    {
	result ~= filename;
	return true; // continue
    }
    
    listdir(pathname, &listing);
    return result;
*/
}

void listdir(char[] pathname, bool delegate(char[] filename) callback)
{
/*    char[] c;
    HANDLE h;

    c = std.path.join(pathname, "*.*");
    if (useWfuncs)
    {
	WIN32_FIND_DATAW fileinfo;

	h = FindFirstFileW(std.utf.toUTF16z(c), &fileinfo);
	if (h != INVALID_HANDLE_VALUE)
	{
	    do
	    {	int clength;

		// Skip "." and ".."
		if (std.string.wcscmp(fileinfo.cFileName, ".") == 0 ||
		    std.string.wcscmp(fileinfo.cFileName, "..") == 0)
		    continue;

		clength = std.string.wcslen(fileinfo.cFileName);
		// toUTF8() returns a new buffer
		if (!callback(std.utf.toUTF8(fileinfo.cFileName[0 .. clength])))
		    break;
	    } while (FindNextFileW(h,&fileinfo) != FALSE);
	    FindClose(h);
	}
    }
    else
    {
	WIN32_FIND_DATA fileinfo;

	h = FindFirstFileA(toMBSz(c), &fileinfo);
	if (h != INVALID_HANDLE_VALUE)	// should we throw exception if invalid?
	{
	    do
	    {	int clength;
		wchar[] wbuf;
		int n;

		// Skip "." and ".."
		if (std.string.strcmp(fileinfo.cFileName, ".") == 0 ||
		    std.string.strcmp(fileinfo.cFileName, "..") == 0)
		    continue;

		clength = std.string.strlen(fileinfo.cFileName);

		// Convert cFileName[] to unicode
		wbuf.length = MultiByteToWideChar(0,0,fileinfo.cFileName,clength,null,0);
		n = MultiByteToWideChar(0,0,fileinfo.cFileName,clength,cast(wchar*)wbuf,wbuf.length);
		assert(n == wbuf.length);
		// toUTF8() returns a new buffer
		if (!callback(std.utf.toUTF8(wbuf)))
		    break;
	    } while (FindNextFileA(h,&fileinfo) != FALSE);
	    FindClose(h);
	}
    }
*/
}

/***************************************************
 * Copy a file.
 */

void copy(char[] from, char[] to)
{
/*    BOOL result;

    if (useWfuncs)
	result = CopyFileW(std.utf.toUTF16z(from), std.utf.toUTF16z(to), false);
    else
	result = CopyFileA(toMBSz(from), toMBSz(to), false);
    if (!result)
         throw new FileException(to, GetLastError());
*/
}



