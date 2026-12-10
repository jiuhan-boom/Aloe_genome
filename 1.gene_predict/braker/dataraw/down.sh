cd /data/gpfs03/ycui/wubin/Aloe2/evolution/genome/genome/Hemerocallidaceae/Hemerocallis_citrina/rnaseq/rawdata

# 下载整个项目的数据包
esearch -db sra -query PRJNA1154842 | efetch -format runinfo > PRJNA1154842_runinfo.csv

tail -n +2 PRJNA1154842_runinfo.txt | cut -f2 | wget -c -i -

# 批量转换所有.lite.1文件为fastq
for file in *.lite.1; do
    # 获取基础文件名（去掉.lite.1后缀）
    base=$(basename "$file" .lite.1)
    echo "正在处理: $base"
    
    # 使用fasterq-dump转换
    fasterq-dump --split-files "$file" -O .
    
    echo "完成: $base"
done
