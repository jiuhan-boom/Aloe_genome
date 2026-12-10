import pandas as pd

# 读取共线性基因对
pairs = pd.read_csv("gene_pairs.tsv", sep="\t", header=None, names=["GeneA", "GeneB"])

# 读取GFF提取的坐标
coords = pd.read_csv("gene_coords.tsv", sep="\t", header=None, names=["Gene", "Chr", "Start", "End"])

# 合并左基因
merged = pairs.merge(coords, left_on="GeneA", right_on="Gene", how="left")
merged = merged.rename(columns={"Chr": "ChrA", "Start": "StartA", "End": "EndA"})
merged = merged.drop(columns=["Gene"])

# 合并右基因
merged = merged.merge(coords, left_on="GeneB", right_on="Gene", how="left")
merged = merged.rename(columns={"Chr": "ChrB", "Start": "StartB", "End": "EndB"})
merged = merged.drop(columns=["Gene"])

# 输出
merged.to_csv("synteny_gene_pairs_with_coords.tsv", sep="\t", index=False)
