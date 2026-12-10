mamba activate circos_env

#1.运行 BLASTP（自比对）
cd /data/gpfs03/ycui/wubin/Aloe/ks_aloe_to_other

#blastp自比对
input="Aloe"
database="Apostasia_Shenzhenica" #need to change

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

#准备简化gff文件
#<gene_id>    <chromosome_id>    <start_position>    <end_position>
cat Aloe.gff Agave_tequilana.gff > Agave_tequilana_combined.gff
cat Aloe.gff Allium_cepa.gff > Allium_cepa_combined.gff
cat Aloe.gff Apostasia_Shenzhenica.gff > Apostasia_Shenzhenica_combined.gff
cat Aloe.gff Iris_pallida.gff > Iris_pallida_combined.gff

cd /data/gpfs03/ycui/wubin/Aloe/ks_aloe_to_other/gff
awk -F'\t' -v OFS='\t' '{ $2="Agave_"$2; print }' Agave_tequilana.gff > Agave_tequilana.prefix.gff
awk -F'\t' -v OFS='\t' '{ $2="Aloe_"$2; print }' Aloe.gff > Aloe.prefix.gff
cat Agave_tequilana.prefix.gff Aloe.prefix.gff > Agave_tequilana_combined.gff

awk -F'\t' -v OFS='\t' '{ $2="Allium_"$2; print }' Allium_cepa.gff > Allium_cepa.prefix.gff
cat Allium_cepa.prefix.gff Aloe.prefix.gff > Allium_cepa_combined.gff

awk -F'\t' -v OFS='\t' '{ $2="Apostasia_"$2; print }' Apostasia_Shenzhenica.gff > Apostasia_Shenzhenica.prefix.gff
cat Apostasia_Shenzhenica.prefix.gff Aloe.prefix.gff > Apostasia_Shenzhenica_combined.gff

awk -F'\t' -v OFS='\t' '{ $2="Iris_"$2; print }' Iris_pallida.gff > Iris_pallida.prefix.gff
cat Iris_pallida.prefix.gff Aloe.prefix.gff > Iris_pallida_combined.gff

awk -F'\t' -v OFS='\t' '{ $1 = "Aloe_" $1; $2 = "Agave_" $2; print }' Agave_tequilana.blast > Agave_tequilana_combined.blast
awk -F'\t' -v OFS='\t' '{ $1 = "Aloe_" $1; $2 = "Allium_" $2; print }' Allium_cepa.blast > Allium_cepa_combined.blast
awk -F'\t' -v OFS='\t' '{ $1 = "Aloe_" $1; $2 = "Apostasia_" $2; print }' Apostasia_Shenzhenica.blast > Apostasia_Shenzhenica_combined.blast
awk -F'\t' -v OFS='\t' '{ $1 = "Aloe_" $1; $2 = "Iris_" $2; print }' Iris_pallida.blast > Iris_pallida_combined.blast

#2.运行MCScanX
mamba activate samtools
MCScanX -s 3 -m 50 -e 1e-3 -a Agave_tequilana_combined
MCScanX -s 3 -m 50 -e 1e-3 -a Allium_cepa_combined
MCScanX -s 3 -m 50 -e 1e-3 -a Apostasia_Shenzhenica_combined
MCScanX -s 3 -m 50 -e 1e-3 -a Iris_pallida_combined
#.blast .gff文件需要相同名字

#注意所有文件需要是同一个geneID命名，特别注意CDS文件内的.1 .2
#add_ka_and_ks_to_collinearity.pl在MCScanX github

perl add_ka_and_ks_to_collinearity.pl \
       -i Aloe.collinearity \
       -d CDS/Aloe.cds.filtered.fa -o Aloe.ks

#过滤并提取 Ks
python filter_andget_ks.py