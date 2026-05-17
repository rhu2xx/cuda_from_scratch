#pragma once

#ifndef UTILS_HPP
#define UTILS_HPP

#include <cassert>
#include <cstddef>
#include <cuda_runtime.h>
#include <system_error>
#include <stdarg.h>
#include <fstream>
#include <iostream>

#define CUDA_CHECK(call)             common::__cudaCheck((call), __FILE__, __LINE__)
#define LAST_KERNEL_CHECK()          common::__kernelCheck(__FILE__, __LINE__)
#define CUBLAS_CHECK(call)            common::__cublasCheck((call), __FILE__, __LINE__)



#define LOG(...)                     common::__log_info(nullptr, __VA_ARGS__)
#define LOG_FILE(file_path, ...)     common::__log_info(file_path, __VA_ARGS__)


#define DEVICE_INFO()                common::printDeviceInfo(nullptr)
#define DEVICE_INFO_FILE(file_path)  common::printDeviceInfo(file_path)

namespace common{
    static void __cudaCheck(cudaError_t err, const char* file, const int line) {
        if (err != cudaSuccess) {
            printf("ERROR: %s:%d, ", file, line);
            printf("CODE:%s, DETAIL:%s\n", cudaGetErrorName(err), cudaGetErrorString(err));
            exit(1);
        }
    }

    static void __cublasCheck(cublasStatus_t status, const char* file, const int line) {
        if (status != CUBLAS_STATUS_SUCCESS) {
            printf("ERROR: %s:%d, ", file, line);
            printf("CODE:%d\n", status);
            exit(1);
        }
    }

    static void __kernelCheck(const char* file, const int line) {
        cudaError_t err = cudaPeekAtLastError();
        if (err != cudaSuccess) {
            printf("ERROR: %s:%d, ", file, line);
            printf("CODE:%s, DETAIL:%s\n", cudaGetErrorName(err), cudaGetErrorString(err));
            exit(1);
        }
    }

    inline void __log_info(const char* file_path, const char* format, ...) {
        char msg[1000];
        va_list args;
        va_start(args, format);
        vsnprintf(msg, sizeof(msg), format, args);
        va_end(args);

        if (file_path) {
            std::ofstream ofs(file_path, std::ios::app);
            if (ofs) {
                ofs << msg << '\n';
            }
        } else {
            std::cout << msg << '\n';
        }
    }

    inline void printDeviceInfo(const char* file_path = nullptr) {
        int deviceCount = 0;
        CUDA_CHECK(cudaGetDeviceCount(&deviceCount));

        LOG_FILE(file_path, "========== CUDA Device Info ==========");
        LOG_FILE(file_path, "Detected %d CUDA device(s)", deviceCount);

        for (int i = 0; i < deviceCount; ++i) {
            cudaDeviceProp prop;
            CUDA_CHECK(cudaGetDeviceProperties(&prop, i));

            LOG_FILE(file_path, "---------- Device %d ----------", i);
            LOG_FILE(file_path, "  Name                      : %s", prop.name);
            LOG_FILE(file_path, "  Compute capability         : %d.%d", prop.major, prop.minor);
            LOG_FILE(file_path, "  Total global memory        : %.2f MB", prop.totalGlobalMem / 1024.0 / 1024.0);
            LOG_FILE(file_path, "  Shared memory per block    : %zu KB", prop.sharedMemPerBlock / 1024);
            LOG_FILE(file_path, "  Registers per block        : %d", prop.regsPerBlock);
            LOG_FILE(file_path, "  Warp size                  : %d", prop.warpSize);
            LOG_FILE(file_path, "  Max threads per block      : %d", prop.maxThreadsPerBlock);
            LOG_FILE(file_path, "  Max threads dim            : (%d, %d, %d)",
                     prop.maxThreadsDim[0], prop.maxThreadsDim[1], prop.maxThreadsDim[2]);
            LOG_FILE(file_path, "  Max grid size              : (%d, %d, %d)",
                     prop.maxGridSize[0], prop.maxGridSize[1], prop.maxGridSize[2]);
            LOG_FILE(file_path, "  Clock rate                 : %.2f MHz", prop.clockRate / 1000.0);
            LOG_FILE(file_path, "  Memory clock rate          : %.2f MHz", prop.memoryClockRate / 1000.0);
            LOG_FILE(file_path, "  Memory bus width           : %d-bit", prop.memoryBusWidth);
            LOG_FILE(file_path, "  Peak memory bandwidth      : %.2f GB/s",
                     2.0 * prop.memoryClockRate * (prop.memoryBusWidth / 8) / 1e6);
            LOG_FILE(file_path, "  L2 cache size              : %d KB", prop.l2CacheSize / 1024);
            LOG_FILE(file_path, "  Multiprocessors (SM)       : %d", prop.multiProcessorCount);
            LOG_FILE(file_path, "  Concurrent kernels         : %s", prop.concurrentKernels ? "yes" : "no");
            LOG_FILE(file_path, "  ECC enabled                : %s", prop.ECCEnabled ? "yes" : "no");
        }
        LOG_FILE(file_path, "======================================");
    }

    template <typename T>
    class mdspan2d{
    public:
        mdspan2d(T* data, size_t rows, size_t cols) : data_(data), rows_(rows), cols_(cols) {}

        T& operator()(size_t i, size_t j) const {
            assert(i < rows_ && j < cols_);
            return data_[i * cols_ + j];
        }
        size_t rows() const { return rows_; }
        size_t cols() const { return cols_; }
        T* data() const { return data_; }

    private:
        T* data_;
        size_t rows_;
        size_t cols_;


    };

}


#endif // UTILS_HPP