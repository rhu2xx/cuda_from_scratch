#pragma once

#ifndef MATMUL_DEVICE_CUH
#define MATMUL_DEVICE_CUH

#include <cuda_runtime.h>
#include <cuda_fp16.h>
#include <cuda/std/mdspan>
#include <vector>
#include <thrust/device_vector.h>
#include <thrust/copy.h>
#include <thrust/device_ptr.h>
#include "common/utils.hpp"
#include "common/timer.hpp"

namespace matmul {
    template <typename T>
    using MatSpan = cuda::std::mdspan<T, cuda::std::dextents<int, 2>>;

    namespace {
        template <typename T>
        __global__ void MatmulKernel(T* A, T* B, T* C, int M, int N, int K) {
            int row = blockIdx.y * blockDim.y + threadIdx.y;
            int col = blockIdx.x * blockDim.x + threadIdx.x;
            float P_element = 0.0f;

            for (int k = 0; k < K; k++) {
                auto M_element = static_cast<float>(A[row * K + k]);
                auto N_element = static_cast<float>(B[k * N + col]);
                P_element += M_element * N_element;
            }

            C[row * N + col] = static_cast<T>(P_element);
        }
        

        template <typename T>
        __global__ void MatmulKernel_Shared_Static(T* A, T* B, T* C, int M, int N, int K) {
            __shared__ T As[BLOCKSIZE][BLOCKSIZE];
            __shared__ T Bs[BLOCKSIZE][BLOCKSIZE];
            int tx = threadIdx.x;
            int ty = threadIdx.y;

            T *C_tile = C + blockIdx.y * blockDim.y * N + blockIdx.x * blockDim.x;
            float P_element = 0.0;

            for (int tile_idx = 0; tile_idx < K/BLOCKSIZE; tile_idx++){ 
                // get the lefttop coordinate of the tile in the whole matrix
                T *A_tile = A + blockIdx.y * blockDim.y * K + tile_idx * BLOCKSIZE;
                T *B_tile = B + tile_idx * BLOCKSIZE * N + blockIdx.x * blockDim.x;

                // load into shared
                As[ty][tx] =  A_tile[ty * K + tx];
                Bs[ty][tx] =  B_tile[ty * N + tx];

                __syncthreads();

                for (int k = 0; k <BLOCKSIZE; k++){
                    auto M_element = static_cast<float>(As[ty][k]);
                    auto N_element = static_cast<float>(Bs[k][tx]);
                    P_element += M_element * N_element;
                }
                __syncthreads();
            }
            C_tile[ty * N + tx] = static_cast<T>(P_element);

        }

        template <typename T>
        __global__ void MatmulKernel_Shared_Dynamic(T* A, T* B, T* C, int M, int N, int K) {
            extern __shared__ T shared[];
            T* As = shared;
            T* Bs = shared + BLOCKSIZE * BLOCKSIZE;
            int tx = threadIdx.x;
            int ty = threadIdx.y;

            T *C_tile = C + blockIdx.y * blockDim.y * K + blockIdx.x * blockDim.x;
            float P_element = 0.0;

            for (int tile_idx = 0; tile_idx < K/BLOCKSIZE; tile_idx++){ 
                // get the lefttop coordinate of the tile in the whole matrix
                T *A_tile = A + blockIdx.y * blockDim.y * K + tile_idx * BLOCKSIZE;
                T *B_tile = B + tile_idx * BLOCKSIZE * N + blockIdx.x * blockDim.x;

                // load into shared
                As[ty * BLOCKSIZE + tx] =  A_tile[ty * K + tx];
                Bs[ty * BLOCKSIZE + tx] =  B_tile[ty * N + tx];

                __syncthreads();

                for (int k = 0; k <BLOCKSIZE; k++){
                    auto M_element = static_cast<float>(As[ty * BLOCKSIZE + k]);
                    auto N_element = static_cast<float>(Bs[k * BLOCKSIZE + tx]);
                    P_element += M_element * N_element;
                }
                __syncthreads();
            }
            C_tile[ty * N + tx] = static_cast<T>(P_element);

        }

        template <typename T>
        __global__ void MatmulKernel_mdspan(MatSpan<T> A, MatSpan<T> B, MatSpan<T> C, int M, int N, int K) {
            int row = blockIdx.y * blockDim.y + threadIdx.y;
            int col = blockIdx.x * blockDim.x + threadIdx.x;
            float P_element = 0.0f;

            for (int k = 0; k < K; k++) {
                auto M_element = static_cast<float>(A(row, k));
                auto N_element = static_cast<float>(B(k, col));
                P_element += M_element * N_element;
            }

            C(row, col) = static_cast<T>(P_element);
        }
    }

    template <typename T>
    void MatmulOnDevice(std::vector<T>& A, std::vector<T>& B, std::vector<T>& C, int M, int N, int K) {
        

        thrust::device_vector<T> d_A(M * K);
        thrust::device_vector<T> d_B(K * N);
        thrust::device_vector<T> d_C(M * N);

        thrust::copy(A.begin(), A.end(), d_A.begin());
        thrust::copy(B.begin(), B.end(), d_B.begin());

        dim3 dimBlock(BLOCKSIZE, BLOCKSIZE);
        dim3 dimGrid((M + BLOCKSIZE - 1) / BLOCKSIZE, (N + BLOCKSIZE - 1) / BLOCKSIZE);
        common::Timer timer;
        timer.start_gpu();
        MatmulKernel<T><<<dimGrid, dimBlock>>>(
            thrust::raw_pointer_cast(d_A.data()),
            thrust::raw_pointer_cast(d_B.data()),
            thrust::raw_pointer_cast(d_C.data()),
            M, N, K
        );
        CUDA_CHECK(cudaDeviceSynchronize());
        LAST_KERNEL_CHECK();

        timer.stop_gpu();
        timer.duration_gpu("Matmul on GPU");
    
        thrust::copy(d_C.begin(), d_C.end(), C.begin());
    
    }

    template <typename T>
    void MatmulOnDevice_mdspan(std::vector<T>& A, std::vector<T>& B, std::vector<T>& C, int M, int N, int K) {
        

        thrust::device_vector<T> d_A(M * K);
        thrust::device_vector<T> d_B(K * N);
        thrust::device_vector<T> d_C(M * N);

        thrust::copy(A.begin(), A.end(), d_A.begin());
        thrust::copy(B.begin(), B.end(), d_B.begin());

        dim3 dimBlock(BLOCKSIZE, BLOCKSIZE);
        dim3 dimGrid((M + BLOCKSIZE - 1) / BLOCKSIZE, (N + BLOCKSIZE - 1) / BLOCKSIZE);
        common::Timer timer;
        timer.start_gpu();
        MatmulKernel_mdspan<T><<<dimGrid, dimBlock>>>(
            MatSpan<T>(thrust::raw_pointer_cast(d_A.data()), M, K),
            MatSpan<T>(thrust::raw_pointer_cast(d_B.data()), K, N),
            MatSpan<T>(thrust::raw_pointer_cast(d_C.data()), M, N),
            M, N, K
        );

        

        CUDA_CHECK(cudaDeviceSynchronize());
        LAST_KERNEL_CHECK();
        timer.stop_gpu();
        timer.duration_gpu("Matmul_mdspan on GPU");
        thrust::copy(d_C.begin(), d_C.end(), C.begin());
    
    
    }

    template <typename T>
    void MatmulOnDeviceShared(std::vector<T>& A, std::vector<T>& B, std::vector<T>& C, int M, int N, int K, bool static_shared = true) {
        

        thrust::device_vector<T> d_A(M * K);
        thrust::device_vector<T> d_B(K * N);
        thrust::device_vector<T> d_C(M * N);


        thrust::copy(A.begin(), A.end(), d_A.begin());
        thrust::copy(B.begin(), B.end(), d_B.begin());

        dim3 dimBlock(BLOCKSIZE, BLOCKSIZE);
        dim3 dimGrid((M + BLOCKSIZE - 1) / BLOCKSIZE, (N + BLOCKSIZE - 1) / BLOCKSIZE);

        common::Timer timer;
        timer.start_gpu();

        if (static_shared) {
            MatmulKernel_Shared_Static<T><<<dimGrid, dimBlock>>>(
                thrust::raw_pointer_cast(d_A.data()),
                thrust::raw_pointer_cast(d_B.data()),
                thrust::raw_pointer_cast(d_C.data()),
                M, N, K
            );
        } else {
            size_t smem = 2 * BLOCKSIZE * BLOCKSIZE * sizeof(T);
            MatmulKernel_Shared_Dynamic<T><<<dimGrid, dimBlock, smem>>>(
                thrust::raw_pointer_cast(d_A.data()),
                thrust::raw_pointer_cast(d_B.data()),
                thrust::raw_pointer_cast(d_C.data()),
                M, N, K
            );
        }
        

        CUDA_CHECK(cudaDeviceSynchronize());
        LAST_KERNEL_CHECK();
        timer.stop_gpu();
        if (static_shared) {
            timer.duration_gpu("MatmulShared_Static on GPU");
        } else {
            timer.duration_gpu("MatmulShared_Dynamic on GPU");
        }
        thrust::copy(d_C.begin(), d_C.end(), C.begin());
    }
    

} // namespace matmul
#endif // MATMUL_DEVICE_CUH
