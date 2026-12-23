# Copyright (c) 2002-present, OpenMS Inc. -- EKU Tuebingen, ETH Zurich, and FU Berlin
# SPDX-License-Identifier: BSD-3-Clause
#
# --------------------------------------------------------------------------
# $Maintainer: Timo Sachsenberg $
# $Authors: Timo Sachsenberg $
# --------------------------------------------------------------------------

project("OpenMS_TopDown_library")

#------------------------------------------------------------------------------
# The top-down algorithms and file formats (namespace OpenMS), moved from libOpenMS with their
# include paths (OpenMS/ANALYSIS/TOPDOWN, OpenMS/FORMAT).
#------------------------------------------------------------------------------
add_library(OpenMSTopDown STATIC
  include/OpenMS/ANALYSIS/TOPDOWN/FLASHAnnotatorAlgorithm.h
  include/OpenMS/ANALYSIS/TOPDOWN/FLASHDeconvAlgorithm.h
  include/OpenMS/ANALYSIS/TOPDOWN/FLASHExtenderAlgorithm.h
  include/OpenMS/ANALYSIS/TOPDOWN/FLASHGappedTaggerAlgorithm.h
  include/OpenMS/ANALYSIS/TOPDOWN/FLASHHugePages.h
  include/OpenMS/ANALYSIS/TOPDOWN/FLASHQuantAlgorithm.h
  include/OpenMS/ANALYSIS/TOPDOWN/FLASHQuantHelper.h
  include/OpenMS/ANALYSIS/TOPDOWN/FLASHTaggerAlgorithm.h
  include/OpenMS/ANALYSIS/TOPDOWN/FLASHTnTAlgorithm.h
  include/OpenMS/ANALYSIS/TOPDOWN/FLASHTnTCandidateRanker.h
  include/OpenMS/ANALYSIS/TOPDOWN/MassFeatureTrace.h
  include/OpenMS/ANALYSIS/TOPDOWN/MassLadderAlgorithm.h
  include/OpenMS/ANALYSIS/TOPDOWN/ProteoformDatabase.h
  include/OpenMS/ANALYSIS/TOPDOWN/Qvalue.h
  include/OpenMS/ANALYSIS/TOPDOWN/TopDownHelperClasses.h
  include/OpenMS/ANALYSIS/TOPDOWN/TopDownIsobaricQuantification.h
  include/OpenMS/FORMAT/FLASHDeconvFeatureFile.h
  include/OpenMS/FORMAT/FLASHDeconvSpectrumFile.h
  include/OpenMS/FORMAT/FLASHTnTFile.h
  source/ANALYSIS/TOPDOWN/FLASHAnnotatorAlgorithm.cpp
  source/ANALYSIS/TOPDOWN/FLASHDeconvAlgorithm.cpp
  source/ANALYSIS/TOPDOWN/FLASHExtenderAlgorithm.cpp
  source/ANALYSIS/TOPDOWN/FLASHGappedTaggerAlgorithm.cpp
  source/ANALYSIS/TOPDOWN/FLASHHugePages.cpp
  source/ANALYSIS/TOPDOWN/FLASHQuantAlgorithm.cpp
  source/ANALYSIS/TOPDOWN/FLASHQuantHelper.cpp
  source/ANALYSIS/TOPDOWN/FLASHTaggerAlgorithm.cpp
  source/ANALYSIS/TOPDOWN/FLASHTnTAlgorithm.cpp
  source/ANALYSIS/TOPDOWN/FLASHTnTCandidateModel.h
  source/ANALYSIS/TOPDOWN/FLASHTnTCandidateRanker.cpp
  source/ANALYSIS/TOPDOWN/MassFeatureTrace.cpp
  source/ANALYSIS/TOPDOWN/MassLadderAlgorithm.cpp
  source/ANALYSIS/TOPDOWN/MatrixEigenView.h
  source/ANALYSIS/TOPDOWN/ProteoformDatabase.cpp
  source/ANALYSIS/TOPDOWN/Qvalue.cpp
  source/ANALYSIS/TOPDOWN/TopDownHelperClasses.cpp
  source/ANALYSIS/TOPDOWN/TopDownIsobaricQuantification.cpp
  source/FORMAT/FLASHDeconvFeatureFile.cpp
  source/FORMAT/FLASHDeconvSpectrumFile.cpp
  source/FORMAT/FLASHTnTFile.cpp
)
target_include_directories(OpenMSTopDown PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}/include")
target_link_libraries(OpenMSTopDown
  PUBLIC OpenMS::OpenMS Boost::headers
  PRIVATE Eigen3::Eigen ${OPENMS_TOPDOWN_ROARING_TARGET})
openms_add_library_compiler_flags(OpenMSTopDown)
