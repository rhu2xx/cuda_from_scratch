#include <gtest/gtest.h>
#include <vector>
#include <cuda_fp16.h>

#include "matmul/matmul.hpp"
#include "matmul/matmul_device.cuh"
#include "common/utils.hpp"

// ---- Float test ----
template <typename T>
class MatmulTest : public ::testing::Test {
protected:
    T const alpha{static_cast<T>(1.0)};
    T const beta{static_cast<T>(0.0)};

    std::vector<T> A_h;
    std::vector<T> B_h;
    std::vector<T> C_h_ref;
    size_t m;
    size_t n;
    size_t k;

    size_t lda;
    size_t ldb;
    size_t ldc;
    

    void SetUp() override {
        m = 2048; n = 2048; k = 2048;
        // M = 10; N = 10; K = 10;
        A_h.assign(m * lda, T{});
        B_h.assign(k * ldb, T{});
        C_h_ref.assign(m * ldc, T{});


        matmul::initMatrix<T>(A_h, m, k, lda, 0, 10, 42);
        matmul::initMatrix<T>(B_h, k, n, ldb, 0, 10, 24);

        matmul::Matmulcublas<T>(m, n, k, alpha, A_h.data(), lda, B_h.data(), ldb, beta, C_h_ref.data(), ldc);

        
    }
};

TEST_F(MatmulTest, MatmulOnDevice) {
    std::vector<float> C_warm(M * N, 0.0f);
    matmul::MatmulOnDevice<float>(A_h, B_h, C_warm, M, N, K);

    std::vector<float> C_d(M * N, 0.0f);
    matmul::MatmulOnDevice<float>(A_h, B_h, C_d, M, N, K);
    matmul::compareMat<float>(C_h, C_d, M * N);

}

TEST_F(MatmulTest, MatmulOnDevice_mdspan) {
    std::vector<float> C_warm(M * N, 0.0f);
    matmul::MatmulOnDevice_mdspan<float>(A_h, B_h, C_warm, M, N, K);

    std::vector<float> C_d(M * N, 0.0f);
    matmul::MatmulOnDevice_mdspan<float>(A_h, B_h, C_d, M, N, K);
    matmul::compareMat<float>(C_h, C_d, M * N);
}

TEST_F(MatmulTest, MatmulOnDevice_Shared_Dynamic) {
    std::vector<float> C_warm(M * N, 0.0f);
    matmul::MatmulOnDeviceShared<float>(A_h, B_h, C_warm, M, N, K, false);

    std::vector<float> C_d(M * N, 0.0f);
    matmul::MatmulOnDeviceShared<float>(A_h, B_h, C_d, M, N, K, false);
    matmul::compareMat<float>(C_h, C_d, M * N);
}

TEST_F(MatmulTest, MatmulOnDevice_Shared_Static) {
    std::vector<float> C_warm(M * N, 0.0f);
    matmul::MatmulOnDeviceShared<float>(A_h, B_h, C_warm, M, N, K, true);

    std::vector<float> C_d(M * N, 0.0f);
    matmul::MatmulOnDeviceShared<float>(A_h, B_h, C_d, M, N, K, true);
    matmul::compareMat<float>(C_h, C_d, M * N);
}

// TEST_F(MatmulTest, MatmulOnDevice_Shared_BankConflict) {
//     std::vector<float> C_warm(M * N, 0.0f);
//     matmul::MatmulOnDeviceShared_BankConflict<float>(A_h, B_h, C_warm, M, N, K, false);

//     std::vector<float> C_d(M * N, 0.0f);
//     matmul::MatmulOnDeviceShared_BankConflict<float>(A_h, B_h, C_d, M, N, K, false);
//     matmul::compareMat<float>(C_h, C_d, M * N);
// }



TEST_F(MatmulTest, MatmulOnDevice_HALF) {
    std::vector<__half> A_h_half(M * K);
    std::vector<__half> B_h_half(K * N);
    std::transform(A_h.begin(), A_h.end(), A_h_half.begin(), [] (float val) { return __float2half(val); });
    std::transform(B_h.begin(), B_h.end(), B_h_half.begin(), [] (float val) { return __float2half(val); });
    std::vector<__half> C_warm(M * N, __float2half(0.0f));
    matmul::MatmulOnDevice<__half>(A_h_half, B_h_half, C_warm, M, N, K);

    std::vector<__half> C_d_half(M * N, __float2half(0.0f));

    matmul::MatmulOnDevice<__half>(A_h_half, B_h_half, C_d_half, M, N, K);
    std::vector<float> C_d_float(M * N);
    std::transform(C_d_half.begin(), C_d_half.end(), C_d_float.begin(), [] (__half val) { return __half2float(val); });
    matmul::compareMat<float>(C_h, C_d_float, M * N);
}
