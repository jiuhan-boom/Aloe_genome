#BSUB -n 10
#BSUB -J rnaseq
#BSUB -o %J.out
#BSUB -e %J.err
#BSUB -q normal_1day
cd /data/gpfs03/ycui/wubin/Aloe/annotation_25.5.10/NR
diamond \
    blastp \
    -d /data/gpfs03/ycui/wubin/database/protein_annotation/NR/nr \
    -q /data/gpfs03/ycui/wubin/Aloe/annotation_25.5.10/rawdata/protein.fasta \
    -o /data/gpfs03/ycui/wubin/Aloe/annotation_25.5.10/NR/nr.out \
    -e 1e-5 \
    -k 1 \
    -p 20 \
    --outfmt 6 qseqid sseqid pident length mismatch gapopen qstart qend sstart send evalue bitscore stitle