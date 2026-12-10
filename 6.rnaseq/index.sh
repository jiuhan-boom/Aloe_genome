conda activate rnaseq
agat_convert_sp_gff2gtf.pl --gff protein_coding_gene.gff3 -o protein_coding_gene.gtf

cd /data/gpfs03/ycui/wubin/Aloe/index/Aloe_index/STAR
# 资源配置
THREADS=16
GENOME_FA="/data/gpfs03/ycui/wubin/Aloe/index/Aloe_index/Chr.fasta"           # 替换为你的 .fa 文件路径
ANNOTATION_GTF="/data/gpfs03/ycui/wubin/Aloe/index/Aloe_index/protein_coding_gene.gtf" # 替换为你的 GTF 路径
GENOME_DIR="/data/gpfs03/ycui/wubin/Aloe/index/Aloe_index/STAR"         # 输出索引目录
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