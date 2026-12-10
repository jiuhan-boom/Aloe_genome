conda activate samtools
#准备 .blast 文件（基于蛋白序列）
cd /data/gpfs03/ycui/wubin/Aloe/circos/musanx
makeblastdb -in protein.fasta -dbtype prot -out Aloe_db

blastp -query protein.fasta -db Aloe_db \
       -evalue 1e-5 -outfmt 6 -num_threads 10 \
       -max_target_seqs 5 -out Aloe.blast

#准备 .gff 文件（MCScanX专用格式）
#    Chromosome    Start    End GeneID
awk '$3 == "gene" && $1 ~ /^Chr/ {
    split($9, a, /[;=]/)
    gene_id=""
    for (i=1; i<=length(a); i++) {
        if (a[i]=="ID") {
            gene_id = a[i+1]
            break
        }
    }
    if (gene_id != "") {
        # 不减1，保持1-based，顺序 Chr Gene Start End
        print $1 "\t" gene_id "\t" $4 "\t" $5
    }
}' protein_coding_gene.gff3 > mcscanx/Aloe.gff



MCScanX Aloe
MCScanX -s 3 -m 50 -e 1e-3 -a Aloe

#提取 Aloe.collinearity 中的共线性基因对
awk '
/^[[:space:]]*[0-9]+-[[:space:]]*[0-9]+:/ {
    # 去掉冒号前的内容
    sub(/^.*:\t*/, "")
    # 分隔剩下的内容，提取前两个字段（基因对）
    split($0, a, /[\t ]+/)
    if (length(a) >= 2) {
        print a[1] "\t" a[2]
    }
}' Aloe.collinearity > gene_pairs.tsv

#从 GFF3 提取 gene 位置信息为表格
cd /data/gpfs03/ycui/wubin/Aloe/circos
awk '$3 == "gene" && $1 ~ /^Chr/ {
    split($9, a, /[;=]/)
    for (i=1; i<=length(a); i++) {
        if (a[i] == "ID") {
            gene_id = a[i+1]
            print gene_id"\t"$1"\t"$4"\t"$5
        }
    }
}' protein_coding_gene.gff3 > mcscanx/gene_coords.tsv
