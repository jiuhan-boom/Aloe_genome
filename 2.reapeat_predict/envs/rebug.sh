#conda install conda-forge::dos2unix -y
dos2unix Cymbidium.shortchr.fna.finder.combine.gff3
grep -v '^#' Cymbidium.shortchr.fna.finder.combine.gff3 | grep -v '^$' > Cymbidium_finder.gff3

dos2unix Cymbidium_ltrharvest.gff3
grep -v '^#' Cymbidium_ltrharvest.gff3 | grep -v '^$' > Cymbidium_ltrharvest_clean.gff3
sed 's/\t?\t/\t.\t/g' Cymbidium_ltrharvest_clean.gff3 > Cymbidium_ltrharvest_clean_rm.gff3

while read cm seq; do
  sed -i "s/^$seq/$cm/" Cymbidium_ltrharvest_clean_rm.gff3
done < seq_map.txt

awk '{print NF}' Cymbidium_finder.gff3 | sort -nu
awk 'NF != 9' Cymbidium_ltrharvest_clean_rm.gff3
head -n 20 Cymbidium_ltrharvest_clean.gff3 | cat -A
#debug结束，输入文件改为.OUT

gt ltrharvest -index genome.fa -minlenltr 100 -maxlenltr 7000 -mintsd 4 -maxtsd 6 -motif TGCA -motifmis 1 -similar 85 -vic 10 -seed 20 -seqids yes > genome.fa.harvest.scn
LTR_FINDER_parallel -seq genome.fa -threads 10 -harvest_out -size 1000000 -time 300
cat genome.fa.harvest.scn genome.fa.finder.combine.scn > genome.fa.rawLTR.scn