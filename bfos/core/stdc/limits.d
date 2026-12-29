// SPDX-FileCopyrightText: 2026 Scott Parlane
// SPDX-License-Identifier: LGPL-3.0-only

/// What programs expect of limits.h. This is ours, not druntime's (which has no version for newlib).
module core.stdc.limits;

enum PATH_MAX = 256; // (VFS_PATH_MAX)
