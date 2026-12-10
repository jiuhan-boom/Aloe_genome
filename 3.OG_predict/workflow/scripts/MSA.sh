#多序列比对（推荐用 MAFFT）
cd /data/gpfs03/ycui/wubin/Aloe/evolution2/iqtree 
input_dir="Filtered_OG_SingleCopy"
output_dir="MSA"
mkdir -p "$output_dir"

for fa in "$input_dir"/*.fa; do
    base=$(basename "$fa" .fa)
    mafft --auto "$fa" > "$output_dir/${base}.aln"
    trimal -in "$output_dir/${base}.aln" -out "$output_dir/${base}.trimmed" -automated1
    
done

#统计比对序列长度
python count_all_seq_lengths.py

#提取比对序列大于150AA文件
mkdir -p MSA_filtered
python MSA_filtered.py