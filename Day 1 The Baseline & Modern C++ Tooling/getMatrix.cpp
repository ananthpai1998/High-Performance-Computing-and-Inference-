#include <iostream>
#include <fstream>
#include <vector>
#include <cstdlib>

// N=512 is the "Sweet Spot." 
// 1024x1024 in pure Python takes ~15-20 minutes. 512 takes ~1-2 minutes.
const int N = 1024; 

int main() {
    // We use a single block of memory to keep it simple
    std::vector<double> A(N*N), B(N*N);
    
    // Fill with random noise
    for(int i=0; i<N*N; ++i) {
        A[i] = (double)rand() / RAND_MAX;
        B[i] = (double)rand() / RAND_MAX;
    }

    // Write raw bytes to disk
    std::ofstream outA("matA.bin", std::ios::binary);
    outA.write((char*)A.data(), N*N*sizeof(double));
    outA.close();

    std::ofstream outB("matB.bin", std::ios::binary);
    outB.write((char*)B.data(), N*N*sizeof(double));
    outB.close();
    
    std::cout << "Generated C++ Matrices (1024)" << std::endl;
    return 0;
}