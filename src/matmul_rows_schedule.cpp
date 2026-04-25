#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <omp.h>

#define SEED 42

static void fill_random(float* M, int N) {
    for (int i = 0; i < N * N; i++)
        M[i] = (float)rand() / (float)RAND_MAX;
}

static void zero_matrix(float* M, int N) {
    memset(M, 0, sizeof(float) * (size_t)N * N);
}

static void matmul_seq(float* A, float* B, float* C, int N) {
    for (int i = 0; i < N; i++)
        for (int k = 0; k < N; k++) {
            float a_ik = A[i * N + k];
            for (int j = 0; j < N; j++)
                C[i * N + j] += a_ik * B[k * N + j];
        }
}

static void matmul_rows_schedule(float* A, float* B, float* C,
                                  int N, int chunk_size,
                                  omp_sched_t sched_kind) {
    omp_set_schedule(sched_kind, chunk_size);

    #pragma omp parallel for schedule(runtime) \
        shared(A, B, C, N)
    for (int i = 0; i < N; i++)
        for (int k = 0; k < N; k++) {
            const float a_ik = A[i * N + k];
            for (int j = 0; j < N; j++)
                C[i * N + j] += a_ik * B[k * N + j];
        }
    }

static int verify(float* C_ref, float* C_test, int N) {
    const float tol = 1e-3f;
    for (int i = 0; i < N * N; i++) {
        float d = C_ref[i] - C_test[i];
        if (d < 0.0f) d = -d;
        if (d > tol) return 0;
    }
    return 1;
}

static double mean_val(double* t, int reps) {
    double s = 0.0;
    for (int i = 0; i < reps; i++) s += t[i];
    return s / reps;
}

static double stddev_val(double* t, int reps, double avg) {
    double s = 0.0;
    for (int i = 0; i < reps; i++) { double d = t[i] - avg; s += d * d; }
    return sqrt(s / (reps - 1));
}

static const char* parse_schedule(const char* s, omp_sched_t* out) {
    if (strcmp(s, "static")  == 0) { *out = omp_sched_static;  return "static";  }
    if (strcmp(s, "dynamic") == 0) { *out = omp_sched_dynamic; return "dynamic"; }
    if (strcmp(s, "guided")  == 0) { *out = omp_sched_guided;  return "guided";  }
    return NULL;
}

int main(int argc, char* argv[]) {
    if (argc < 6) {
        fprintf(stderr,
            "Uso: %s <N> <num_threads> <ripetizioni> <chunk_size> <schedule: static|dynamic|guided>\n"
            "  chunk_size=0 usa il default OpenMP per lo schedule scelto\n"
            "Esempio: %s 1024 8 10 0 static\n", argv[0], argv[0]);
        return 1;
    }

    const int   N           = atoi(argv[1]);
    const int   num_threads = atoi(argv[2]);
    const int   reps        = atoi(argv[3]);
    const int   chunk_size  = atoi(argv[4]);
    omp_sched_t sched_kind;
    const char* sched_name  = parse_schedule(argv[5], &sched_kind);

    if (!sched_name) {
        fprintf(stderr, "Errore: schedule deve essere 'static', 'dynamic' o 'guided'\n");
        return 1;
    }

    srand(SEED);

    float*  A     = (float*)  malloc(sizeof(float)  * (size_t)N * N);
    float*  B     = (float*)  malloc(sizeof(float)  * (size_t)N * N);
    float*  C     = (float*)  malloc(sizeof(float)  * (size_t)N * N);
    float*  C_ref = (float*)  malloc(sizeof(float)  * (size_t)N * N);
    double* times = (double*) malloc(sizeof(double) * reps);

    fill_random(A, N);
    fill_random(B, N);
    zero_matrix(C_ref, N);
    matmul_seq(A, B, C_ref, N);

    for (int r = 0; r < reps; r++) {
        zero_matrix(C, N);
        double t0 = omp_get_wtime();
        matmul_rows_schedule(A, B, C, N, chunk_size, sched_kind);
        times[r] = (omp_get_wtime() - t0) * 1000.0;
    }

    const double avg = mean_val(times, reps);
    const double std = stddev_val(times, reps, avg);
    const char*  ok  = verify(C_ref, C, N) ? "OK" : "FALLITA";

        printf("[ROWS_SCHED] N=%d threads=%d chunk=%d schedule=%s reps=%d avg=%.3f ms std=%.3f ms verifica=%s\n",
            N, num_threads, chunk_size, sched_name, reps, avg, std, ok);

    free(A); free(B); free(C); free(C_ref); free(times);
    return 0;
}
