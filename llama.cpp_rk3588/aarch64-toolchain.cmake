set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR aarch64)

set(CMAKE_C_COMPILER   aarch64-linux-gnu-gcc)
set(CMAKE_CXX_COMPILER aarch64-linux-gnu-g++)

set(CMAKE_SYSROOT /data/home/jinqiwen/workspace/mlsys/toolchains/aarch64--glibc--stable-2025.08-1/aarch64-buildroot-linux-gnu/sysroot)
# 包含路径和库路径只查 sysroot
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)  # 可执行文件在宿主查找
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)   # 库只查 sysroot
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)   # 头文件只查 sysroot
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)

# 禁止在 host 上执行交叉编译出来的程序hi 
set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)

# 给编译器传 sysroot
set(CMAKE_C_FLAGS   "${CMAKE_C_FLAGS}   --sysroot=${CMAKE_SYSROOT}")
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} --sysroot=${CMAKE_SYSROOT}")
set(CMAKE_EXE_LINKER_FLAGS "${CMAKE_EXE_LINKER_FLAGS} --sysroot=${CMAKE_SYSROOT}")
# 链接器标志
set(CMAKE_EXE_LINKER_FLAGS "--sysroot=${CMAKE_SYSROOT}")
set(CMAKE_SHARED_LINKER_FLAGS "--sysroot=${CMAKE_SYSROOT}")