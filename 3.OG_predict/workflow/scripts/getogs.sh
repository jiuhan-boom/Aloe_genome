# 定义路径
OG_LIST="LNG.txt"
OG_DIR="/data/gpfs03/ycui/wubin/Aloe/evolution2/protein_input/prefixed/OrthoFinder/Results_Aug01/Orthogroup_Sequences"
OUTPUT_DIR="Filtered_OG_FASTA"

# 创建输出文件夹
cd /data/gpfs03/ycui/wubin/Aloe/evolution2/iqtree
mkdir -p $OUTPUT_DIR

# 循环读取 OG 名字并复制对应 .fa 文件
while read og; do
    src="${OG_DIR}/${og}.fa"
    if [ -f "$src" ]; then
        cp "$src" "$OUTPUT_DIR/"
    else
        echo "❗ 找不到文件: $src"
    fi
done < "$OG_LIST"

echo "✅ 共完成复制，结果保存在 $OUTPUT_DIR/"

#去除表头
for file in $OUTPUT_DIR/*.fa; do
    sed -i 's/|.*//' "$file"
done
#去除所有序列的终止密码子
find $OUTPUT_DIR -type f -name "*.fa*" -exec sed -i 's/\*//g' {} +
