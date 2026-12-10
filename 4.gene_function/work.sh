#BSUB -n 10
#BSUB -J eggnog
#BSUB -o %J.out
#BSUB -e %J.err
#BSUB -q normal_1day
cd /data/gpfs03/ycui/wubin/Aloe/annotation_25.5.10/eggnog
emapper.py  \
    -i /data/gpfs03/ycui/wubin/Aloe/annotation_25.5.10/rawdata/protein.fasta \
    -o eggnog_out \
    --itype proteins \
    --cpu 20 \
    --data_dir /data/gpfs03/ycui/wubin/database/protein_annotation/eggNOG \
    --output_dir /data/gpfs03/ycui/wubin/Aloe/annotation_25.5.10/eggnog
