from pathlib import Path
import shutil
import re

# Configure these paths
source_dir = Path("output/trials")
destination_root = Path("~/data/uwb/results").expanduser()

pattern = re.compile(r"^subject_(\d{1,2})-.*\.(\w+)$")

for file in source_dir.iterdir():
    if not file.is_file():
        continue

    match = pattern.match(file.name)
    if not match:
        print(f"Skipping {file.name}")
        continue

    subject = int(match.group(1))
    folder = f"{subject:02d}"      # 0 -> "00", 7 -> "07", 12 -> "12"

    dest_dir = destination_root / folder
    new_name = f"data_{file.stem}_markers{file.suffix}"

    if not dest_dir.exists():
        print(f"Destination folder {dest_dir} does not exist.")
        continue

    dest_file = dest_dir / new_name

    shutil.copy(str(file), str(dest_file))
    print(f"Copied {file.name} -> {dest_file}")