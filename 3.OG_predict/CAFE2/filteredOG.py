import pandas as pd

# 输入输出文件
input_file = "Orthogroups.GeneCount.tsv"
output_file = "Orthogroups.GeneCount.filtered.cafe.tsv"

# 读取文件（\t 分隔）
df = pd.read_csv(input_file, sep="\t")

# 去掉 Desc 列（一般 CAFE 不需要）
df = df.drop(columns=["Desc"])

# 物种列（除了 FamilyID）
species_cols = [c for c in df.columns if c != "FamilyID"]

# 条件1: 所有物种拷贝数 <= 100
mask1 = (df[species_cols] <= 100).all(axis=1)

# 条件2: 零的数量 <= 一半物种数
num_species = len(species_cols)
mask2 = (df[species_cols].eq(0).sum(axis=1) <= num_species / 2)

# 同时满足两个条件
filtered_df = df[mask1 & mask2]

# 修改表头：CAFE 要求第一列是 desc
filtered_df = filtered_df.rename(columns={"FamilyID": "desc"})

# 保存为制表符分隔文件
filtered_df.to_csv(output_file, sep="\t", index=False)

print(f"原始家族数: {df.shape[0]}")
print(f"过滤后家族数: {filtered_df.shape[0]}")
print(f"已保存到 {output_file}")
