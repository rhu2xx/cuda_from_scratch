
#include "matmul/matmul.hpp"
#include "common/utils.hpp"
#include "common/timer.hpp"
#include <vector>
#include <cmath>
namespace matmul{

    template <typename T> void initMatrix(std::vector<T>& data, int size, int low, int high, int seed){
        srand(seed);
        for (int i = 0; i < size; ++i) {
            data[i] = low + static_cast<T>(rand()) / (static_cast<T>(RAND_MAX / (high - low)));
        }

    }

    template <typename T> void MatmulOnHost(std::vector<T>& A, std::vector<T>& B, std::vector<T>& C, int M, int N, int K) {
        common::Timer timer;

        timer.start_cpu();
        common::mdspan2d<T> a(A.data(), M, K);
        common::mdspan2d<T> b(B.data(), K, N);
        common::mdspan2d<T> c(C.data(), M, N);

        for (int i = 0; i < M; ++i) {
            for (int j = 0; j < N; ++j) {
                T sum = 0;
                for (int k = 0; k < K; ++k) {
                    sum += a(i, k) * b(k, j);
                }
                c(i, j) = sum;
            }
        }
        timer.stop_cpu();

        timer.duration_cpu("Matmul on CPU");
        
    }

    template <typename T>  void compareMat(std::vector<T>& h_data, std::vector<T>& d_data, int size){
        double precision = 1.0E-4;
        for (int i = 0; i < size; i ++) {
            if (std::abs(h_data[i] - d_data[i]) > precision) {
                int y = i / size;
                int x = i % size;
                printf("Matmul result is different\n");
                printf("cpu: %.8lf, gpu: %.8lf, cord:[%d, %d]\n", static_cast<double>(h_data[i]), static_cast<double>(d_data[i]), x, y);
                break;
            }
        }
    }

    template void initMatrix<float>(std::vector<float>& data, int size, int low, int high, int seed);
    template void MatmulOnHost<float>(std::vector<float>& A, std::vector<float>& B, std::vector<float>& C, int M, int N, int K);
    template void compareMat<float>(std::vector<float>& h_data, std::vector<float>& d_data, int size);

}