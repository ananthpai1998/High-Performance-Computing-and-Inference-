import pickle

def multiply():
    # 1. Load Data
    with open("mats.pkl", "rb") as f:
        A, B = pickle.load(f)
    
    N = len(A)
    C = [[0.0] * N for _ in range(N)]

    # 2. The Naive Triple Loop
    # This exposes the "Object Tax" perfectly.
    for i in range(N):
        for j in range(N):
            total = 0.0
            for k in range(N):
                # Python does 3-4 pointer jumps here per multiplication
                total += A[i][k] * B[k][j]
            C[i][j] = total

if __name__ == "__main__":
    multiply()