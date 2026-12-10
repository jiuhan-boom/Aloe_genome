#!/usr/bin/env python3
# -*- coding: utf-8 -*-

import sys
import re

def extract_species(line):
    # 提取形如 Species|GeneID 的物种部分（| 左边）
    return re.findall(r'(\S+?)\|[^\s]+', line)

if len(sys.argv) != 3:
    print(f"用法: python {sys.argv[0]} input.collinearity output.collinearity")
    sys.exit(1)

input_file = sys.argv[1]
output_file = sys.argv[2]

with open(input_file, "r", encoding="utf-8", errors="ignore") as f:
    lines = f.readlines()

out_lines = []
block_buffer = []
species_set = set()
inside_block = False

for line in lines:
    if line.startswith("## Alignment"):
        # 处理上一块
        if inside_block and len(species_set) >= 3:
            out_lines.extend(block_buffer)
            out_lines.append("\n")
        # 开始新区块
        block_buffer = [line]
        species_set = set()
        inside_block = True

    elif line.strip() == "":
        if inside_block and len(species_set) >= 3:
            out_lines.extend(block_buffer)
            out_lines.append("\n")
        block_buffer = []
        species_set = set()
        inside_block = False

    else:
        block_buffer.append(line)
        species_in_line = extract_species(line)
        species_set.update(species_in_line)

# 最后一块处理
if inside_block and len(species_set) >= 3:
    out_lines.extend(block_buffer)
    out_lines.append("\n")

with open(output_file, "w", encoding="utf-8") as f:
    f.writelines(out_lines)

print(f"过滤完成：仅保留物种数 ≥ 3 的区块，结果已保存到 {output_file}")
