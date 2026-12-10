#BSUB -n 10
#BSUB -J swissprot
#BSUB -o %J.out
#BSUB -e %J.err
#BSUB -q normal_1day
cd /data/gpfs03/ycui/wubin/Aloe/annotation_25.5.10/swissprot
diamond \
    blastp \
    -d /data/gpfs03/ycui/wubin/database/protein_annotation/Swiss-Prot/fordiamond/swissprot_db \
    -q /data/gpfs03/ycui/wubin/Aloe/annotation_25.5.10/rawdata/protein.fasta \
    -o /data/gpfs03/ycui/wubin/Aloe/annotation_25.5.10/swissprot/swissprot.out \
    -e 1e-5 \
    -k 1 \
    -p 20 \
    --outfmt 6 qseqid sseqid pident length mismatch gapopen qstart qend sstart send evalue bitscore stitle