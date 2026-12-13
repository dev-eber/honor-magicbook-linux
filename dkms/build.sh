#!/bin/sh
# DKMS runs this in the copied source tree. Use the target kernel headers and
# match the compiler the kernel was built with (CachyOS kernels use clang).
KVER="${kernelver:?kernelver is not set}"
SRC="/lib/modules/$KVER/build"

if grep -q '^CONFIG_CC_IS_CLANG=y' "$SRC/include/config/auto.conf" 2>/dev/null; then
	exec make -C "$SRC" M="$PWD" LLVM=1 modules
fi
exec make -C "$SRC" M="$PWD" modules
