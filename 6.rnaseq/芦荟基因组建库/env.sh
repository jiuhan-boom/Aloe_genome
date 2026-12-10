cd data/gpfs03/ycui/wubin/Aloe/aloe_genome
conda activate rnaseq

#conda安装gffread
conda install -c bioconda gffread
#gff3格式转gtf，有些建库需要gtf
gffread protein_coding_gene.gff3 -T -o protein_coding_gene.gtf
#star构建基因组
mkdir star_index -y
STAR --runThreadN 24 \
     --runMode genomeGenerate \
     --genomeDir /data/gpfs03/ycui/wubin/Aloe/aloe_genome/star_index \
     --genomeFastaFiles /data/gpfs03/ycui/wubin/Aloe/aloe_genome/Chr.fasta \
     --sjdbGTFfile /data/gpfs03/ycui/wubin/Aloe/aloe_genome/protein_coding_gene.gff3 \
     --limitGenomeGenerateRAM 120000000000
# 设置多线程,内存不足

#改用hist2建立索引
hisat2-build \
    --threads 16\
    Chr.fasta \
    Aloegenome_index

#STAR建立索引---------------------------------

#抽查.FA原始文件
samtools view m84104_240606_154256_s2.hifi_reads.bc2091.bam | head -1000 | awk '{ print length($10) }' | sort | uniq -c
zcat Gel4_1.fq.gz | awk 'NR%4==2 {print length($0)}' | sort | uniq -c #150bp的短读长

cd /data/gpfs03/ycui/wubin/Aloe/index/STAR
# 资源配置
THREADS=16
GENOME_FA="/data/gpfs03/ycui/wubin/Aloe/aloe_genome/Chr.fasta"           # 替换为你的 .fa 文件路径
ANNOTATION_GTF="/data/gpfs03/ycui/wubin/Aloe/aloe_genome/protein_coding_gene.gtf" # 替换为你的 GTF 路径
GENOME_DIR="/data/gpfs03/ycui/wubin/Aloe/index/STAR"         # 输出索引目录
SJDB_OVERHANG=149                # 适配 read 长度（一般为 read length -1）

# 构建索引
STAR \
  --runThreadN $THREADS \
  --runMode genomeGenerate \
  --genomeDir $GENOME_DIR \
  --genomeFastaFiles $GENOME_FA \
  --sjdbGTFfile $ANNOTATION_GTF \
  --sjdbOverhang $SJDB_OVERHANG \
  --limitGenomeGenerateRAM 200000000000

