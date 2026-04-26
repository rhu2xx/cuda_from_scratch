#pragma once

#ifndef MATMUL_HPP
#define MATMUL_HPP

#include <vector>

namespace matmul{
template <typename T> void initMatrix(std::vector<T>& data, int size, int low, int high, int seed);
template <typename T> void MatmulOnHost(std::vector<T>& A, std::vector<T>& B, std::vector<T>& C, int M, int N, int K);

template <typename T> void MatmulOnDevice(std::vector<T>& A, std::vector<T>& B, std::vector<T>& C, int M, int N, int K);

template <typename T>  void compareMat(std::vector<T>& h_data, std::vector<T>& d_data, int size);
}
#endif // MATMUL_HPP