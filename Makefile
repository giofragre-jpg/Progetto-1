# ─────────────────────────────────────────────
#  Configurazione compilatore
# ─────────────────────────────────────────────
CXX      = g++
CXXFLAGS = -O3 -march=native -fopenmp -std=c++17 -lm

# ─────────────────────────────────────────────
#  Parametri benchmark
# ─────────────────────────────────────────────
SIZES      = 512 1024 2048 4096
THREADS    = 2 4 8 16 32 64 128
REPS       = 5

# Tile size fissa per bench_element e bench_element_schedule
TILE_SIZES = 64

# Tile sizes per lo studio dell'impatto sulla cache L1:
# 8x8 = 256 B  → molto sotto L1, overhead OpenMP dominante
# 16x16 = 1 KB → sotto L1
# 32x32 = 4 KB → sotto L1
# 64x64 = 16 KB → entra in L1 (32-64KB)
# 128x128 = 64 KB → al limite/oltre L1, in L2
# 256x256 = 256 KB → oltre L1, in L2
TILE_BENCH_SIZES = 8 16 32 64 128 256

# Schedule da confrontare per bench_rows_schedule e bench_element_schedule
SCHEDULES  = static dynamic guided

# Chunk size 0 = lascia scegliere il default a OpenMP
CHUNK_SIZE = 0

# Thread ottimali per dimensione (ricavati dal benchmark precedente):
THREADS_512  = 16
THREADS_1024 = 128
THREADS_2048 = 32
THREADS_4096 = 128

# ─────────────────────────────────────────────
#  Cartelle e file di output CSV
# ─────────────────────────────────────────────
RESULTS_DIR          = results
CSV_SEQ              = $(RESULTS_DIR)/bench_seq.csv
CSV_ROWS             = $(RESULTS_DIR)/bench_rows.csv
CSV_ELEMENT          = $(RESULTS_DIR)/bench_element.csv
CSV_ELEMENT_COLLAPSE = $(RESULTS_DIR)/bench_element_collapse.csv
CSV_TILE             = $(RESULTS_DIR)/bench_tile.csv
CSV_TILE_COLLAPSE    = $(RESULTS_DIR)/bench_tile_collapse.csv
CSV_ROWS_SCHED       = $(RESULTS_DIR)/bench_rows_schedule.csv
CSV_ELEMENT_SCHED    = $(RESULTS_DIR)/bench_element_schedule.csv
CSV_ELEMENT_SCHED_COLLAPSE = $(RESULTS_DIR)/bench_element_schedule_collapse.csv

# ─────────────────────────────────────────────
#  Conversioni output → CSV  (sed)
#
#  Output di ogni eseguibile:
#  [SEQ]            N=<N> reps=<reps> avg=<avg> ms std=<std> ms
#  [ROWS]           N=<N> threads=<T> reps=<reps> avg=<avg> ms std=<std> ms verifica=<OK|FALLITA>
#  [ELEMENT_TILED]  N=<N> threads=<T> tile=<tile> reps=<reps> avg=<avg> ms std=<std> ms verifica=<OK|FALLITA>
#  [ELEMENT_TILED_COLLAPSE] N=<N> threads=<T> tile=<tile> reps=<reps> avg=<avg> ms std=<std> ms verifica=<OK|FALLITA>
#  [ROWS_SCHED]     N=<N> threads=<T> chunk=<chunk> schedule=<sched> reps=<reps> avg=<avg> ms std=<std> ms verifica=<OK|FALLITA>
#  [ELEMENT_SCHED]  N=<N> threads=<T> tile=<tile> chunk=<chunk> schedule=<sched> reps=<reps> avg=<avg> ms std=<std> ms verifica=<OK|FALLITA>
#  [ELEMENT_SCHED_COLLAPSE] N=<N> threads=<T> tile=<tile> chunk=<chunk> schedule=<sched> reps=<reps> avg=<avg> ms std=<std> ms verifica=<OK|FALLITA>
# ─────────────────────────────────────────────

SEQ_TO_CSV = sed 's/\[SEQ\] N=\([0-9]*\) reps=[0-9]* avg=\([0-9.]*\) ms std=\([0-9.]*\) ms/SEQ,\1,,,\2,\3/'

ROWS_TO_CSV = sed 's/\[ROWS\] N=\([0-9]*\) threads=\([0-9]*\) reps=[0-9]* avg=\([0-9.]*\) ms std=\([0-9.]*\) ms verifica=\([A-Z]*\)/ROWS,\1,\2,,\3,\4,\5/'

ELEMENT_TO_CSV = sed 's/\[ELEMENT_TILED\] N=\([0-9]*\) threads=\([0-9]*\) tile=\([0-9]*\) reps=[0-9]* avg=\([0-9.]*\) ms std=\([0-9.]*\) ms verifica=\([A-Z]*\)/ELEMENT_TILED,\1,\2,\3,\4,\5,\6/'

ELEMENT_COLLAPSE_TO_CSV = sed 's/\[ELEMENT_TILED_COLLAPSE\] N=\([0-9]*\) threads=\([0-9]*\) tile=\([0-9]*\) reps=[0-9]* avg=\([0-9.]*\) ms std=\([0-9.]*\) ms verifica=\([A-Z]*\)/ELEMENT_TILED_COLLAPSE,\1,\2,\3,\4,\5,\6/'

# Trasformazione output → CSV per ROWS_SCHED:[ROWS_SCHED] N=512 threads=4 chunk=0 schedule=static reps=10 avg=3.200 ms std=0.150 ms verifica=OK
# → ROWS_SCHED,512,4,0,static,3.200,0.150,OK
ROWS_SCHED_TO_CSV = sed 's/\[ROWS_SCHED\] N=\([0-9]*\) threads=\([0-9]*\) chunk=\([0-9]*\) schedule=\([a-z]*\) reps=[0-9]* avg=\([0-9.]*\) ms std=\([0-9.]*\) ms verifica=\([A-Z]*\)/ROWS_SCHED,\1,\2,\3,\4,\5,\6,\7/'

# Trasformazione output → CSV per ELEMENT_SCHED:[ELEMENT_SCHED] N=512 threads=4 tile=64 chunk=0 schedule=static reps=10 avg=3.100 ms std=0.140 ms verifica=OK
# → ELEMENT_SCHED,512,4,64,0,static,3.100,0.140,OK
ELEMENT_SCHED_TO_CSV = sed 's/\[ELEMENT_SCHED\] N=\([0-9]*\) threads=\([0-9]*\) tile=\([0-9]*\) chunk=\([0-9]*\) schedule=\([a-z]*\) reps=[0-9]* avg=\([0-9.]*\) ms std=\([0-9.]*\) ms verifica=\([A-Z]*\)/ELEMENT_SCHED,\1,\2,\3,\4,\5,\6,\7,\8/'

ELEMENT_SCHED_COLLAPSE_TO_CSV = sed 's/\[ELEMENT_SCHED_COLLAPSE\] N=\([0-9]*\) threads=\([0-9]*\) tile=\([0-9]*\) chunk=\([0-9]*\) schedule=\([a-z]*\) reps=[0-9]* avg=\([0-9.]*\) ms std=\([0-9.]*\) ms verifica=\([A-Z]*\)/ELEMENT_SCHED_COLLAPSE,\1,\2,\3,\4,\5,\6,\7,\8/'

# ─────────────────────────────────────────────
#  Build eseguibili
# ─────────────────────────────────────────────
build: matmul_seq matmul_rows matmul_element matmul_rows_schedule matmul_element_schedule

matmul_seq: src/matmul_seq.cpp
	$(CXX) $(CXXFLAGS) -o matmul_seq src/matmul_seq.cpp

matmul_rows: src/matmul_rows.cpp
	$(CXX) $(CXXFLAGS) -o matmul_rows src/matmul_rows.cpp

matmul_element: src/matmul_element.cpp
	$(CXX) $(CXXFLAGS) -o matmul_element src/matmul_element.cpp

matmul_rows_schedule: src/matmul_rows_schedule.cpp
	$(CXX) $(CXXFLAGS) -o matmul_rows_schedule src/matmul_rows_schedule.cpp

matmul_element_schedule: src/matmul_element_schedule.cpp
	$(CXX) $(CXXFLAGS) -o matmul_element_schedule src/matmul_element_schedule.cpp

# ─────────────────────────────────────────────
#  Test di correttezza (3 ripetizioni, N piccoli)
#  Solo a terminale, senza CSV
# ─────────────────────────────────────────────
test: build
	@echo "=== TEST DI CORRETTEZZA ==="
	@for size in 256 512; do \
		echo "-- N=$$size --"; \
		./matmul_seq                                          $$size 3; \
		OMP_NUM_THREADS=4 ./matmul_rows                      $$size 4 3 0; \
		OMP_NUM_THREADS=4 ./matmul_element                   $$size 4 3 32 0; \
		OMP_NUM_THREADS=4 ./matmul_rows_schedule             $$size 4 3 0 static 0; \
		OMP_NUM_THREADS=4 ./matmul_element_schedule          $$size 4 3 32 0 static 0; \
		OMP_NUM_THREADS=4 ./matmul_rows                      $$size 4 3 1; \
		OMP_NUM_THREADS=4 ./matmul_rows_schedule             $$size 4 3 0 static 1; \
		OMP_NUM_THREADS=4 ./matmul_element                   $$size 4 3 32 1; \
		OMP_NUM_THREADS=4 ./matmul_element_schedule          $$size 4 3 32 0 static 1; \
	done
	@echo "=== COMPLETATO ==="

# ─────────────────────────────────────────────
#  bench_seq → bench_seq.csv
#  CSV: version,N,threads,tile,avg_ms,std_ms
# ─────────────────────────────────────────────
bench_seq: matmul_seq
	@mkdir -p $(RESULTS_DIR)
	@echo "version,N,threads,tile,avg_ms,std_ms" > $(CSV_SEQ)
	@echo "=== BENCHMARK SEQUENZIALE ($(REPS) reps) ==="
	@for size in $(SIZES); do \
		echo "--- N=$$size ---"; \
		./matmul_seq $$size $(REPS) | tee /dev/tty | $(SEQ_TO_CSV) | grep "^SEQ" >> $(CSV_SEQ); \
	done
	@echo "=== FATTO === → $(CSV_SEQ)"

# ─────────────────────────────────────────────
#  bench_rows → bench_rows.csv
#  CSV: version,N,threads,tile,avg_ms,std_ms,verifica
# ─────────────────────────────────────────────
bench_rows: matmul_rows
	@mkdir -p $(RESULTS_DIR)
	@echo "version,N,threads,tile,avg_ms,std_ms,verifica" > $(CSV_ROWS)
	@echo "=== BENCHMARK ROWS ($(REPS) reps) ==="
	@for size in $(SIZES); do \
		echo "--- N=$$size ---"; \
		for t in $(THREADS); do \
			OMP_NUM_THREADS=$$t ./matmul_rows $$size $$t $(REPS) | tee /dev/tty | $(ROWS_TO_CSV) | grep "^ROWS" >> $(CSV_ROWS); \
		done; \
	done
	@echo "=== FATTO === → $(CSV_ROWS)"

# ─────────────────────────────────────────────
#  bench_element → bench_element.csv
#  CSV: version,N,threads,tile,avg_ms,std_ms,verifica
# ─────────────────────────────────────────────
bench_element: matmul_element
	@mkdir -p $(RESULTS_DIR)
	@echo "version,N,threads,tile,avg_ms,std_ms,verifica" > $(CSV_ELEMENT)
	@echo "=== BENCHMARK ELEMENT TILED ($(REPS) reps) ==="
	@for size in $(SIZES); do \
		echo "--- N=$$size ---"; \
		for t in $(THREADS); do \
			for tile in $(TILE_SIZES); do \
				OMP_NUM_THREADS=$$t ./matmul_element $$size $$t $(REPS) $$tile 0 | tee /dev/tty | $(ELEMENT_TO_CSV) | grep "^ELEMENT" >> $(CSV_ELEMENT); \
			done; \
		done; \
	done
	@echo "=== FATTO === → $(CSV_ELEMENT)"

# ─────────────────────────────────────────────
#  bench_element_collapse → bench_element_collapse.csv
#  Stessi parametri di bench_element, ma collapse(2) abilitato
# ─────────────────────────────────────────────
bench_element_collapse: matmul_element
	@mkdir -p $(RESULTS_DIR)
	@echo "version,N,threads,tile,avg_ms,std_ms,verifica" > $(CSV_ELEMENT_COLLAPSE)
	@echo "=== BENCHMARK ELEMENT TILED CON COLLAPSE ($(REPS) reps) ==="
	@for size in $(SIZES); do \
		echo "--- N=$$size ---"; \
		for t in $(THREADS); do \
			for tile in $(TILE_SIZES); do \
				OMP_NUM_THREADS=$$t ./matmul_element $$size $$t $(REPS) $$tile 1 | tee /dev/tty | $(ELEMENT_COLLAPSE_TO_CSV) | grep "^ELEMENT" >> $(CSV_ELEMENT_COLLAPSE); \
			done; \
		done; \
	done
	@echo "=== FATTO === → $(CSV_ELEMENT_COLLAPSE)"

# ─────────────────────────────────────────────
#  bench_tile → bench_tile.csv
#  Thread ottimali per ogni N, varia tile size
#  CSV: version,N,threads,tile,avg_ms,std_ms,verifica
# ─────────────────────────────────────────────
bench_tile: matmul_element
	@mkdir -p $(RESULTS_DIR)
	@echo "version,N,threads,tile,avg_ms,std_ms,verifica" > $(CSV_TILE)
	@echo "=== BENCHMARK TILE SIZE - THREAD OTTIMALI ($(REPS) reps) ==="
	@echo "Nota: 8x8=256B | 16x16=1KB | 32x32=4KB | 64x64=16KB | 128x128=64KB | 256x256=256KB"
	@for size in 512 1024 2048 4096; do \
		if   [ $$size -eq 512  ]; then t=$(THREADS_512);  \
		elif [ $$size -eq 1024 ]; then t=$(THREADS_1024); \
		elif [ $$size -eq 2048 ]; then t=$(THREADS_2048); \
		else                           t=$(THREADS_4096); fi; \
		echo "--- N=$$size (threads=$$t) ---"; \
		for tile in $(TILE_BENCH_SIZES); do \
			if [ $$(($$size % $$tile)) -eq 0 ]; then \
				OMP_NUM_THREADS=$$t ./matmul_element $$size $$t $(REPS) $$tile 0 | tee /dev/tty | $(ELEMENT_TO_CSV) | grep "^ELEMENT" >> $(CSV_TILE); \
			else \
				echo "[SKIP] N=$$size non divisibile per tile=$$tile"; \
			fi; \
		done; \
	done
	@echo "=== FATTO === → $(CSV_TILE)"

# ─────────────────────────────────────────────
#  bench_tile_collapse → bench_tile_collapse.csv
#  Stessa matrice/thread ottimali di bench_tile, con collapse(2)
# ─────────────────────────────────────────────
bench_tile_collapse: matmul_element
	@mkdir -p $(RESULTS_DIR)
	@echo "version,N,threads,tile,avg_ms,std_ms,verifica" > $(CSV_TILE_COLLAPSE)
	@echo "=== BENCHMARK TILE SIZE CON COLLAPSE - THREAD OTTIMALI ($(REPS) reps) ==="
	@for size in 512 1024 2048 4096; do \
		if   [ $$size -eq 512  ]; then t=$(THREADS_512);  \
		elif [ $$size -eq 1024 ]; then t=$(THREADS_1024); \
		elif [ $$size -eq 2048 ]; then t=$(THREADS_2048); \
		else                           t=$(THREADS_4096); fi; \
		echo "--- N=$$size (threads=$$t) ---"; \
		for tile in $(TILE_BENCH_SIZES); do \
			if [ $$(($$size % $$tile)) -eq 0 ]; then \
				OMP_NUM_THREADS=$$t ./matmul_element $$size $$t $(REPS) $$tile 1 | tee /dev/tty | $(ELEMENT_COLLAPSE_TO_CSV) | grep "^ELEMENT" >> $(CSV_TILE_COLLAPSE); \
			else \
				echo "[SKIP] N=$$size non divisibile per tile=$$tile"; \
			fi; \
		done; \
	done
	@echo "=== FATTO === → $(CSV_TILE_COLLAPSE)"

# ─────────────────────────────────────────────
#  bench_rows_schedule → bench_rows_schedule.csv
#  Varia schedule (static/dynamic/guided) e numero di thread.
#  chunk_size fisso a CHUNK_SIZE (default 0 = OpenMP default).
#  CSV: version,N,threads,chunk_size,schedule,avg_ms,std_ms,verifica
# ─────────────────────────────────────────────
bench_rows_schedule: matmul_rows_schedule
	@mkdir -p $(RESULTS_DIR)
	@echo "version,N,threads,chunk_size,schedule,avg_ms,std_ms,verifica" > $(CSV_ROWS_SCHED)
	@echo "=== BENCHMARK ROWS SCHEDULE ($(REPS) reps, chunk=$(CHUNK_SIZE)) ==="
	@for size in $(SIZES); do \
		echo "--- N=$$size ---"; \
		for t in $(THREADS); do \
			for sched in $(SCHEDULES); do \
				OMP_NUM_THREADS=$$t ./matmul_rows_schedule $$size $$t $(REPS) $(CHUNK_SIZE) $$sched 0 | tee /dev/tty | $(ROWS_SCHED_TO_CSV) | grep "^ROWS_SCHED" >> $(CSV_ROWS_SCHED); \
			done; \
		done; \
	done
	@echo "=== FATTO === → $(CSV_ROWS_SCHED)"

# ─────────────────────────────────────────────
#  bench_element_schedule → bench_element_schedule.csv
#  Varia schedule (static/dynamic/guided) e numero di thread.
#  Tile size fissa a TILE_SIZES, chunk_size fisso a CHUNK_SIZE.
#  CSV: version,N,threads,tile,chunk_size,schedule,avg_ms,std_ms,verifica
# ─────────────────────────────────────────────
bench_element_schedule: matmul_element_schedule
	@mkdir -p $(RESULTS_DIR)
	@echo "version,N,threads,tile,chunk_size,schedule,avg_ms,std_ms,verifica" > $(CSV_ELEMENT_SCHED)
	@echo "=== BENCHMARK ELEMENT SCHEDULE ($(REPS) reps, tile=$(TILE_SIZES), chunk=$(CHUNK_SIZE)) ==="
	@for size in $(SIZES); do \
		echo "--- N=$$size ---"; \
		for t in $(THREADS); do \
			for sched in $(SCHEDULES); do \
				for tile in $(TILE_SIZES); do \
					if [ $$(($$size % $$tile)) -eq 0 ]; then \
						OMP_NUM_THREADS=$$t ./matmul_element_schedule $$size $$t $(REPS) $$tile $(CHUNK_SIZE) $$sched 0 | tee /dev/tty | $(ELEMENT_SCHED_TO_CSV) | grep "^ELEMENT_SCHED" >> $(CSV_ELEMENT_SCHED); \
					else \
						echo "[SKIP] N=$$size non divisibile per tile=$$tile"; \
					fi; \
				done; \
			done; \
		done; \
	done
	@echo "=== FATTO === → $(CSV_ELEMENT_SCHED)"

# ─────────────────────────────────────────────
#  bench_element_schedule_collapse → bench_element_schedule_collapse.csv
#  Stessi parametri di bench_element_schedule, con collapse(2)
# ─────────────────────────────────────────────
bench_element_schedule_collapse: matmul_element_schedule
	@mkdir -p $(RESULTS_DIR)
	@echo "version,N,threads,tile,chunk_size,schedule,avg_ms,std_ms,verifica" > $(CSV_ELEMENT_SCHED_COLLAPSE)
	@echo "=== BENCHMARK ELEMENT SCHEDULE CON COLLAPSE ($(REPS) reps, tile=$(TILE_SIZES), chunk=$(CHUNK_SIZE)) ==="
	@for size in $(SIZES); do \
		echo "--- N=$$size ---"; \
		for t in $(THREADS); do \
			for sched in $(SCHEDULES); do \
				for tile in $(TILE_SIZES); do \
					if [ $$(($$size % $$tile)) -eq 0 ]; then \
						OMP_NUM_THREADS=$$t ./matmul_element_schedule $$size $$t $(REPS) $$tile $(CHUNK_SIZE) $$sched 1 | tee /dev/tty | $(ELEMENT_SCHED_COLLAPSE_TO_CSV) | grep "^ELEMENT_SCHED_COLLAPSE" >> $(CSV_ELEMENT_SCHED_COLLAPSE); \
					else \
						echo "[SKIP] N=$$size non divisibile per tile=$$tile"; \
					fi; \
				done; \
			done; \
		done; \
	done
	@echo "=== FATTO === → $(CSV_ELEMENT_SCHED_COLLAPSE)"

# ─────────────────────────────────────────────
#  bench: tutti i benchmark in sequenza
# ─────────────────────────────────────────────
bench: bench_seq bench_rows bench_element bench_tile bench_rows_schedule bench_element_schedule

# ─────────────────────────────────────────────
#  bench_all: tutti i benchmark automatici
#  Include no-collapse (default) + collapse per confronto
# ─────────────────────────────────────────────
bench_all: bench_seq bench_rows bench_element bench_tile bench_rows_schedule bench_element_schedule bench_element_collapse bench_tile_collapse bench_element_schedule_collapse

# bench_collapse: confronto collapse/no-collapse per element, lasciando rows invariato
bench_collapse: bench_element_collapse bench_tile_collapse bench_element_schedule_collapse

# make all ora esegue tutta la suite benchmark automaticamente
all: bench_all

# ─────────────────────────────────────────────
#  Clean
# ─────────────────────────────────────────────
clean:
	rm -f matmul_seq matmul_rows matmul_element matmul_rows_schedule matmul_element_schedule

clean_results:
	rm -rf $(RESULTS_DIR)

.PHONY: all build test bench bench_all bench_collapse \
	bench_seq bench_rows bench_element bench_element_collapse \
	bench_tile bench_tile_collapse \
	bench_rows_schedule bench_element_schedule bench_element_schedule_collapse \
        clean clean_results
