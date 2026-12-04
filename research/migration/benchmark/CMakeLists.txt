# Part of the Carbon Language project, under the Apache License v2.0 with LLVM
# Exceptions. See /LICENSE for license information.
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

cmake_minimum_required(VERSION 3.20)
project(CarbonMigrationBenchmark LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

set(VARIANT "cpp" CACHE STRING "Benchmark variant (cpp or mixed)")
set_property(CACHE VARIANT PROPERTY STRINGS cpp mixed)
set(benchmark_program "${CMAKE_CURRENT_BINARY_DIR}/mandelbrot_bench")

add_library(benchmark_driver STATIC suite.cpp)

if(VARIANT STREQUAL "cpp")
  add_executable(mandelbrot_bench main.cpp mandelbrot.cpp)
  target_link_options(mandelbrot_bench PRIVATE -fuse-ld=lld)
  target_link_libraries(mandelbrot_bench PRIVATE benchmark_driver)
elseif(VARIANT STREQUAL "mixed")
  find_program(CARBON_EXECUTABLE NAMES carbon REQUIRED)
  set(carbon_source "${CMAKE_CURRENT_SOURCE_DIR}/mandelbrot.carbon")
  set(carbon_object "${CMAKE_CURRENT_BINARY_DIR}/mandelbrot.carbon.o")

  add_custom_command(
    OUTPUT "${carbon_object}"
    COMMAND "${CARBON_EXECUTABLE}" compile
            --optimize=speed "--clang-arg=-I${CMAKE_CURRENT_SOURCE_DIR}"
            "--output=${carbon_object}" "${carbon_source}"
    DEPENDS "${CARBON_EXECUTABLE}" "${carbon_source}"
            "${CMAKE_CURRENT_SOURCE_DIR}/suite.hpp"
    COMMENT "Compiling the Carbon kernel and entry adapter"
    VERBATIM
  )

  add_custom_command(
    OUTPUT "${benchmark_program}"
    COMMAND "${CARBON_EXECUTABLE}" link "--output=${benchmark_program}"
            "${carbon_object}" -- "$<TARGET_FILE:benchmark_driver>"
    DEPENDS "${CARBON_EXECUTABLE}" "${carbon_object}" benchmark_driver
    COMMENT "Linking the mixed benchmark"
    VERBATIM
  )

  add_custom_target(benchmark_build ALL DEPENDS "${benchmark_program}")
else()
  message(FATAL_ERROR "VARIANT must be cpp or mixed")
endif()

include(CTest)
if(BUILD_TESTING)
  foreach(mode IN ITEMS tile row)
    add_test(
      NAME known_checksums_${mode}
      COMMAND "${CMAKE_COMMAND}" "-DPROGRAM=${benchmark_program}" "-DMODE=${mode}"
              "-DEXPECTED=${CMAKE_CURRENT_SOURCE_DIR}/expected.txt"
              -P "${CMAKE_CURRENT_SOURCE_DIR}/CheckOutput.cmake"
    )
  endforeach()
endif()
