#pragma once

#ifndef MATMUL_HPP
#define MATMUL_HPP

#include <random>
#include <vector>
#include <cstdlib>
#include <cmath>
#include <cstdio>
#include <cublas_v2.h>
#include <cuda_fp16.h>
#include <cuda_runtime.h>

#include "common/utils.hpp"
#include "common/timer.hpp"

namespace matmul {

template <typename T>
void initMatrix(std::vector<T>& data, size_t m, size_t n, size_t lda, int low, int high, unsigned int seed = 0U) {
    std::default_random_engine eng(seed);
    std::uniform_real_distribution<T> dist(low, high);
    for (size_t i = 0; i < m; ++i) {
        for (size_t j = 0; j < n; ++j) {
            data[i * lda + j] = static_cast<T>(dist(eng));
        }
    }
}

template <typename T>
void MatmulOnHost(std::vector<T>& A, std::vector<T>& B, std::vector<T>& C, int M, int N, int K) {
    common::Timer timer;
    timer.start_cpu();
    common::mdspan2d<T> a(A.data(), M, K);
    common::mdspan2d<T> b(B.data(), K, N);
    common::mdspan2d<T> c(C.data(), M, N);

    for (int i = 0; i < M; ++i) {
        for (int j = 0; j < N; ++j) {
            T sum = static_cast<T>(0.0f);
            for (int k = 0; k < K; ++k) {
                sum += a(i, k) * b(k, j);
            }
            c(i, j) = sum;
        }
    }
    timer.stop_cpu();
    timer.duration_cpu("Matmul on CPU");
}

template <typename T>
void Matmulcublas(int M, int N, int K, T alpha, const T* A, int lda, const T* B, int ldb, T beta, T* C, int ldc){
    cublasHandle_t handle;
    CUBLAS_CHECK(cublasCreate(&handle));
    
    constexpr cublasGemmAlgo_t algo{CUBLAS_GEMM_DEFAULT};
    constexpr cudaDataType_t data_type{cuda_data_type_trait<T>()};
    

}




template <typename T>
void compareMat(std::vector<T>& h_data, std::vector<T>& d_data, int size) {
    
    float diff_sum = 0.0;
    int i;
    for (i = 0; i < size; i++) {
        auto diff = std::abs(static_cast<float>(h_data[i]) - static_cast<float>(d_data[i]));
        
        
        diff_sum += diff;
    }
    if (i == size) {
        printf("Average difference: %.8f\n", diff_sum / size);
    }
    
}

// For GPU implementation, include "matmul/matmul_device.cuh"
template <typename T>
void MatmulOnDevice(std::vector<T>& A, std::vector<T>& B, std::vector<T>& C, int M, int N, int K);

} // namespace matmul
#endif // MATMUL_HPP