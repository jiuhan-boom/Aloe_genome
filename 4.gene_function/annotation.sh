conda activate protein_annotation

#建库一万年，比对两分钟
#cdna转化为蛋白序列

#1.NR库注释
diamond \
    blastp \
    -d /data/gpfs03/ycui/wubin/database/protein_annotation/NR/nr \
    -q /data/gpfs03/ycui/wubin/Aloe/annotation_25.5.10/rawdata/protein.fasta \
    -o /data/gpfs03/ycui/wubin/Aloe/annotation_25.5.10/NR/nr.out \
    -e 1e-5 \
    -k 1 \
    -p 20 \
    --outfmt 6 qseqid sseqid pident length mismatch gapopen qstart qend sstart send evalue bitscore stitle

#blastp指定方法
#-d nr指定nr库位置
#-q cdna.fasta.transdecoder.pep 指定比对蛋白文件
#-o nr.out 指定输出位置
#-e 1e-5 比对的 E-value（期望值）阈值
#-k 1 仅返回top1最佳比对结果
#-p 10: 指定了使用的线程数
#--outfmt 6指定输出格式tab,带上描述字段

#2.使用Swiss-Prot注释
diamond makedb \
    --in /data/gpfs03/ycui/wubin/database/protein_annotation/Swiss-Prot/uniprot_sprot.fasta \
    -d /data/gpfs03/ycui/wubin/database/protein_annotation/Swiss-Prot/fordiamond/swissprot_db
#创建diamond匹配的库
diamond \
    blastp \
    -d /data/gpfs03/ycui/wubin/database/protein_annotation/Swiss-Prot/fordiamond/swissprot_db \
    -q /data/gpfs03/ycui/wubin/Aloe/annotation_25.5.10/rawdata/protein.fasta \
    -o /data/gpfs03/ycui/wubin/Aloe/annotation_25.5.10/swissprot/swissprot.out \
    -e 1e-5 \
    -k 1 \
    -p 20 \
    --outfmt 6 qseqid sseqid pident length mismatch gapopen qstart qend sstart send evalue bitscore stitle

#3.Pfam注释
hmmscan \
    --cpu 20 \
    --domtblout pfam.domtblout \
    /data/gpfs03/ycui/wubin/database/protein_annotation/Pfam/Pfam-A.hmm \
    /data/gpfs03/ycui/wubin/Aloe/annotation_25.5.10/rawdata/protein.fasta

#--cpu 20使用20个线程
#--domtblout pfam.domtblout 指定输出格式结构
#Pfam-A.hmm 指定比对库文件位置
#cdna.fasta.transdecoder.pep输入蛋白文件
#pfam.log log记录位置

#4.eggNOG-mapper 统一注释
emapper.py  \
    -i /data/gpfs03/ycui/wubin/Aloe/annotation_25.5.10/rawdata/protein.fasta \
    -o eggnog_out \
    --itype proteins \
    --cpu 20 \
    --data_dir /data/gpfs03/ycui/wubin/database/protein_annotation/eggNOG \
    --output_dir /data/gpfs03/ycui/wubin/Aloe/annotation_25.5.10/eggnog
#-i 输入的蛋白质序列文件
#-o 输出文件的前缀
#--itype proteins 指定输入数据类型为 蛋白质
#--cpu 20 启用20个线程进行并行计算
#--data_dir 指定eggNOG数据库文件的位置
#--output_dir 指定输出结果保存的目录

#提取可能的PKS
grep -i "chalcone synthase" eggnog_out.emapper.annotations > CHS_candidates.tsv
grep -i "stilbene synthase" eggnog_out.emapper.annotations >> CHS_candidates.tsv
grep -i "type III polyketide synthase" eggnog_out.emapper.annotations >> CHS_candidates.tsv
grep "PF00195" eggnog_out.emapper.annotations >> CHS_candidates.tsv
