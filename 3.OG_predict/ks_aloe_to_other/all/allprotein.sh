sed 's/^>/>Agave|/' Agave_tequilana.faa > Agave_tequilana_id.faa
python keep_longest_isoform.py
sed 's/^>/>Agave|/' Allium_cepa.faa > Allium_cepa_id.faa
sed 's/^>/>Agave|/' Aloe.faa > Aloe_id.faa
sed 's/^>/>Agave|/' Apostasia_Shenzhenica.faa > Apostasia_Shenzhenica_id.faa
sed 's/^>/>Agave|/' Iris_pallida.faa > Iris_pallida_id.faa

# 合并所有蛋白质序列，加物种前缀
cat *.faa > all.faa

# 生成BLASTP数据库
makeblastdb -in all.faa -dbtype prot

mamba activate samtools
blastp -query all.faa \
       -db all.faa \
       -out all.blast \
       -max_hsps 1 \
       -max_target_seqs 10 \
       -evalue 1e-10 \
       -outfmt 6 \
       -num_threads 10
#合并所有gff序列
cd /data/gpfs03/ycui/wubin/Aloe/ks_aloe_to_other/protein/database/gff
cat *.gff > all.gff
#MCScanX
mamba activate samtools
cd /data/gpfs03/ycui/wubin/Aloe/ks_aloe_to_other/protein/database/MCScanX
MCScanX -s 3 -m 50 -e 1e-3 -a all
#保留不同物种的比对
python keep_different_species.py all.collinearity different_species.collinearity
python keep_special_3.py all.collinearity three_species.collinearity
python keep_aloe_multi_chr.py all.collinearity aloe_multi_chr.collinearity
