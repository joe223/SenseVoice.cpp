# Install script for directory: /Users/bytedance/git/SenseVoice.cpp/sense-voice/csrc/third-party/ggml

# Set the install prefix
if(NOT DEFINED CMAKE_INSTALL_PREFIX)
  set(CMAKE_INSTALL_PREFIX "/usr/local")
endif()
string(REGEX REPLACE "/$" "" CMAKE_INSTALL_PREFIX "${CMAKE_INSTALL_PREFIX}")

# Set the install configuration name.
if(NOT DEFINED CMAKE_INSTALL_CONFIG_NAME)
  if(BUILD_TYPE)
    string(REGEX REPLACE "^[^A-Za-z0-9_]+" ""
           CMAKE_INSTALL_CONFIG_NAME "${BUILD_TYPE}")
  else()
    set(CMAKE_INSTALL_CONFIG_NAME "Release")
  endif()
  message(STATUS "Install configuration: \"${CMAKE_INSTALL_CONFIG_NAME}\"")
endif()

# Set the component getting installed.
if(NOT CMAKE_INSTALL_COMPONENT)
  if(COMPONENT)
    message(STATUS "Install component: \"${COMPONENT}\"")
    set(CMAKE_INSTALL_COMPONENT "${COMPONENT}")
  else()
    set(CMAKE_INSTALL_COMPONENT)
  endif()
endif()

# Is this installation the result of a crosscompile?
if(NOT DEFINED CMAKE_CROSSCOMPILING)
  set(CMAKE_CROSSCOMPILING "TRUE")
endif()

# Set path to fallback-tool for dependency-resolution.
if(NOT DEFINED CMAKE_OBJDUMP)
  set(CMAKE_OBJDUMP "/opt/homebrew/bin/x86_64-w64-mingw32-objdump")
endif()

if(NOT CMAKE_INSTALL_LOCAL_ONLY)
  # Include the install script for the subdirectory.
  include("/Users/bytedance/git/SenseVoice.cpp/build-windows/sense-voice/csrc/third-party/ggml/src/cmake_install.cmake")
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Unspecified" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/lib" TYPE STATIC_LIBRARY FILES "/Users/bytedance/git/SenseVoice.cpp/build-windows/lib/ggml.a")
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Unspecified" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/include" TYPE FILE FILES
    "/Users/bytedance/git/SenseVoice.cpp/sense-voice/csrc/third-party/ggml/include/ggml.h"
    "/Users/bytedance/git/SenseVoice.cpp/sense-voice/csrc/third-party/ggml/include/ggml-cpu.h"
    "/Users/bytedance/git/SenseVoice.cpp/sense-voice/csrc/third-party/ggml/include/ggml-alloc.h"
    "/Users/bytedance/git/SenseVoice.cpp/sense-voice/csrc/third-party/ggml/include/ggml-backend.h"
    "/Users/bytedance/git/SenseVoice.cpp/sense-voice/csrc/third-party/ggml/include/ggml-blas.h"
    "/Users/bytedance/git/SenseVoice.cpp/sense-voice/csrc/third-party/ggml/include/ggml-cann.h"
    "/Users/bytedance/git/SenseVoice.cpp/sense-voice/csrc/third-party/ggml/include/ggml-cpp.h"
    "/Users/bytedance/git/SenseVoice.cpp/sense-voice/csrc/third-party/ggml/include/ggml-cuda.h"
    "/Users/bytedance/git/SenseVoice.cpp/sense-voice/csrc/third-party/ggml/include/ggml-kompute.h"
    "/Users/bytedance/git/SenseVoice.cpp/sense-voice/csrc/third-party/ggml/include/ggml-opt.h"
    "/Users/bytedance/git/SenseVoice.cpp/sense-voice/csrc/third-party/ggml/include/ggml-metal.h"
    "/Users/bytedance/git/SenseVoice.cpp/sense-voice/csrc/third-party/ggml/include/ggml-rpc.h"
    "/Users/bytedance/git/SenseVoice.cpp/sense-voice/csrc/third-party/ggml/include/ggml-sycl.h"
    "/Users/bytedance/git/SenseVoice.cpp/sense-voice/csrc/third-party/ggml/include/ggml-vulkan.h"
    "/Users/bytedance/git/SenseVoice.cpp/sense-voice/csrc/third-party/ggml/include/gguf.h"
    )
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Unspecified" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/lib" TYPE STATIC_LIBRARY FILES "/Users/bytedance/git/SenseVoice.cpp/build-windows/lib/ggml-base.a")
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Unspecified" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/lib/cmake/ggml" TYPE FILE FILES
    "/Users/bytedance/git/SenseVoice.cpp/build-windows/sense-voice/csrc/third-party/ggml/ggml-config.cmake"
    "/Users/bytedance/git/SenseVoice.cpp/build-windows/sense-voice/csrc/third-party/ggml/ggml-version.cmake"
    )
endif()

string(REPLACE ";" "\n" CMAKE_INSTALL_MANIFEST_CONTENT
       "${CMAKE_INSTALL_MANIFEST_FILES}")
if(CMAKE_INSTALL_LOCAL_ONLY)
  file(WRITE "/Users/bytedance/git/SenseVoice.cpp/build-windows/sense-voice/csrc/third-party/ggml/install_local_manifest.txt"
     "${CMAKE_INSTALL_MANIFEST_CONTENT}")
endif()
