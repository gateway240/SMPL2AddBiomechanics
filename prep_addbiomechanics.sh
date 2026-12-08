#!/usr/bin/env bash
set -euo pipefail

BINARY="python"
EXEC_FILE="smpl2ab/smpl2addbio.py"
RESULT_DIR="$HOME/data/kuopio-full-body-dataset-results/s03_aligned_nn_trc"
MAX_JOBS=22

PARTICIPANTS=(
	# "01"
	# "02"
	# "03"
	# "04"
	# "05"
	# "06"
	# "07"
	# "08"
	# "09"
	# "10"
	"11"
	# "12"
	# "13"
)

pids=()
failed=0

# --- kill whole process group on Ctrl+C ---
cleanup() {
	echo "Caught interrupt —killing tracked jobs..."

	for pid in "${pids[@]}"; do
		# Kill child processes first
		pkill -TERM -P "$pid" 2>/dev/null || true

		# Then kill the wrapper process
		kill -TERM "$pid" 2>/dev/null || true
	done

	wait 2>/dev/null || true
	exit 1
}
trap cleanup INT TERM

process_job() {
	local subject_id="$1"

	echo "Processing $subject_id"
	dir="$RESULT_DIR/$subject_id/trials"
	out_dir="$RESULT_DIR/$subject_id/organized"

	mkdir -p "$out_dir"

	for file in "$dir"/*; do
		[[ -f "$file" ]] || continue

		filename=$(basename "$file")
		name="${filename%.*}"

		mkdir -p "$out_dir/$name"
		cp "$file" "$out_dir/$name/markers.trc"
	done
}

# Run jobs in parallel
# https://www.commandinline.com/shell-script-parallel-execution/
for job in "${PARTICIPANTS[@]}"; do
	process_job $job &

	pids+=($!)

	while (($(jobs -rp | wc -l) >= MAX_JOBS)); do
		wait -n
	done
done

for pid in "${pids[@]}"; do
  if ! wait "$pid"; then
    echo "Job PID $pid failed"
    (( failed++ )) || true
  fi
done

if (( failed > 0 )); then
  echo "$failed job(s) failed"
  exit 1
fi
echo "All jobs succeeded"
