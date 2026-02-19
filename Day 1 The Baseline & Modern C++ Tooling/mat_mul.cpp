#include <iostream>
#include <vector>
#include <fstream>

const int N = 1024;

int main() {
    // 1. Setup Memory
    std::vector<double> A(N*N), B(N*N), C(N*N, 0.0);
    
    // 2. Load Data (Not Measured by perf if we start perf later, 
    //    but for this script we measure everything to keep it simple. 
    //    The load time is negligible compared to O(N^3) math.)
    std::ifstream inA("matA.bin", std::ios::binary);
    std::ifstream inB("matB.bin", std::ios::binary);
    inA.read((char*)A.data(), N*N*sizeof(double));
    inB.read((char*)B.data(), N*N*sizeof(double));

    // 3. The Naive Triple Loop
    // No blocking, no SIMD, just raw pointer arithmetic.
    for(int i=0; i<N; ++i) {
        for(int j=0; j<N; ++j) {
            double sum = 0.0;
            for(int k=0; k<N; ++k) {
                sum += A[i*N+k] * B[k*N+j];
            }
            C[i*N+j] = sum;
        }
    }
    
    return 0;
}