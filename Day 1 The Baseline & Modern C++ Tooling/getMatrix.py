import pickle
import random

N = 1024

def generate():
    print(f"Generating Python Matrices ({N}x{N})...")
    # List of Lists -> The "scattered" memory layout
    A = [[random.random() for _ in range(N)] for _ in range(N)]
    B = [[random.random() for _ in range(N)] for _ in range(N)]
    
    with open("mats.pkl", "wb") as f:
        pickle.dump((A, B), f)

if __name__ == "__main__":
    generate()