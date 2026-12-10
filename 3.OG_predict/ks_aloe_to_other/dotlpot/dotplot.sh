
awk 'BEGIN{OFS="\t"}{print $1,$2,int($3/1000),int($4/1000)}' Agave_tequilana_combined.gff > Agave_tequilana_combined.kb.gff
# 普通 GFF
awk '!/^#/ {print $1}' Agave_tequilana_combined.kb.gff | sort -u

awk 'BEGIN{OFS="\t"}{print $1,$2,int($3/1000),int($4/1000)}' Allium_cepa_combined.gff > Allium_cepa_combined.kb.gff
awk '!/^#/ {print $1}' Allium_cepa_combined.kb.gff | sort -u
java -Djava.awt.headless=true dot_plotter \
    -g Allium_cepa_combined.kb.gff -s Allium_cepa_combined.collinearity -c Allium_cepa_combined.ctl -o Allium_cepa.png

awk 'BEGIN{OFS="\t"}{print $1,$2,int($3/1000),int($4/1000)}' Apostasia_Shenzhenica_combined.gff > Apostasia_Shenzhenica_combined.kb.gff
awk '!/^#/ {print $1}' Apostasia_Shenzhenica_combined.kb.gff | sort -u
java -Djava.awt.headless=true dot_plotter \
    -g Allium_cepa_combined.kb.gff -s Allium_cepa_combined.collinearity -c Allium_cepa_combined.ctl -o Allium_cepa.png

awk 'BEGIN{OFS="\t"}{print $1,$2,int($3/1000),int($4/1000)}' Iris_pallida_combined.gff > Iris_pallida_combined.kb.gff
awk '{count[$1]++} END {for (chr in count) print chr, count[chr]}' Iris_pallida.gff | sort -k2,2nr >count.txt 

java -Djava.awt.headless=true dot_plotter \
    -g Allium_cepa_combined.kb.gff -s Allium_cepa_combined.collinearity -c Allium_cepa_combined.ctl -o Allium_cepa.png


awk 'BEGIN{OFS="\t"}{print $1,$2,int($3/1000),int($4/1000)}' all.gff > all.kb.gff
java -Djava.awt.headless=true dot_plotter \
    -g all.kb.gff -s all.collinearity -c Aloe_Iris.ctl -o Aloe_Iris.png

awk '$0 !~ /^#/ {count[$1]++} END{for (chr in count) print chr, count[chr]}' Apostasia_Shenzhenica.prefix.gff | sort > Apostasia_Shenzhenica.prefix.txt
awk '$0 !~ /^#/ {count[$1]++} END{for (chr in count) print chr, count[chr]}' Iris_pallida.prefix.gff | sort > Iris_pallida.prefix.txt
