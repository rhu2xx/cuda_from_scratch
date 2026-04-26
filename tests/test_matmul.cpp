#include <gtest/gtest.h>
#include <vector>

#include "matmul/matmul.hpp"
#include "common/utils.hpp"

class MatmulTest : public ::testing::Test {
protected:
    // Fixture members so tests can access them
    int M, N, K;
    std::vector<float> A_h;
    std::vector<float> B_h;
    std::vector<float> C_h;
    std::vector<float> C_d;

    // `override` 关键字用于标识一个成员函数是重写基类中的虚函数。这有助于编译器检查函数签名是否正确，并且在基类中确实存在一个虚函数被重写。如果函数签名不匹配，编译器会发出错误提示，这可以帮助开发者避免一些常见的错误，例如拼写错误或参数类型不匹配。
    void SetUp() override {
        M = 2048; N = 2048; K = 2048;
        // Initialize matrices or any other setup if needed
        A_h.assign(M * K, 0.0f);
        B_h.assign(K * N, 0.0f);
        C_h.assign(M * N, 0.0f);
        C_d.assign(M * N, 0.0f);
    matmul::initMatrix(A_h, M * K, 0, 10, 42);
    matmul::initMatrix(B_h, K * N, 0, 10, 24);

    matmul::MatmulOnHost<float>(A_h, B_h, C_h, M, N, K);
    }

};


TEST_F(MatmulTest, MatmulOnDevice) {
    
    matmul::MatmulOnDevice<float>(A_h, B_h, C_d, M, N, K);

    matmul::compareMat<float>(C_h, C_d, M * N);
}

