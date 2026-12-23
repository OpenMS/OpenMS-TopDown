# Copyright (c) 2002-present, OpenMS Inc. -- EKU Tuebingen, ETH Zurich, and FU Berlin
# SPDX-License-Identifier: BSD-3-Clause
#
# --------------------------------------------------------------------------
# $Maintainer: Timo Sachsenberg $
# $Authors: Timo Sachsenberg $
# --------------------------------------------------------------------------

#------------------------------------------------------------------------------
# The libraries the top-down code uses besides OpenMS: Boost (headers only: Math, DynamicBitset),
# Eigen (headers only) and CRoaring. OpenMS links Boost and Eigen privately, so its package does
# not bring them.
#------------------------------------------------------------------------------
find_package(Boost 1.81 REQUIRED CONFIG)
find_package(Eigen3 3.4.0...<6 QUIET CONFIG)
if(NOT TARGET Eigen3::Eigen)
  # Eigen 3.4 rejects a version range that ends above its major version
  find_package(Eigen3 3.4.0 REQUIRED CONFIG)
endif()

#------------------------------------------------------------------------------
# CRoaring (compressed bitmaps: the protein window index of FLASHGappedTaggerAlgorithm)
# CRoaring is taken from vcpkg or the system if found (not for relocatable binaries), otherwise its sources are
# fetched via FetchContent and compiled below.
# The minimum is checked here and not given to find_package(): CRoaring's package version file is written with SameMajorVersion
# compatibility, so a request for 4.7 would reject 5.x.
# Relocatable binaries (OPENMS_TOPDOWN_RELOCATABLE, every PACKAGE_TYPE but none) always
# compile the fetched sources in: a package must not depend on a libroaring of the build
# machine.
if(NOT OPENMS_TOPDOWN_USE_RELOCATABLE_LAYOUT)
  find_package(roaring QUIET CONFIG)
endif()
if (roaring_FOUND AND NOT roaring_VERSION VERSION_LESS 4.7)
  set(OPENMS_TOPDOWN_ROARING_TARGET "roaring::roaring")
  message(STATUS "CRoaring: ${roaring_VERSION} (system, ${roaring_DIR})")
else()
  if (roaring_FOUND)
    message(STATUS "CRoaring: system installation ${roaring_VERSION} (${roaring_DIR}) not used, 4.7 or newer is required")
  endif()
  include(FetchContent)
  FetchContent_Declare(
    croaring
    GIT_REPOSITORY https://github.com/RoaringBitmap/CRoaring.git
    GIT_TAG        v4.7.0  # d1d31bda15c3d077fd0c541958a1ff14e6484521
    GIT_SHALLOW    TRUE
    # A subdirectory without a CMakeLists.txt: FetchContent_MakeAvailable() then only downloads the sources.
    # CRoaring's own CMakeLists.txt would bring its install rules, CTest and CPack settings into this build.
    SOURCE_SUBDIR  _no_cmake
  )
  FetchContent_MakeAvailable(croaring)
  # No LTO: the C compiler may differ from the C++ compiler, and their LTO objects cannot be linked together.
  # Hidden visibility: the functions cannot be mixed up with those of another CRoaring in the same process.
  file(GLOB_RECURSE _croaring_sources "${croaring_SOURCE_DIR}/src/*.c")
  add_library(CRoaring STATIC ${_croaring_sources})
  target_include_directories(CRoaring SYSTEM PUBLIC "${croaring_SOURCE_DIR}/include" "${croaring_SOURCE_DIR}/cpp")
  target_include_directories(CRoaring PRIVATE "${croaring_SOURCE_DIR}/src")
  set_target_properties(CRoaring PROPERTIES POSITION_INDEPENDENT_CODE ON C_STANDARD 11 C_STANDARD_REQUIRED ON
                                            C_VISIBILITY_PRESET hidden INTERPROCEDURAL_OPTIMIZATION OFF)
  set(OPENMS_TOPDOWN_ROARING_TARGET "CRoaring")
  # its license, and the BSD 3-Clause notice of src/isadetection.c, which that does not hold
  set(_croaring_texts "${PROJECT_SOURCE_DIR}/cmake/third_party_licenses/CRoaring")
  install(FILES "${croaring_SOURCE_DIR}/LICENSE" "${_croaring_texts}/README.txt" "${_croaring_texts}/BSD-3-Clause-isadetection.txt"
          DESTINATION "${INSTALL_DOC_DIR}/OpenMS-TopDown/CRoaring"
          COMPONENT ${OPENMS_TOPDOWN_COMPONENT})
  message(STATUS "CRoaring: 4.7.0 (FetchContent)")
endif()
