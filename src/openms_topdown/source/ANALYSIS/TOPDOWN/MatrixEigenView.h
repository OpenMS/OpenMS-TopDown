// Copyright (c) 2002-present, OpenMS Inc. -- EKU Tuebingen, ETH Zurich, and FU Berlin
// SPDX-License-Identifier: BSD-3-Clause
//
// --------------------------------------------------------------------------
// $Maintainer: Kyowon Jeong $
// $Authors: Timo Sachsenberg $
// --------------------------------------------------------------------------

#pragma once

#include <OpenMS/DATASTRUCTURES/Matrix.h>

#include <Eigen/Core>

namespace OpenMS::TopDown
{
  /// Eigen view (no copy) of an OpenMS Matrix, which has to outlive it. OpenMS has the same in MatrixEigen.h, an
  /// internal header that its installation does not contain.
  template <typename Value>
  Eigen::Map<Eigen::Matrix<Value, Eigen::Dynamic, Eigen::Dynamic>> eigenView(Matrix<Value>& mat)
  {
    return {mat.data(), static_cast<Eigen::Index>(mat.rows()), static_cast<Eigen::Index>(mat.cols())};
  }

  /// @copydoc eigenView
  template <typename Value>
  Eigen::Map<const Eigen::Matrix<Value, Eigen::Dynamic, Eigen::Dynamic>> eigenView(const Matrix<Value>& mat)
  {
    return {mat.data(), static_cast<Eigen::Index>(mat.rows()), static_cast<Eigen::Index>(mat.cols())};
  }
} // namespace OpenMS::TopDown
