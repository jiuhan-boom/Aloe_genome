mamba activate braker3

fastq-dump ERR2040734.sralite.1 --split-files --gzip
fastq-dump SRR4684028.sralite.1 --split-files --gzip
fastq-dump SRR4684029.sralite.1 --split-files --gzip

####步骤 1: 基因组索引
# 创建索引（这会生成一系列 .ht2 文件）
mamba activate braker3
hisat2-build -p 20 Phormium_tenax.fna index/Phormium_tenax

#####步骤 2: 读段比对
# 合并所有R1端文件
cat *.1_1.fastq.gz > all_R1.fastq.gz
# 合并所有R2端文件
cat *.1_2.fastq.gz > all_R2.fastq.gz
#质控
fastp -i all_R1.fastq.gz -I all_R2.fastq.gz \
      -o all_R1.clean.fastq.gz -O all_R2.clean.fastq.gz \
      --html fastp_report.html --json fastp_report.json \
      -w 20 # 使用10个线程


# 然后比对合并后的文件
hisat2 -p 20 \
       -x /data/gpfs03/ycui/wubin/Aloe2/evolution/genome/genome/Hemerocallidaceae/Phormium_tenax/index/Phormium_tenax \
       -1 all_R1.fastq.gz -2 all_R2.fastq.gz \
       -S hisat/all_samples_merged.sam

#######步骤 3: SAM转BAM及排序
# 1. 将SAM转换为BAM格式
samtools view -@ 20 -bS all_samples_merged.sam > all_samples_merged.bam

# 2. 对BAM文件按基因组坐标进行排序
samtools sort -@ 20 -o all_samples_merged.sorted.bam all_samples_merged.bam

# 3. 为排序后的BAM文件建立索引（可选，但某些步骤需要，建议执行）
samtools index all_samples_merged.sorted.bam
