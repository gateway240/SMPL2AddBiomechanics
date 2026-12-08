#!/usr/bin/env bash
set -euo pipefail

BINARY="python"
EXEC_FILE="smpl2ab/smpl2addbio.py"
DATA_DIR="$HOME/data/kuopio-full-body-dataset-results/s03_aligned_pt_out"
RESULT_DIR="$HOME/data/kuopio-full-body-dataset-results/s03_aligned_nn_trc"
OSIM_MODEL="models/gait2392_full_og_bsm.osim"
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

	cmd=(
		"$BINARY"
		"$EXEC_FILE"
		"-i"
		"$DATA_DIR"/"$subject_id"
		"-o"
		"$RESULT_DIR"
		"--osim"
		"$OSIM_MODEL"
		"--no_confirm"
		"-F"
	)

	printf '%q ' "${cmd[@]}"
	echo

	"${cmd[@]}"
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
