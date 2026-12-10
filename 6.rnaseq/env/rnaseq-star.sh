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
work_dir=/data/gpfs03/ycui/wubin/Aloe/rnaseq_workflow
reads_dir=$work_dir/fastqc/clean_reads
index_prefix=/data/gpfs03/ycui/wubin/Aloe/aloe_genome/Aloegenome_index
out_dir=$work_dir/hist2/alignment

# 遍历所有 _1.clean.fastq.gz 文件，线程4内存需要32g，注意线程不要太多
for r1 in "$reads_dir"/*_1.clean.fastq.gz
do
    base=$(basename "$r1" _1.clean.fastq.gz)
    r2="$reads_dir/${base}_2.clean.fastq.gz"
    
    echo "Aligning sample: $base"

    hisat2 -x "$index_prefix" \
        -1 "$r1" \
        -2 "$r2" \
        -S "$out_dir/${base}.sam" \
        --threads 4
done

#对所有.sam进行排序，生成.bam文件
cd "$out_dir"

for sam in *.sam
do
    base=${sam%.sam} #提取.sam前字段
    samtools view -@ 20 -bS "$sam" | samtools sort -@ 20 -o "${base}.sorted.bam"
    samtools index "${base}.sorted.bam"
    rm "$sam"  # 可选，删除原始 SAM 文件以节省空间
done

#超大基因组，for循环内存溢出，一个一个手动写
cd /data/gpfs03/ycui/wubin/Aloe/rnaseq_workflow
hisat2 -x /data/gpfs03/ycui/wubin/Aloe/aloe_genome/Aloegenome_index \
    -1 fastqc/clean_reads/Gel4_1.clean.fastq.gz \
    -2 fastqc/clean_reads/Gel4_2.clean.fastq.gz \
    -S /data/gpfs03/ycui/wubin/Aloe/rnaseq_workflow/hist2/alignment/Gel4.sam

cd /data/gpfs03/ycui/wubin/Aloe/rnaseq_workflow/hist2/alignment
samtools view -@ 10 -bS Gel4.sam | samtools sort -@ 10 -o Gel4.sam.sorted.bam
samtools index Gel4.sam.sorted.bam
rm Gel4.sam  # 可选，删除原始 SAM 文件以节省空间