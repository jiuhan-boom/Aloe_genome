#mamba install bioconda::cafe -y
cd /data/gpfs03/ycui/wubin/Aloe/evolution2/protein_input/prefixed/OrthoFinder/Results_Aug01/Orthogroups

cafe5 \
  -i Orthogroups.GeneCount.filtered.cafe.tsv \
  -t CAFE.nwk \
  -c 1 \
  -k 1 \
  -o result/k1p \
  -I 100 \
  -p20