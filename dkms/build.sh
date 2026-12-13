#!/bin/sh
# DKMS runs this in the copied source tree; pick the compiler the target
# kernel was built with (CachyOS and some Arch kernels use clang).
if grep -q '^CONFIG_CC_IS_CLANG=y' "$kernel_source_dir/include/config/auto.conf" 2>/dev/null; then
	exec make -C "$kernel_source_dir" M="$PWD" LLVM=1 modules
fi
exec make -C "$kernel_source_dir" M="$PWD" modules
