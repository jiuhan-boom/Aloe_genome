#!/usr/bin/env python3

import os
from Bio import SeqIO

input_dir = "/data/gpfs03/ycui/wubin/Aloe/evolution2/iqtree/MSA"
output_file = "trimmed_files_lengths.txt"

with open(output_file, "w") as out:
    out.write("file_name\tseq_length\tnum_seqs\n")
    for filename in os.listdir(input_dir):
        if not filename.endswith(".trimmed"):
            continue
        filepath = os.path.join(input_dir, filename)
        records = list(SeqIO.parse(filepath, "fasta"))
        if not records:
            continue
        seq_len = len(records[0].seq)  # 对齐后所有序列长度都相同，取第一个即可
        num_seqs = len(records)
        out.write(f"{filename}\t{seq_len}\t{num_seqs}\n")

print(f"统计完成，结果写入 {output_file}")
