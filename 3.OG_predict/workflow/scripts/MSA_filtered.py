import os
import shutil

msa_dir = "/data/gpfs03/ycui/wubin/Aloe/evolution2/iqtree/MSA"
filtered_dir = "/data/gpfs03/ycui/wubin/Aloe/evolution2/iqtree/MSA_filtered"
os.makedirs(filtered_dir, exist_ok=True)

lengths_file = "trimmed_files_lengths.txt"

with open(lengths_file) as f:
    next(f)  # 跳过表头
    for line in f:
        parts = line.strip().split("\t")
        if len(parts) < 3:
            continue
        filename, seq_length_str, _ = parts
        try:
            seq_length = int(seq_length_str)
        except ValueError:
            continue
        if seq_length > 150:
            src = os.path.join(msa_dir, filename)
            dst = os.path.join(filtered_dir, filename)
            if os.path.exists(src):
                shutil.copy2(src, dst)
                print(f"复制 {filename} 到 {filtered_dir}")
            else:
                print(f"文件不存在: {src}")
