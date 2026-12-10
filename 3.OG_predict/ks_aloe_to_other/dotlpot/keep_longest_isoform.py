from Bio import SeqIO
import sys
import re

input_faa = "Agave_tequilana_id.faa"   # 修改成你的文件名
output_faa = "Agave_tequilana_longest.faa"

seq_dict = {}

# 读取所有序列
for record in SeqIO.parse(input_faa, "fasta"):
    # 提取主ID，比如去掉".2" ".3"后缀
    main_id = re.sub(r'\.\d+$', '', record.id)
    # 如果还没记录，或者当前序列比之前最长的长，则更新
    if main_id not in seq_dict or len(record.seq) > len(seq_dict[main_id].seq):
        seq_dict[main_id] = record

# 写出保留的最长剪切体
with open(output_faa, "w") as out_f:
    SeqIO.write(seq_dict.values(), out_f, "fasta")
