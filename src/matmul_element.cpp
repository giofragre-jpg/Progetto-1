#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <omp.h>

#define SEED 42
#define MAX_TILE 256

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

void matmul_element_tiled_no_collapse(float* A, float* B, float* C,
                           int N, int num_threads, int tile_size) {
    int ii, jj, kk, i, j, k;

    int num_tiles = N / tile_size;

    #pragma omp parallel for schedule(static) default(none) shared(A, B, C, N, tile_size, num_tiles) private(ii, jj, kk, i, j, k)
    for (ii = 0; ii < num_tiles; ii++) {
        for (jj = 0; jj < num_tiles; jj++) {
            float sum[MAX_TILE][MAX_TILE];
            int ti, tj;
            for (ti = 0; ti < tile_size; ti++)
                for (tj = 0; tj < tile_size; tj++)
                    sum[ti][tj] = 0.0f;
            for (kk = 0; kk < num_tiles; kk++) {
                int row_start = ii * tile_size;
                int col_start = jj * tile_size;
                int k_start   = kk * tile_size;
                for (i = 0; i < tile_size; i++)
                    for (k = 0; k < tile_size; k++) {
                        float a_ik = A[(row_start + i) * N + (k_start + k)];
                        for (j = 0; j < tile_size; j++)
                            sum[i][j] += a_ik * B[(k_start + k) * N + (col_start + j)];
                    }
            }
            int row_start = ii * tile_size;
            int col_start = jj * tile_size;
            for (ti = 0; ti < tile_size; ti++)
                for (tj = 0; tj < tile_size; tj++)
                    C[(row_start + ti) * N + (col_start + tj)] = sum[ti][tj];
        }
    }
}

void matmul_element_tiled_collapse(float* A, float* B, float* C,
                           int N, int num_threads, int tile_size) {
    int ii, jj, kk, i, j, k;

    int num_tiles = N / tile_size;

    #pragma omp parallel for collapse(2) schedule(static) default(none) shared(A, B, C, N, tile_size, num_tiles) private(ii, jj, kk, i, j, k)
    for (ii = 0; ii < num_tiles; ii++) {
        for (jj = 0; jj < num_tiles; jj++) {

            float sum[MAX_TILE][MAX_TILE];
            int ti, tj;
            for (ti = 0; ti < tile_size; ti++)
                for (tj = 0; tj < tile_size; tj++)
                    sum[ti][tj] = 0.0f;

            for (kk = 0; kk < num_tiles; kk++) {

                int row_start = ii * tile_size;
                int col_start = jj * tile_size;
                int k_start   = kk * tile_size;

                for (i = 0; i < tile_size; i++)
                    for (k = 0; k < tile_size; k++) {
                        float a_ik = A[(row_start + i) * N + (k_start + k)];
                        for (j = 0; j < tile_size; j++)
                            sum[i][j] += a_ik * B[(k_start + k) * N + (col_start + j)];
                    }
            }

            int row_start = ii * tile_size;
            int col_start = jj * tile_size;
            for (ti = 0; ti < tile_size; ti++)
                for (tj = 0; tj < tile_size; tj++)
                    C[(row_start + ti) * N + (col_start + tj)] = sum[ti][tj];
        }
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
    if (argc < 5) {
        fprintf(stderr, "Uso: %s <N> <num_threads> <ripetizioni> <tile_size> [collapse: 0|1]\n", argv[0]);
        fprintf(stderr, "Nota: num_threads viene usato solo per il log.\n");
        fprintf(stderr, "      Il numero effettivo di thread va impostato con OMP_NUM_THREADS.\n");
        fprintf(stderr, "      Esempio (no collapse): OMP_NUM_THREADS=4 %s 1024 4 10 64 0\n", argv[0]);
        fprintf(stderr, "      Esempio (collapse):    OMP_NUM_THREADS=4 %s 1024 4 10 64 1\n", argv[0]);
        return 1;
    }
    int N           = atoi(argv[1]);
    int num_threads = atoi(argv[2]);
    int reps        = atoi(argv[3]);
    int tile_size   = atoi(argv[4]);
    int use_collapse = (argc >= 6) ? atoi(argv[5]) : 0;

    if (use_collapse != 0 && use_collapse != 1) {
        fprintf(stderr, "Errore: collapse deve essere 0 (no) oppure 1 (si)\n");
        return 1;
    }

    if (N % tile_size != 0) {
        fprintf(stderr, "Errore: N=%d non e' divisibile per tile_size=%d\n",
                N, tile_size);
        return 1;
    }

    if (tile_size > MAX_TILE) {
        fprintf(stderr, "Errore: tile_size massimo supportato e' %d\n", MAX_TILE);
        return 1;
    }

    srand(SEED);

    float* A      = (float*) malloc(sizeof(float) * N * N);
    float* B      = (float*) malloc(sizeof(float) * N * N);
    float* C      = (float*) malloc(sizeof(float) * N * N);
    float* C_ref  = (float*) malloc(sizeof(float) * N * N);
    double* times = (double*) malloc(sizeof(double) * reps);

    fill_random(A, N);
    fill_random(B, N);

    zero_matrix(C_ref, N);
    matmul_seq(A, B, C_ref, N);

    int r;
    for (r = 0; r < reps; r++) {
        zero_matrix(C, N);
        double t0 = omp_get_wtime();
        if (use_collapse) {
            matmul_element_tiled_collapse(A, B, C, N, num_threads, tile_size);
        } else {
            matmul_element_tiled_no_collapse(A, B, C, N, num_threads, tile_size);
        }
        times[r] = (omp_get_wtime() - t0) * 1000.0;
    }

    double avg = mean(times, reps);
    double std = stddev(times, reps, avg);
    if (use_collapse) {
        printf("[ELEMENT_TILED_COLLAPSE] N=%d threads=%d tile=%d reps=%d avg=%.3f ms std=%.3f ms verifica=%s\n",
               N, num_threads, tile_size, reps, avg, std,
               verify(C_ref, C, N) ? "OK" : "FALLITA");
    } else {
        printf("[ELEMENT_TILED] N=%d threads=%d tile=%d reps=%d avg=%.3f ms std=%.3f ms verifica=%s\n",
               N, num_threads, tile_size, reps, avg, std,
               verify(C_ref, C, N) ? "OK" : "FALLITA");
    }

    free(A); free(B); free(C); free(C_ref); free(times);
    return 0;
}
