# CMakeLists.txt

cmake_minimum_required(VERSION 3.19)
project(nanogpt_runner)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED True)

# Set options for executorch build.
option(EXECUTORCH_ENABLE_LOGGING "" ON)
option(EXECUTORCH_BUILD_EXTENSION_DATA_LOADER "" ON)
option(EXECUTORCH_BUILD_EXTENSION_MODULE "" ON)
option(EXECUTORCH_BUILD_EXTENSION_TENSOR "" ON)
option(EXECUTORCH_BUILD_KERNELS_OPTIMIZED "" ON)


set(CONDA_PREFIX "/data/home/jinqiwen/.conda/envs/executorch")
# 查找 PocketFFT 头文件
find_path(POCKETFFT_INCLUDE_DIR pocketfft/pocketfft_hdronly.h
    PATHS ${CONDA_PREFIX}/include
    NO_DEFAULT_PATH
)

if(NOT POCKETFFT_INCLUDE_DIR)
    message(FATAL_ERROR "PocketFFT not found in Conda environment!")
endif()

# 将 PocketFFT 包含路径添加到编译器
include_directories(${POCKETFFT_INCLUDE_DIR})



# Include the executorch subdirectory.
add_subdirectory(
  ${CMAKE_CURRENT_SOURCE_DIR}/third-party/executorch
  ${CMAKE_BINARY_DIR}/executorch
)

add_executable(nanogpt_runner main.cpp)
target_link_libraries(
  nanogpt_runner
  PRIVATE executorch
          extension_module_static # Provides the Module class
          extension_tensor # Provides the TensorPtr class
          optimized_native_cpu_ops_lib # Provides baseline cross-platform
                                       # kernels
)