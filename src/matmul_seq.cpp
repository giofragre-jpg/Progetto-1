#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <omp.h>

#define SEED 42


void fill_random(float* M, int N) {
    int i;
    for (i = 0; i < N * N; i++)
        M[i] = (float)rand() / RAND_MAX;
}


void zero_matrix(float* M, int N) {
    int i;
    for (i = 0; i < N * N; i++)
        M[i] = 0.0f;
}

void matmul_seq(float* A, float* B, float* C, int N) {
    int i, j, k;
    float a_ik;
    for (i = 0; i < N; i++)
        for (k = 0; k < N; k++) {
            a_ik = A[i * N + k];
            for (j = 0; j < N; j++)
                C[i * N + j] += a_ik * B[k * N + j];
        }
}

double mean(double* t, int reps) {
    int i; double s = 0.0;
    for (i = 0; i < reps; i++) s += t[i];
    return s / reps;
}

double stddev(double* t, int reps, double avg) {
    int i; double s = 0.0;
    for (i = 0; i < reps; i++) { double d = t[i]-avg; s += d*d; }
    return sqrt(s / (reps-1));
}


int main(int argc, char* argv[]) {
    if (argc < 3) {
        fprintf(stderr, "Uso: %s <N> <ripetizioni>\n", argv[0]);
        return 1;
    }
    int N    = atoi(argv[1]);
    int reps = atoi(argv[2]);
    srand(SEED);

    float* A = (float*) malloc(sizeof(float) * N * N);
    float* B = (float*) malloc(sizeof(float) * N * N);
    float* C = (float*) malloc(sizeof(float) * N * N);
    double* times = (double*) malloc(sizeof(double) * reps);

    fill_random(A, N);
    fill_random(B, N);

    int r;
    for (r = 0; r < reps; r++) {
        zero_matrix(C, N);
        double t0 = omp_get_wtime();
        matmul_seq(A, B, C, N);
        times[r] = (omp_get_wtime() - t0) * 1000.0;
    }

    double avg = mean(times, reps);
    double std = stddev(times, reps, avg);
    printf("[SEQ] N=%d reps=%d avg=%.3f ms std=%.3f ms\n", N, reps, avg, std);

    free(A); free(B); free(C); free(times);
    return 0;
}
