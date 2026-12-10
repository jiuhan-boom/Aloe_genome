mamba activate samtools

#1.运行 BLASTP（自比对）
cd /data/gpfs03/ycui/wubin/Aloe/ks/protein
#run run_blast_array.sh
mkdir -p blast

faa="Aloe.faa"
prefix="${faa%.faa}"

# 建库
makeblastdb -in "$faa" -dbtype prot -out "blast/${prefix}_db"

# 运行 blastp
blastp -query "$faa" \
       -db "blast/${prefix}_db" \
       -out "blast/${prefix}.blast" \
       -evalue 1e-10 \
       -outfmt 6 \
       -num_threads 8

# 排序结果
sort -k1,1 -k2,2 -k11,11g "${prefix}.blast" > "blast/${prefix}.sorted.blast"
python gff_to_bed.py Aloe.gff Aloe.bed


#准备简化gff文件
awk -F'\t' '$3 == "CDS" {
    match($9, /ID=cds-([^;]+)/, a);
    match($9, /mrna\.([A-Za-z0-9_.-]+)/, b);
    if (a[1] != "" && b[1] != "") {
        print a[1] "\t" b[1]
    }
}' Apostasia_Shenzhenica.gff | sort -u > Apostasia_Shenzhenica_cds_mrna.tsv

awk -F'\t' '$3 == "CDS" {
    match($9, /ID=cds-([^;]+)/, a);
    match($9, /mrna\.([A-Za-z0-9_.-]+)/, b);
    if (a[1] != "" && b[1] != "") {
        print a[1] "\t" b[1]
    }
}' Iris_pallida.gff | sort -u > Iris_pallida_cds_mrna.tsv

awk -F'\t' '$3 == "CDS" {
    match($9, /ID=cds-([^;]+)/, a);
    match($9, /gene=([^;]+)/, b);
    if (a[1] != "" && b[1] != "") {
        print a[1] "\t" b[1]
    }
}' Musa_acuminata.gff | sort -u > Musa_acuminata_cds_mrna.tsv

#
cd /data/gpfs03/ycui/wubin/Aloe/ks/GFF/rawdata
python gff_to_bed.py Aloe.gff xyz.bed
python gff_to_bed.py Agave_tequilana.gff Agave_tequilana.bed
python gff_to_bed.py Apostasia_Shenzhenica.gff Apostasia_Shenzhenica.bed
python gff_to_bed.py Iris_pallida.gff Iris_pallida.bed
python gff_to_bed.py Musa_acuminata.gff Musa_acuminata.bed
python gff_to_bed.py Allium_cepa.gff Allium_cepa.bed

#gff文件
cd /data/gpfs03/ycui/wubin/Aloe/ks/other
awk 'BEGIN{FS=OFS="\t"} FNR==NR {map[$2]=$1; next} {if ($4 in map) $4=map[$4]; print}' \
    Apostasia_Shenzhenica_cds_mrna.tsv Apostasia_Shenzhenica.bed > Apostasia_Shenzhenica_updated.bed

awk 'BEGIN{FS=OFS="\t"} FNR==NR {map[$2]=$1; next} {if ($4 in map) $4=map[$4]; print}' \
    Iris_pallida_cds_mrna.tsv Iris_pallida.bed > Iris_pallida_updated.bed

awk 'BEGIN{FS=OFS="\t"} FNR==NR {map[$2]=$1; next} {if ($4 in map) $4=map[$4]; print}' \
    Musa_acuminata_cds_mrna.tsv Musa_acuminata.bed > Musa_acuminata_updated.bed

#MCScanX
mamba activate samtools
MCScanX -s 3 -m 50 -e 1e-3 -a Allium_cepa

#cds文件
#mamba install bioconda::gffread -y
gffread Agave_tequilana.gff3 -g Agave_tequilana.fa -x Agave_tequilana_cds.fa
gffread Allium_cepa.gff3 -g Allium_cepa.fasta -x Allium_cepa_cds.fa
gffread Apostasia_Shenzhenica.gff -g Apostasia_Shenzhenica.fna -x Apostasia_Shenzhenica_cds.fa
gffread Iris_pallida.gff -g Iris_pallida.fna -x Iris_pallida_cds.fa
gffread Musa_acuminata.gff -g Musa_acuminata.fna -x Musa_acuminata_cds.fa

#
awk '/^>/ {keep=($0 ~ /\.1$/)} keep' Agave_tequilana_cds.fa > Agave_tequilana_longestcds.fa
sed 's/\.1$//' Agave_tequilana_longestcds.fa > Agave_tequilana_cds.fa

awk 'BEGIN{FS=OFS="\t"} NR==FNR{map[$2]=$1; next} /^>/ {
    id=substr($0,2);
    if(id in map) print ">"map[id];
    else print $0;
    next
} 1' Iris_pallida_cds_mrna.tsv Iris_pallida_cds.fa > Iris_pallida_cdsid.fa

awk -F'\t' '$3=="CDS" {
    match($9, /Parent=rna-([^;]+)/, a);
    match($9, /protein_id=([^;]+)/, b);
    if (a[1] != "" && b[1] != "")
        print b[1] "\t" a[1];
}' Musa_acuminata.gff | sort -u > Musa_acuminata_rna_protein.tsv

awk 'BEGIN{FS=OFS="\t"} NR==FNR{map[$2]=$1; next} /^>/ {
    id=substr($0,2);
    if(id in map) print ">"map[id];
    else print $0;
    next
} 1' Musa_acuminata_rna_protein.tsv Musa_acuminata_cds.fa > Musa_acuminata_cdsid.fa
awk '/^>/ {keep=($0 ~ /\.1$/)} keep' Musa_acuminata_cdsid.fa > Musa_acuminata_cdsid_longestcds.fa
#
cd /data/gpfs03/ycui/wubin/Aloe/ks/other
awk '!/^[ 0-9]/ || ($3 ~ /\.1$/ && $4 ~ /\.1$/)' Musa_acuminata.collinearity > Musa_acuminata_filtered.collinearity
#计算ks
perl add_ka_and_ks_to_collinearity.pl \
       -i Iris_pallida.collinearity \
       -d Iris_pallida_cds.fa -o Iris_pallida.ks
#getks
python filter_andget_ks.py 