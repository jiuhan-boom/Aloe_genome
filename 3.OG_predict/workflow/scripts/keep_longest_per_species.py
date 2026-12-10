#!/usr/bin/env python3

import os
import argparse
from Bio import SeqIO
from collections import defaultdict

def keep_longest_per_species(input_dir, output_dir):
    os.makedirs(output_dir, exist_ok=True)

    for filename in os.listdir(input_dir):
        if not filename.endswith(".fa"):
            continue
        
        input_path = os.path.join(input_dir, filename)
        output_path = os.path.join(output_dir, filename)

        species_best_seq = {}

        for record in SeqIO.parse(input_path, "fasta"):
            species = record.id.split("|")[0]
            seq_len = len(record.seq)

            # 如果没有这个物种，或当前序列更长，则更新
            if (species not in species_best_seq) or (seq_len > len(species_best_seq[species].seq)):
                species_best_seq[species] = record

        # 写入输出文件
        if species_best_seq:
            SeqIO.write(species_best_seq.values(), output_path, "fasta")

    print(f"处理完成，所有文件输出到：{output_dir}")

def main():
    parser = argparse.ArgumentParser(description="对每个fa文件，每个物种保留最长的序列")
    parser.add_argument("-i", "--input", required=True, help="输入目录，包含多个 .fa 文件")
    parser.add_argument("-o", "--output", required=True, help="输出目录，保存筛选后FASTA文件")

    args = parser.parse_args()

    keep_longest_per_species(args.input, args.output)

if __name__ == "__main__":
    main()
