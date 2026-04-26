#pragma once

#ifndef TIMER_HPP
#define TIMER_HPP

#include <ratio>
#include <chrono>
#include <string>
#include <cuda_runtime.h>

namespace common{
    class Timer {
    public:
        Timer();
        ~Timer();

        void start_cpu();
        void stop_cpu();
        void start_gpu();
        void stop_gpu();

        
        void duration_cpu(std::string msg);

        void duration_gpu(std::string msg);

    private:
        std::chrono::high_resolution_clock::time_point _cpu_start_time;
        std::chrono::high_resolution_clock::time_point _cpu_end_time;
        cudaEvent_t _gpu_start_event;
        cudaEvent_t _gpu_end_event;
        float _timeElasped;
    };

}

#endif // TIMER_HPP
















