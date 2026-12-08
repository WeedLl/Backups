#!/usr/bin/python3
# x11-ids.py — перечислить id окон X11 (рекурсивно от корня) без xdotool/xwininfo.
#
# Зачем: xwayland-satellite не публикует _NET_CLIENT_LIST, поэтому список окон
# приходится обходить через XQueryTree. Скрипт печатает id в hex (0x...), по
# одному на строку; WM_CLASS и _NET_WM_PID для них читает xprop из kill-focused.sh.
#
# Зависимости: python3 (системный), libX11. Ничего устанавливать не нужно.

import ctypes
import ctypes.util
import sys

libname = ctypes.util.find_library("X11")
if not libname:
    sys.exit(1)
lib = ctypes.CDLL(libname)

lib.XOpenDisplay.argtypes = [ctypes.c_char_p]
lib.XOpenDisplay.restype = ctypes.c_void_p
lib.XDefaultRootWindow.argtypes = [ctypes.c_void_p]
lib.XDefaultRootWindow.restype = ctypes.c_ulong
lib.XQueryTree.argtypes = [
    ctypes.c_void_p,
    ctypes.c_ulong,
    ctypes.POINTER(ctypes.c_ulong),
    ctypes.POINTER(ctypes.c_ulong),
    ctypes.POINTER(ctypes.POINTER(ctypes.c_ulong)),
    ctypes.POINTER(ctypes.c_uint),
]
lib.XQueryTree.restype = ctypes.c_int
lib.XFree.argtypes = [ctypes.c_void_p]

dpy = lib.XOpenDisplay(None)
if not dpy:
    sys.exit(1)

root = lib.XDefaultRootWindow(dpy)


def walk(win, depth=0):
    if depth > 32:
        return
    root_ret = ctypes.c_ulong()
    parent_ret = ctypes.c_ulong()
    children = ctypes.POINTER(ctypes.c_ulong)()
    nchildren = ctypes.c_uint()
    ok = lib.XQueryTree(
        dpy,
        win,
        ctypes.byref(root_ret),
        ctypes.byref(parent_ret),
        ctypes.byref(children),
        ctypes.byref(nchildren),
    )
    if not ok:
        return
    if children:
        for i in range(nchildren.value):
            child = children[i]
            print(hex(child))
            walk(child, depth + 1)
        lib.XFree(children)


walk(root)
