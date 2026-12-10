#BSUB -n 10
#BSUB -J PFAM
#BSUB -o %J.out
#BSUB -e %J.err
#BSUB -q normal_1day
cd /data/gpfs03/ycui/wubin/Aloe/annotation_25.5.10/PFAM
hmmscan \
    --cpu 20 \
    --domtblout pfam.domtblout \
    /data/gpfs03/ycui/wubin/database/protein_annotation/Pfam/Pfam-A.hmm \
    /data/gpfs03/ycui/wubin/Aloe/annotation_25.5.10/rawdata/protein.fasta
