# 从transcript行提取transcript_id，然后推断gene_id
echo "Extracting gene IDs from transcript entries:"
grep -w "transcript" braker.gtf | awk '$6 >= 1' | awk '{print $NF}' | sed 's/\.[^.]*$//' | sort | uniq > keep_genes.txt

# 统计基因数量
GENE_COUNT=$(wc -l < keep_genes.txt)
echo "Found $GENE_COUNT unique genes"

# 如果需要创建过滤后的完整GTF文件
{
    for gene in $(cat keep_genes.txt); do
        grep "^${gene}\." braker.gtf 2>/dev/null || grep "gene_id \"$gene\"" braker.gtf 2>/dev/null
    done
} > filtered_braker.gtf

##提取cds

gffread filtered_braker.gtf \
    -g /data/gpfs03/ycui/wubin/Aloe2/evolution/genome/genome/Hemerocallidaceae/Hemerocallis_citrina/Hemerocallis_citrina_simple.fna \
    -x cds.fasta

gffread filtered_braker.gtf \
    -g /data/gpfs03/ycui/wubin/Aloe2/evolution/genome/genome/Hemerocallidaceae/Hemerocallis_citrina/Hemerocallis_citrina_simple.fna \
    -y protein.fasta

## 下载单子叶植物数据库
busco --list-datasets
#首选: liliopsida_odb12 （单子叶植物特异性数据库）
#备选: viridiplantae_odb12 （绿色植物）
#通用: embryophyta_odb12 （陆地植物）

# 使用单子叶植物数据库（推荐）
busco -i filter_brakeraa/braker_homology.aa -o filter_brakeraa/10W -m prot -l liliopsida_odb12 --cpu 20

# 或者使用种子植物数据库作为备选
busco -i protein.fasta -o busco_spermatophyta -m prot -l spermatophyta_odb10 --cpu 8
