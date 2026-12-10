#BSUB -n 4
#BSUB -J hisat2
#BSUB -o %J.out
#BSUB -e %J.err
#BSUB -q normal_1day
#BSUB -M 80000

#2.映射到基因组
#超大基因组，for循环内存溢出，一个一个手动写
cd /data/gpfs03/ycui/wubin/Aloe/rnaseq_workflow
hisat2 -x /data/gpfs03/ycui/wubin/Aloe/aloe_genome/Aloegenome_index \
    -1 fastqc/clean_reads/Gel4_1.clean.fastq.gz \
    -2 fastqc/clean_reads/Gel4_2.clean.fastq.gz \
    -S hist2/alignment/Gel4.sam \
    --threads 4

cd /data/gpfs03/ycui/wubin/Aloe/rnaseq_workflow/hist2/alignment
samtools view -@ 4 -bS Gel4.sam | samtools sort -@ 4 -o Gel4.sam.sorted.bam
samtools index Gel4.sam.sorted.bam
rm Gel4.sam  # 可选，删除原始 SAM 文件以节省空间