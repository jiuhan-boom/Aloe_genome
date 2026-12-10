# 检查基因组FASTA的序列名
grep ">" Phormium_tenax.fna | head -10

# 检查BAM文件的序列名
samtools view -H rnaseq/hisat/all_samples_merged.sorted.bam | grep "@SQ" | head -10
# 创建简化头部的基因组文件
cat Phormium_tenax.fna | sed 's/ .*//' > Phormium_tenax_simple.fna

# 验证修改
grep ">" Phormium_tenax_simple.fna | head -5
# 应该输出：>JBPRKL010000001.1 等，没有描述信息
