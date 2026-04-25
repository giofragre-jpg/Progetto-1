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

void matmul_rows(float* A, float* B, float* C, int N, int num_threads) {
    int i, j, k;
    float a_ik;
    #pragma omp parallel for schedule(static) default(none) shared(A, B, C, N) private(i, j, k, a_ik)
    for (i = 0; i < N; i++)
        for (k = 0; k < N; k++) {
            a_ik = A[i * N + k];
            for (j = 0; j < N; j++)
                C[i * N + j] += a_ik * B[k * N + j];
        }
}

void matmul_seq(float* A, float* B, float* C, int N) {
    int i, j, k; float a_ik;
    for (i = 0; i < N; i++)
        for (k = 0; k < N; k++) {
            a_ik = A[i * N + k];
            for (j = 0; j < N; j++)
                C[i * N + j] += a_ik * B[k * N + j];
        }
}

int verify(float* C_ref, float* C_test, int N) {
    int i; float tol = 1e-3f;
    for (i = 0; i < N * N; i++) {
        float d = C_ref[i] - C_test[i];
        if (d < 0) d = -d;
        if (d > tol) return 0;
    }
    return 1;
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
    if (argc < 4) {
        fprintf(stderr, "Uso: %s <N> <num_threads> <ripetizioni>\n", argv[0]);
        fprintf(stderr, "Nota: num_threads viene usato solo per il log.\n");
        fprintf(stderr, "      Il numero effettivo di thread va impostato con OMP_NUM_THREADS.\n");
        fprintf(stderr, "      Esempio: OMP_NUM_THREADS=4 %s 1024 4 10\n", argv[0]);
        return 1;
    }
    int N           = atoi(argv[1]);
    int num_threads = atoi(argv[2]);
    int reps        = atoi(argv[3]);
    srand(SEED);

    float* A     = (float*) malloc(sizeof(float) * N * N);
    float* B     = (float*) malloc(sizeof(float) * N * N);
    float* C     = (float*) malloc(sizeof(float) * N * N);
    float* C_ref = (float*) malloc(sizeof(float) * N * N);
    double* times = (double*) malloc(sizeof(double) * reps);

    fill_random(A, N);
    fill_random(B, N);

    zero_matrix(C_ref, N);
    matmul_seq(A, B, C_ref, N);

    int r;
    for (r = 0; r < reps; r++) {
        zero_matrix(C, N);
        double t0 = omp_get_wtime();
        matmul_rows(A, B, C, N, num_threads);
        times[r] = (omp_get_wtime() - t0) * 1000.0;
    }

    double avg = mean(times, reps);
    double std = stddev(times, reps, avg);
    printf("[ROWS] N=%d threads=%d reps=%d avg=%.3f ms std=%.3f ms verifica=%s\n",
           N, num_threads, reps, avg, std,
           verify(C_ref, C, N) ? "OK" : "FALLITA");

    free(A); free(B); free(C); free(C_ref); free(times);
    return 0;
}
