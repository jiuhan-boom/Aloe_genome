cd /data/gpfs03/ycui/wubin/Aloe2/evolution/genome/genome/Hemerocallidaceae/Hemerocallis_citrina
########第一步：长度过滤（效果最显著）
# 过滤掉长度小于100个氨基酸的序列，这可能会去掉大量碎片
seqkit seq -m 100 braker_rna/braker.aa > busco/braker.aa.len100.faa
# 检查过滤掉了多少
grep -c "^>" busco/braker.aa.len100.faa

#########第二步：完整性过滤（剔除伪基因）
# 使用AGAT剔除包含内部终止密码子的不完整基因
agat_sp_filter_incomplete_gene_coding_models.pl \
    --gff result2/braker.gff3 \
    --fasta Phormium_tenax.fna \
    -o braker.complete.gff
#从过滤后的GFF中提取完整的基因ID列表
grep -oP 'ID=[^;]+' braker.complete.gff | cut -d'=' -f2 | sort -u > complete_gene_ids.txt

###########第三步：使用seqkit从长度过滤后的蛋白文件中提取对应的序列
seqkit grep -f complete_gene_ids.txt braker.aa.len100.faa > braker.aa.len100.complete.faa

# 再次检查数量
grep -c "^>" braker.aa.len100.complete.faa

#########第三步：busco
busco -i braker.aa.filt2.faa -l eukaryota_odb10 -m prot -o busco_final -c 10
