
/* Make D independent of all the various ways errno can be defined.
 */

#include <errno.h>

// Called from D
int getErrno(void);
int setErrno(int newno);

int getErrno(void)
{
    return errno;
}

int setErrno(int newno)
{
    errno = newno;
    return newno;
}
