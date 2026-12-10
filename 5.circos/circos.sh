conda activate samtools
#获取染色体长度和ID
cd /data/gpfs03/ycui/wubin/Aloe/circos
samtools faidx /data/gpfs03/ycui/wubin/Aloe/PlantiSMASH_25.7.13/rawdata/Chr.fasta
cut -f1,2 Chr.fasta.fai | awk '{print $1"\t0\t"$2}' > chr_length_for_circlize.txt

#获取基因密度图1000kb窗口
#输入文件gff3和fai
#1.准备基因注释为 BED 格式
awk '$3 == "gene" {print $1"\t"$4-1"\t"$5}' protein_coding_gene.gff3 > aloe.bed
#2.生成固定滑窗（如 200kb）
bedtools makewindows -g Chr.fasta.fai -w 1000000 > windows.bed
#3.统计每个滑窗中重叠的基因数量
bedtools intersect -a windows.bed -b aloe.bed -c > gene_density.bed
# 给文件加列名（表头），输出到新文件
awk 'BEGIN{print "chr\tstart\tend\tdensity"} {print $0}' gene_density.bed > gene_density_header.bed

#转座子基因密度1000kb
#提取【真正转座子（TEs）**】**条目作为转座子密度
grep -E 'LTR/|LINE/|SINE/|DNA/|RC/' Repeat.gff3 | awk '{print $1"\t"($4-1)"\t"$5}' > TE.bed
bedtools coverage -a windows.bed -b TE.bed > TE_density_fraction.bed
awk '{print $1"\t"$2"\t"$3"\t"$7}' TE_density_fraction.bed > TE_density_final.bed
awk 'BEGIN{print "chr\tstart\tend\tdensity"} {print $0}' TE_density_final.bed > TE_density_final_header.bed

#repeat密度1000kb
# 1. 提取所有重复序列为 BED 文件（不管类型）
awk '{print $1"\t"($4-1)"\t"$5}' Repeat.gff3 > repeat_all.bed
# 3. 计算覆盖比例（重复序列密度）
bedtools coverage -a windows.bed -b repeat_all.bed > repeat_density_raw.bed
# 4. 提取密度信息（列7为覆盖比例）
awk '{print $1"\t"$2"\t"$3"\t"$7}' repeat_density_raw.bed > repeat_density.bed
# 5. 添加表头（列名）
awk 'BEGIN{print "chr\tstart\tend\tdensity"} {print $0}' repeat_density.bed > repeat_density_with_header.bed

#计算GC含量值
python gc_calculate.py
#整理格式
awk -v w=1000000 '{
    gc_count = $4 * w;
    print $1"\t"$2"\t"$3"\t"int(gc_count)"\t"w"\t"w"\t"$4
}' gc_content.bed > gc_circlize_input.txt
