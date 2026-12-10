conda activate rnaseq

##1.过滤rnaseq数据
#看一下测序序列质量----------------
dir=/data/gpfs03/ycui/wubin/Aloe/rnaseq_workflow
cd $dir
#查看序列质量
fastqc $dir/rawdata/*.fq.gz \
    -o $dir/fastqc/fastqc_raw \
    -t 10
#-o指定输出文件夹
multiqc $dir/fastqc/fastqc_raw -o $dir/fastqc/raw_multiqc_report

#开始切割序列------------
dir=/data/gpfs03/ycui/wubin/Aloe/rnaseq_workflow
cd $dir

for sample in "$dir"/rawdata/*_1.fq.gz
do
    base=$(basename ${sample} _1.fq.gz)
    fastp \
        -i $dir/rawdata/${base}_1.fq.gz \
        -I $dir/rawdata/${base}_2.fq.gz \
        -o $dir/fastqc/clean_reads/${base}_1.clean.fastq.gz \
        -O $dir/fastqc/clean_reads/${base}_2.clean.fastq.gz \
        -j $dir/fastqc/clean_reads/${base}.json \
        -h $dir/fastqc/clean_reads/${base}.html \
        -w 10
done

#2.映射到基因组
# 设置变量
cd /data/gpfs03/ycui/wubin/Aloe/rnaseq_workflow/alignment

threads=8
genome_dir=/data/gpfs03/ycui/wubin/Aloe/index/Aloe_index/STAR
fq_dir=/data/gpfs03/ycui/wubin/Aloe/rnaseq_workflow/fastqc/clean_reads

for fq1 in $fq_dir/*_1.clean.fastq.gz; do
    fq2=${fq1/_1.clean.fastq.gz/_2.clean.fastq.gz}
    sample=$(basename $fq1 _1.clean.fastq.gz)

    STAR \
      --runThreadN $threads \
      --genomeDir $genome_dir \
      --readFilesIn $fq1 $fq2 \
      --readFilesCommand zcat \
      --runThreadN 8 \
      --outFileNamePrefix ${sample}. \
      --outSAMtype BAM SortedByCoordinate \
      --quantMode GeneCounts
done
