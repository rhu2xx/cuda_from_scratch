#include <chrono>
#include <iostream>
#include <memory>
#include "common/timer.hpp"

#include "common/utils.hpp"
#include "cuda_runtime.h"
#include "cuda_runtime_api.h"

namespace common{
    Timer::Timer(){
        CUDA_CHECK(cudaEventCreate(&_gpu_start_event));
        CUDA_CHECK(cudaEventCreate(&_gpu_end_event));

        _timeElasped = 0.0f;
        _cpu_start_time = std::chrono::high_resolution_clock::now();
        _cpu_end_time = std::chrono::high_resolution_clock::now();
    }

    Timer::~Timer() {
        CUDA_CHECK(cudaEventDestroy(_gpu_start_event));
        CUDA_CHECK(cudaEventDestroy(_gpu_end_event));
    }

    void Timer::start_cpu() {
        _cpu_start_time = std::chrono::high_resolution_clock::now();
    }

    void Timer::stop_cpu() {
        _cpu_end_time = std::chrono::high_resolution_clock::now();
    }

    void Timer::duration_cpu(std::string msg) {
        auto duration = std::chrono::duration_cast<std::chrono::milliseconds>(_cpu_end_time - _cpu_start_time).count();
        std::cout << msg << ": " << duration << " ms" << std::endl;
    }


    void Timer::start_gpu() {
        CUDA_CHECK(cudaEventRecord(_gpu_start_event, 0));
    }

    void Timer::stop_gpu() {
        CUDA_CHECK(cudaEventRecord(_gpu_end_event, 0));
        CUDA_CHECK(cudaEventSynchronize(_gpu_end_event));
    }


    void Timer::duration_gpu(std::string msg) {
        CUDA_CHECK(cudaEventElapsedTime(&_timeElasped, _gpu_start_event, _gpu_end_event));
        std::cout << msg << ": " << _timeElasped << " ms" << std::endl;
    }

}
