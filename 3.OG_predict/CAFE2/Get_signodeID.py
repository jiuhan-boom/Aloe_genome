import pandas as pd
import numpy as np

# 读取数据
p_values = pd.read_csv("Base_branch_probabilities.tab", sep="\t")
changes = pd.read_csv("Base_change.tab", sep="\t")

# 转换 Aloe_vera<11> 列为数值
p_values['Aloe_vera<11>'] = pd.to_numeric(p_values['Aloe_vera<11>'], errors='coerce')
changes['Aloe_vera<11>'] = pd.to_numeric(changes['Aloe_vera<11>'], errors='coerce')

# 按 Base_change 的 FamilyID 顺序提取 p_values 对应行
p_values_sorted = changes[['FamilyID']].merge(
    p_values[['FamilyID', 'Aloe_vera<11>']], on='FamilyID', how='left'
)

# 筛选显著 p < 0.05 的 FamilyID
sig_idx = p_values_sorted['Aloe_vera<11>'] < 0.05
sig_family = p_values_sorted.loc[sig_idx, 'FamilyID']

# 提取对应 Base_change 的值
changes_sub = changes.set_index('FamilyID').loc[sig_family, 'Aloe_vera<11>']

# 根据正负号生成输出列表
output_list = []
for fid, value in changes_sub.items():
    if value > 0:
        output_list.append(f"{fid} Expansion")
    elif value < 0:
        output_list.append(f"{fid} Contraction")

# 输出到屏幕
for line in output_list:
    print(line)

# 可选：保存到文件
with open("Aloe_vera_Expansion_Contraction.txt", "w") as f:
    for line in output_list:
        f.write(line + "\n")
