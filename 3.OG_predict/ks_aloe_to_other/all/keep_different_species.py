#!/usr/bin/env python3
# -*- coding: utf-8 -*-

import sys
import re

def is_alignment_header(line: str) -> bool:
    return line.startswith("## Alignment")

# 从一行中抓取两个基因ID，并返回它们的物种前缀(即 '|' 左侧的部分)
def extract_species_from_line(line: str):
    # 匹配类似 Agave|AgateWBH2.01G024200 的片段
    tokens = re.findall(r'(\S+?)\|[^\s]+', line)
    # 期望每个共线性配对行里恰好能抓到两个基因ID
    if len(tokens) >= 2:
        return tokens[0], tokens[1]
    return None

def main():
    if len(sys.argv) != 3:
        print(USAGE.strip())
        sys.exit(1)

    in_path, out_path = sys.argv[1], sys.argv[2]

    with open(in_path, "r", encoding="utf-8", errors="ignore") as f:
        lines = f.readlines()

    preface = []        # 写在第一个 Alignment 之前的注释/参数等
    out_lines = []      # 输出结果
    block_buf = []      # 当前区块缓冲
    keep_block = False  # 当前区块是否保留
    decided = False     # 是否已判定当前区块跨/同物种
    seen_alignment = False

    kept, dropped = 0, 0

    for line in lines:
        if not seen_alignment and not is_alignment_header(line):
            # Alignment 前的内容(如参数/注释)，原样保留
            preface.append(line)
            continue

        if is_alignment_header(line):
            # 输出上一个区块
            if seen_alignment:
                if keep_block and block_buf:
                    out_lines.extend(block_buf)
                    if not block_buf[-1].endswith("\n"):
                        out_lines.append("\n")
                    out_lines.append("\n")
                    kept += 1
                elif block_buf:
                    dropped += 1
            # 开始新区块
            seen_alignment = True
            block_buf = [line]
            keep_block = False
            decided = False
            continue

        # 仍在某个区块内部
        block_buf.append(line)

        # 仅在尚未判定时，尝试从数据行提取两个基因ID来判断物种是否不同
        if not decided and '|' in line:
            sp = extract_species_from_line(line)
            if sp:
                s1, s2 = sp
                keep_block = (s1 != s2)
                decided = True

        # 空行视为区块结束——在遇到下一条 Alignment 之前也可能先遇到空行
        if line.strip() == "":
            if decided:
                if keep_block and block_buf:
                    out_lines.extend(block_buf)
                    kept += 1
                else:
                    dropped += 1
            # 重置等待下一块（若没有立即新的 Alignment，会继续累积直到下一个 header）
            block_buf = []
            keep_block = False
            decided = False

    # 文件末尾可能没有空行/没有新的 Alignment 触发写出，收尾处理
    if seen_alignment and block_buf:
        if decided and keep_block:
            out_lines.extend(block_buf)
            kept += 1
        else:
            dropped += 1

    # 写出：先写前言部分，再写筛选后的区块
    with open(out_path, "w", encoding="utf-8") as f:
        if preface:
            f.writelines(preface)
            if not (preface and preface[-1].endswith("\n")):
                f.write("\n")
        f.writelines(out_lines)

    print(f"完成：保留跨物种区块 {kept} 个，丢弃同物种区块 {dropped} 个。结果已写入 {out_path}")

if __name__ == "__main__":
    main()
