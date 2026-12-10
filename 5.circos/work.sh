#BSUB -n 10
#BSUB -J blastp
#BSUB -o %J.out
#BSUB -e %J.err
#BSUB -q normal
cd /data/gpfs03/ycui/wubin/Aloe/circos/musanx
blastp -query protein.fasta -db Aloe_db \
       -evalue 1e-5 -outfmt 6 -num_threads 10 \
       -max_target_seqs 5 -out Aloe2.blast