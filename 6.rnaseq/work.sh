#BSUB -n 16
#BSUB -J STAR
#BSUB -o %J.out
#BSUB -e %J.err
#BSUB -q normal_2week
#BSUB -R "rusage[mem=210000]"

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
      --outFileNamePrefix ${sample}. \
      --outSAMtype BAM SortedByCoordinate \
      --quantMode GeneCounts
done
