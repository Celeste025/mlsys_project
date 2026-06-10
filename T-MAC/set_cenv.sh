#!/bin/bash
# 用来编译 TVM 的环境设置脚本

# 1. 获取 conda 环境路径
export CONDA_ENV_PATH="$CONDA_PREFIX"

# 2. 指定编译器
export CC="$CONDA_ENV_PATH/bin/gcc"
export CXX="$CONDA_ENV_PATH/bin/g++"

# 3. 优先使用 conda 环境内的库和头文件
export CMAKE_PREFIX_PATH="$CONDA_ENV_PATH:$CMAKE_PREFIX_PATH"
export CPATH="$CONDA_ENV_PATH/include:$CPATH"
export LIBRARY_PATH="$CONDA_ENV_PATH/lib:$LIBRARY_PATH"
export LD_LIBRARY_PATH="$CONDA_ENV_PATH/lib:$LD_LIBRARY_PATH"
export PKG_CONFIG_PATH="$CONDA_ENV_PATH/lib/pkgconfig:$PKG_CONFIG_PATH"

# 4. 打印一下确认
echo "Using GCC: $CC"
echo "Using G++: $CXX"
echo "Library path: $LD_LIBRARY_PATH"

export USE_SYSTEM_LLVM=1
export LLVM_CONFIG=$CONDA_PREFIX/bin/llvm-config