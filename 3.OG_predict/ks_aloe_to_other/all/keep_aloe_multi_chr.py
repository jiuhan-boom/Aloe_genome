#!/usr/bin/env python3
# -*- coding: utf-8 -*-

import sys
import re

def extract_species_and_chr(line):
    """
    返回该行的物种列表和 Aloe 的染色体编号（集合形式）
    """
    match = re.findall(r'(\S+?)\|([^\s]+)', line)
    species_list = []
    aloe_chr_set = set()
    for sp, gene in match:
        species_list.append(sp)
        if sp == "Aloe":
            # 尝试从 gene 名称中提取染色体，例如 Chr1_fragment231_00017 -> Chr1
            chr_match = re.match(r'(Chr[^\_]+)', gene)
            if chr_match:
                aloe_chr_set.add(chr_match.group(1))
    return species_list, aloe_chr_set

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
aloe_chr_set = set()
inside_block = False

for line in lines:
    if line.startswith("## Alignment"):
        # 处理上一块
        if inside_block:
            if len(species_set) >= 2 and len(aloe_chr_set) >= 2:
                out_lines.extend(block_buffer)
                out_lines.append("\n")
        # 开始新区块
        block_buffer = [line]
        species_set = set()
        aloe_chr_set = set()
        inside_block = True

    elif line.strip() == "":
        if inside_block:
            if len(species_set) >= 2 and len(aloe_chr_set) >= 2:
                out_lines.extend(block_buffer)
                out_lines.append("\n")
        block_buffer = []
        species_set = set()
        aloe_chr_set = set()
        inside_block = False

    else:
        block_buffer.append(line)
        species_list, chr_set = extract_species_and_chr(line)
        species_set.update(species_list)
        aloe_chr_set.update(chr_set)

# 文件最后一块
if inside_block:
    if len(species_set) >= 2 and len(aloe_chr_set) >= 2:
        out_lines.extend(block_buffer)
        out_lines.append("\n")

with open(output_file, "w", encoding="utf-8") as f:
    f.writelines(out_lines)

print(f"过滤完成：仅保留含≥2物种且 Aloe 跨染色体的区块，结果已保存到 {output_file}")
