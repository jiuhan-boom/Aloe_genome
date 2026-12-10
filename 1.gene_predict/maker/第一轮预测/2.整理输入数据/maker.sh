#rnaseq输入需要为fa格式
#合并所有的rnaseq fa文件

# 将GTF转换为FASTA格式
cd /data/gpfs03/ycui/wubin/Aloe2/evolution/genome/genome/Hemerocallidaceae/Hemerocallis_citrina/rnaseq/star_aligned
genome_dir="/data/gpfs03/ycui/wubin/Aloe2/evolution/genome/genome/Hemerocallidaceae/Hemerocallis_citrina/Hemerocallis_citrina_simple.fna"

gffread merged_assembly.gff3 \
    -g $genome_dir \
    -w transcripts_assembly.fasta
