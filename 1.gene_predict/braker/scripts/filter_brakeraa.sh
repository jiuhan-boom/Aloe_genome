# 1. 基础过滤
mamba avtivate maketree
seqkit seq -m 100 braker.aa > braker_length.aa

# 2. 同源验证（最关键的一步）
#使用来自于覆盖所有绿色植物的Viridiplantae.fa
cd /data/gpfs03/ycui/wubin/Aloe2/evolution/genome/genome/Hemerocallidaceae/Hemerocallis_citrina/Viridiplantae_database

diamond makedb \
    --in /data/gpfs03/ycui/wubin/Aloe2/evolution/genome/genome/Hemerocallidaceae/Hemerocallis_citrina/protein_evidience/Viridiplantae.fa \
    --db orthodb_Viridiplantae_db

mamba activate protein_annotation
diamond \
    blastp \
    -d /data/gpfs03/ycui/wubin/Aloe2/evolution/genome/genome/Hemerocallidaceae/Hemerocallis_citrina/Viridiplantae_database/orthodb_Viridiplantae_db.dmnd \
    -q braker_length.aa \
    -o homology.tsv \
    -e 1e-5 \
    -k 1 \
    -p 20 \
    --more-sensitive \
    --outfmt 6 qseqid sseqid pident length mismatch gapopen qstart qend sstart send evalue bitscore qcovhsp

mamba activate maketree
#
awk '$11<=1e-10 && $13>=50 && $3>=40' homology.tsv | cut -f1 | sort -u > supported.list
seqtk subseq braker_length.aa supported.list > braker_homology.aa

# 3. 结构过滤
awk '$3=="CDS"' ../braker3.gtf | awk '{print $10}' | sed 's/"//g;s/;//g' | sort | uniq -c | awk '$1>=2 {print $2}' > multi_exon.list
seqtk subseq step2_homology.aa multi_exon.list > final_filtered.aa

# 4. 最终去冗余（可选）
cd-hit -i final_filtered.aa -o final_cdhit.aa -c 0.99 -n 5
