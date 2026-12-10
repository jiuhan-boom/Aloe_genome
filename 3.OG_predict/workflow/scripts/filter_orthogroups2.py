import pandas as pd

# 读取TSV文件
df = pd.read_csv('Orthogroups.GeneCount.tsv', sep='\t')

# 去掉 Orthogroup 和 Total 列
df_genes = df.drop(columns=['Orthogroup', 'Total'])

# 定义筛选函数
def is_lng(row, min_species=14, max_copy=3):
    present_species = (row > 0).sum()
    max_gene_count = row.max()
    return present_species >= min_species and max_gene_count <= max_copy

# 筛选符合LNG标准的行
filtered = df[df_genes.apply(is_lng, axis=1)]

# 输出结果
print(f"筛选到 {filtered.shape[0]} 个LNG候选基因")
filtered.to_csv('LNG_candidate_orthogroups.tsv', sep='\t', index=False)
