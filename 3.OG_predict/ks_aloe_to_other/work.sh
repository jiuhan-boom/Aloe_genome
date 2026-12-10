#BSUB -n 8
#BSUB -J Agave_tequilana
#BSUB -o %J.out
#BSUB -e %J.err
#BSUB -q normal_1day_new

#1.运行 BLASTP（自比对）
cd /data/gpfs03/ycui/wubin/Aloe/ks_aloe_to_other

#blastp自比对
input="Aloe"
database="Agave_tequilana" #need to change

dir_protein="/data/gpfs03/ycui/wubin/Aloe/ks/protein"
dir_database="/data/gpfs03/ycui/wubin/Aloe/ks/protein/blast"
blastp \
  -query $dir_protein/${input}.faa \
  -db $dir_database/${database}_db \
  -out ${database}.blast \
  -evalue 1e-10 \
  -outfmt 6 \
  -max_target_seqs 5 \
  -max_hsps 5 \
  -num_threads 8

sort -k1,1 -k2,2 -k11,11g ${database}.blast > ${database}.sorted.blast
