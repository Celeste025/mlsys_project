export CC=$(which gcc)
export CXX=$(which g++)
export LD_LIBRARY_PATH=$CONDA_PREFIX/lib:$LD_LIBRARY_PATH
export CPATH=/data/home/jinqiwen/.conda/envs/executorch/include:$CPATH
export LIBRARY_PATH=$CONDA_PREFIX/lib:$LIBRARY_PATH
export LD_LIBRARY_PATH=$CONDA_PREFIX/lib:$LD_LIBRARY_PATH
export CPLUS_INCLUDE_PATH=$CONDA_PREFIX/include:$CPLUS_INCLUDE_PATH
export LDFLAGS="-lstdc++"
export CMAKE_PREFIX_PATH=$CONDA_PREFIX
export CMAKE_LIBRARY_PATH=$CONDA_PREFIX/lib
export CMAKE_INCLUDE_PATH=$CONDA_PREFIX/include

export LD_LIBRARY_PATH=$CONDA_PREFIX/lib:$LD_LIBRARY_PATH
export LD_LIBRARY_PATH=/usr/lib:$LD_LIBRARY_PATH
export LD_LIBRARY_PATH=/usr/lib64:$LD_LIBRARY_PATH
# export LD_LIBRARY_PATH=/usr/local/cuda/lib64:$LD_LIBRARY_PATH
# ldd ./src/libggml-cuda.so | grep libstdc++
# export LD_LIBRARY_PATH=$(pwd)/src/ggml-cuda:$CONDA_PREFIX/lib:$LD_LIBRARY_PATH



# export TOOLCHAIN_DIR=/data/home/jinqiwen/workspace/mlsys/toolchains/aarch64--glibc--stable-2025.08-1
# export PATH=$TOOLCHAIN_DIR/bin:$PATH
# export CROSS_COMPILE=aarch64-buildroot-linux-gnu-
# export ARCH=arm64