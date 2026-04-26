#pragma once

#ifndef UTILS_HPP
#define UTILS_HPP

#include <cassert>
#include <cstddef>
#include <cuda_runtime.h>
#include <system_error>
#include <stdarg.h>

#define CUDA_CHECK(call)             common::__cudaCheck((call), __FILE__, __LINE__)
#define LAST_KERNEL_CHECK()          common::__kernelCheck(__FILE__, __LINE__)
#define LOG(...)                     common::__log_info(__VA_ARGS__)

#define BLOCKSIZE 16

namespace common{
    static void __cudaCheck(cudaError_t err, const char* file, const int line) {
        if (err != cudaSuccess) {
            printf("ERROR: %s:%d, ", file, line);
            printf("CODE:%s, DETAIL:%s\n", cudaGetErrorName(err), cudaGetErrorString(err));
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

    static void __log_info(const char* format, ...) {
        char msg[1000];
        va_list args;
        va_start(args, format);

        vsnprintf(msg, sizeof(msg), format, args);

        fprintf(stdout, "%s\n", msg);
        va_end(args);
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