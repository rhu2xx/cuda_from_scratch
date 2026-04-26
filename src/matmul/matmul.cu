#include <cuda_runtime.h>
#include <stdio.h>
#include <iostream>
#include <vector>
#include "common/utils.hpp"
#include "common/timer.hpp"
#include <thrust/device_vector.h>
#include <thrust/copy.h>
#include <cuda/std/mdspan>
#include <thrust/device_ptr.h>

namespace matmul {
    namespace {
        template <typename T> __global__ void MatmulKernel(T* A, T* B, T* C, int M, int N, int K) {
            int row = blockIdx.y * blockDim.y + threadIdx.y;
            int col = blockIdx.x * blockDim.x + threadIdx.x;
            T P_element = 0;

            /* 对于每一个P的元素，我们只需要循环遍历K次M和N中的元素就可以了*/
            for (int k = 0; k < K; k ++){
                T M_element = A[row * K + k];
                T N_element = B[k * N + col];
                P_element += M_element * N_element;
            }

            C[row * N + col] = P_element;
            
        }
    }


    template <typename T>
    void MatmulOnDevice(std::vector<T>& A, std::vector<T>& B, std::vector<T>& C, int M, int N, int K) {
        common::Timer timer;
        timer.start_gpu();

        thrust::device_vector<T> d_A(M*K);
        thrust::device_vector<T> d_B(K*N);
        thrust::device_vector<T> d_C(M*N);

        // Copy data from host to device
        thrust::copy(A.begin(), A.end(), d_A.begin());
        thrust::copy(B.begin(), B.end(), d_B.begin());

        dim3 dimBlock(BLOCKSIZE, BLOCKSIZE);
        dim3 dimGrid((M + BLOCKSIZE - 1) / BLOCKSIZE, (N + BLOCKSIZE - 1) / BLOCKSIZE);

        MatmulKernel<T><<<dimGrid, dimBlock>>>(thrust::raw_pointer_cast(d_A.data()), thrust::raw_pointer_cast(d_B.data()), thrust::raw_pointer_cast(d_C.data()), M, N, K);

        thrust::copy(d_C.begin(), d_C.end(), C.begin());

        CUDA_CHECK(cudaDeviceSynchronize());

        LAST_KERNEL_CHECK();
        timer.stop_gpu();
        timer.duration_gpu("Matmul on GPU");

    }

    template void MatmulOnDevice<float>(std::vector<float>& A, std::vector<float>& B, std::vector<float>& C, int M, int N, int K);
}
