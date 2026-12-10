mamba activate braker3
##########第一步：数据质控与预处理
# 创建clean_data目录
mkdir -p clean_data
# 创建日志目录
mkdir -p fastp_logs
# 批量fastp处理
for r1_file in rawdata/*_1.fastq; do
    # 获取对应的R2文件名
    r2_file="${r1_file/_1.fastq/_2.fastq}"
    base=$(basename "$r1_file" _1.fastq)
    
    echo "正在处理: $base"
    
    # 检查R2文件是否存在
    if [ ! -f "$r2_file" ]; then
        echo "警告: 找不到对应的R2文件: $r2_file，跳过此样本"
        continue
    fi
    
    # 运行fastp
    fastp -i "$r1_file" -I "$r2_file" \
          -o "clean_data/${base}_1_clean.fastq.gz" \
          -O "clean_data/${base}_2_clean.fastq.gz" \
          -h "fastp_logs/${base}.html" \
          -j "fastp_logs/${base}.json" \
          -w 20
    
    echo "完成: $base"
    echo "------------------------"
done

##########第二步：将质控后的Reads比对到参考基因组
# 1. 首先需要为基因组建立索引（只需做一次）
STAR --runMode genomeGenerate \
     --genomeDir index \
     --genomeFastaFiles Hemerocallis_citrina.fna \
     --runThreadN 10

# 2. 进行比对
# 批量STAR比对

# 在Hemerocallis_citrina目录下执行

# 创建比对结果目录
mkdir -p star_aligned
mkdir -p star_logs

# 批量STAR比对 - BRAKER兼容版本
for r1_file in clean_data/*_1_clean.fastq.gz; do
    # 获取对应的R2文件名和样本名
    r2_file="${r1_file/_1_clean.fastq.gz/_2_clean.fastq.gz}"
    base=$(basename "$r1_file" _1_clean.fastq.gz)
    
    echo "正在比对: $base"
    
    # 创建样本特定的输出目录
    sample_dir="star_aligned/${base}"
    mkdir -p "$sample_dir"
    
    # 运行STAR - 添加BRAKER必需参数
    STAR --genomeDir index \
         --readFilesIn "$r1_file" "$r2_file" \
         --readFilesCommand zcat \
         --outFileNamePrefix "${sample_dir}/${base}_" \
         --outSAMtype BAM SortedByCoordinate \
         --outSAMstrandField intronMotif \
         --outFilterIntronMotifs RemoveNoncanonical \
         --runThreadN 48 \
         --twopassMode Basic \
         --outSAMattrRGline ID:${base} SM:${base} LB:lib1 PL:ILLUMINA \
         --outTmpDir "${sample_dir}/tmp" \
         --outStd Log \
         --limitBAMsortRAM 10000000000
    
    echo "完成: $base"
    echo "------------------------"
done

#第三步：组装转录本并生成基因模型
# 遍历所有文件夹并执行stringtie
for dir in SRR*.lite.1/; do
    [ -d "$dir" ] || continue
    sample=${dir%/}
    bam="${dir}${sample}_Aligned.sortedByCoord.out.bam"
    if [ -f "$bam" ]; then
        echo "Processing $sample"
        stringtie "$bam" -o "${dir}${sample}.gtf" -p 24
    else
        echo "BAM file not found for $sample"
    fi
done

# 如果你有多个样本，可以先为每个样本生成GTF，然后用StringTie的--merge模式合并成一个统一的转录本集合
# 1. 创建一个包含所有GTF文件路径的列表文件`gtf_list.txt`

# 生成gtf_list.txt文件
for dir in SRR305011*.lite.1; do
    if [ -d "$dir" ]; then
        echo "$dir/${dir}.gtf" >> gtf_list.txt
    fi
done

# 2. 合并
for dir in SRR305011*.lite.1; do
    if [ -d "$dir" ]; then
        gtf_file="${dir}.gtf"
        if [ -f "$dir/$gtf_file" ]; then
            echo "$dir/$gtf_file" >> gtf_list.txt
            echo "找到文件: $dir/$gtf_file"
        else
            echo "警告: 文件不存在 $dir/$gtf_file"
        fi
    fi
done

# 检查是否找到了文件
if [ -s gtf_list.txt ]; then
    echo "找到以下GTF文件:"
    cat gtf_list.txt
    echo ""
    
    # 合并GTF文件
    echo "开始合并GTF文件..."
    stringtie --merge \
              -o merged_assembly.gtf \
              gtf_list.txt
    
    if [ $? -eq 0 ]; then
        echo "合并完成！输出文件: merged_assembly.gtf"
    else
        echo "合并失败！"
    fi
else
    echo "错误: 没有找到任何GTF文件"
fi

#gtf转gff3
gffread merged_assembly.gtf -T -o merged_assembly.gff3

#第四步：整合证据，生成高置信度基因集（最关键的一步）
#简化基因组染色体名称，避免报错
sed 's/ .*//g' Hemerocallis_citrina.fna > Hemerocallis_citrina_simple.fna

# 生成BAM文件列表
cd /data/gpfs03/ycui/wubin/Aloe2/evolution/genome/genome/Hemerocallidaceae/Hemerocallis_citrina

BAM_FILES=$(find rnaseq/star_aligned -name "SRR305011*_Aligned.sortedByCoord.out.bam" | tr '\n' ',' | sed 's/,$//')
prot_dir="protein_evidience/prothint.gff"

# 检查生成的列表
echo $BAM_FILES

# 运行BRaker
braker.pl --genome=Hemerocallis_citrina_simple.fna \
          --bam=$BAM_FILES \
          --prot_seq=$prot_dir \
          --species=hemerocallis_citrina \
          --threads=20 \
          --workingdir=braker\
          --softmasking
#使用蛋白和rnaseq数据

braker.pl --genome=Hemerocallis_citrina_simple.fna \
          --bam=$BAM_FILES \
          --hints=$prot_dir \
          --species=hemerocallis_citrina_rna_protein \
          --threads=24 \
          --workingdir=braker_rna_protein \
          --softmasking

########EVM整合
###第一步：准备证据文件
/path/to/EVidenceModeler/EvmUtils/misc/stringtie_GTF_to_EVM_GFF3.pl stringtie_merged.gtf > transcript_evidence.gff3
#（统一source，推荐）：使用脚本修改GFF3的第二列，使其更明确
awk -F'\t' -v OFS='\t' '{if ($3 ~ /gene|mRNA|exon|CDS/) $2="braker"}1' braker.gff3 > braker_evidence.gff3
#合并证据
cat transcript_evidence.gff3 braker_evidence.gff3 > all_evidence.gff3

#第二步：创建权重文件 (weights.txt)
ABINITIO_PREDICTION   braker       5
TRANSCRIPT    transcript_evidence   4

#第三步：运行EVM
#分区：
EVM_DIR=/path/to/EVidenceModeler
$EVM_DIR/EvmUtils/partition_EVM_inputs.pl \
    --genome genome.fa \
    --gene_predictions all_evidence.gff3 \
    --segmentSize 1000000 --overlapSize 200000 --partition_listing partitions_list.out

#编写并执行命令：
$EVM_DIR/EvmUtils/write_EVM_commands.pl \
    --genome genome.fa --weights weights.txt \
    --gene_predictions all_evidence.gff3 \
    --output_file_name evm.out --partitions partitions_list.out > commands.list
parallel -j 10 < commands.list
#合并结果：
$EVM_DIR/EvmUtils/recombine_EVM_partitions.pl --partitions partitions_list.out --output_file_name evm.out
$EVM_DIR/EvmUtils/convert_EVM_outputs_to_GFF3.pl --partitions partitions_list.out --output evm.out --genome genome.fa
