cmake -B build_debug -DCMAKE_BUILD_TYPE=Debug -DLLAMA_CURL=OFF
cmake --build build_debug -j 16

cmake -B build -DLLAMA_CURL=OFF
cmake --build build --config Release -j 16