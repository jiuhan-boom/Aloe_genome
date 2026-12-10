# 切换到存放蛋白质序列的目录
cd /data/gpfs03/ycui/wubin/Aloe/evolution2/protein_input/Allium_cepa
gffread Allium_cepa.gff3 -g Allium_cepa.fasta -y Allium_cepa.fa
#改变尾缀
for f in *.fa *.pep; do
  [ -e "$f" ] || continue  # 跳过不存在的扩展名
  mv "$f" "${f%.*}.faa"
done

# 给每个 .faa 文件的序列加上物种名前缀
mkdir -p prefixed
for file in *.faa; do
    species=$(basename "$file" .faa)
    echo "Processing $species..."

    awk -v prefix="$species" '
    /^>/ { sub(/^>/, ">"prefix"|"); print; next }
    { print }
    ' "$file" > "prefixed/$file"
done