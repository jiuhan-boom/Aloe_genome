#0.建立索引-----------
cd /data/gpfs03/ycui/wubin/Cymbidium/0.rawdata
#抽提序列名称
grep "^>" GCA_021442155.1_ASM2144215v1_genomic.fna | sed 's/>//' > all_seq_ids.txt
#根据染色体ID抽提序列
seqkit grep -f chr_id.txt -n GCA_021442155.1_ASM2144215v1_genomic.fna > Cymbidium.chr.fna
#sed命令快速截断序列头（只保留第一个空格前的内容）
sed '/^>/ s/ .*$//' Cymbidium.chr.fna > Cymbidium.shortchr.fna

##1.TRF repeat_predict串联重复序列预测（TRF）--------------
#mkdir -p results/trf
cd /data/gpfs03/ycui/wubin/Cymbidium/repeat_predict/trf
trf /data/gpfs03/ycui/wubin/Cymbidium/0.rawdata/Cymbidium.shortchr.fna \
    2 7 7 80 10 50 500 -h
#2：匹配时的分数
#7：不匹配的惩罚分数
#7：插入/缺失的惩罚分数
#80：匹配的最小阈值（最小得分百分比）
#10：最小重复单位长度
#50：最大重复单位长度
#500：最大间隔长度（即考虑范围）
#-d：生成 .dat 文件（详细输出格式）

##2.misa微卫星序列预测（MISA）
cd /data/gpfs03/ycui/wubin/Cymbidium/repeat_predict/misa
perl /data/gpfs03/ycui/wubin/database/misa/misa.pl \
    /data/gpfs03/ycui/wubin/Cymbidium/0.rawdata/Cymbidium.shortchr.fna \
    > misa.log 2>&1
#输出结果为genome.fasta.misa，或者gff
cat *.gff > merged_misa.gff
#合并所有gff

##3.LTR 元件鉴定（LTR_retriever）-----------
#3.1运行 LTR_finder------------
cd /data/gpfs03/ycui/wubin/Cymbidium/repeat_predict/LTR/LTR_finder
LTR_FINDER_parallel \
  -seq /data/gpfs03/ycui/wubin/Cymbidium/0.rawdata/Cymbidium.shortchr.fna \
  -threads 8 \
  -size 1000000 \
  -harvest_out \
  -repeat_masked 0

#3.2运行 LTR_harvest（基于 GenomeTools）---------
cd /data/gpfs03/ycui/wubin/Cymbidium/repeat_predict/LTR/LTR_harvest
#构建 GenomeTools 的索引（必须步骤）
gt suffixerator -db /data/gpfs03/ycui/wubin/Cymbidium/0.rawdata/Cymbidium.shortchr.fna \
    -indexname Cymbidium \
    -tis -suf -lcp -des -ssp -sds -dna
#-db：输入的 FASTA 文件路径。
#-indexname genome：索引文件的前缀名，将生成一组以 genome.* 命名的索引文件。
#-tis：创建拓扑索引（terminal index suffixes）。
#-suf：构建后缀数组（suffix array）。
#-lcp：构建最长公共前缀数组（longest common prefix array）。
#-des：保存序列描述（FASTA注释）。
#-ssp：保存序列位置。
#-sds：保存描述开始位置。
#-dna：表明输入是 DNA 序列。
##运行 ltrharvest 查找 LTR 元件------------
gt ltrharvest -index Cymbidium \
    -minlenltr 100 \
    -maxlenltr 7000 \
    -mintsd 4 -maxtsd 6 \
    -motif TGCA -motifmis 1 \
    -similar 85 -vic 10 \
    -seed 20 -seqids yes \
    > genome.fa.harvest.scn

#-index genome：使用上一步构建的索引（以 genome.* 为前缀）。
#-minlenltr最小长度 maxlenltr最大长度
#-mintsd 最小目标位点重复（TSD）的长度
#要求LTR序列中包含 TGCA 模体（通常用于判断LTR边界）
#-similar 85两个LTR之间的相似度必须≥85%
#-vic 10 在LTR边界两侧的10个碱基范围内搜索TSD

##3.3整合（LTR_retriever）-------------
cd /data/gpfs03/ycui/wubin/Cymbidium/repeat_predict/LTR/final
#合并.scn文件
cat /data/gpfs03/ycui/wubin/Cymbidium/repeat_predict/LTR/LTR_harvest/genome.fa.harvest.scn \
    /data/gpfs03/ycui/wubin/Cymbidium/repeat_predict/LTR/LTR_finder/Cymbidium.shortchr.fna.finder.combine.scn \
    > Cymbidium.rawLTR.scn
#合并数据
LTR_retriever -genome /data/gpfs03/ycui/wubin/Cymbidium/0.rawdata/Cymbidium.shortchr.fna \
    -inharvest Cymbidium.rawLTR.scn \
    -threads 10 

##4.全基因组重复注释（RepeatModeler + RepeatMasker）--------
##4.1构建物种特异 repeat library---------
cd /data/gpfs03/ycui/wubin/Cymbidium/repeat_predict/RepeatMasker/BuildDatabase
BuildDatabase -name Cymbidium \
    /data/gpfs03/ycui/wubin/Cymbidium/0.rawdata/Cymbidium.shortchr.fna
#-name 文库名称
RepeatModeler -database Cymbidium \
    -threads 8 -LTRStruct
#-database genome_db：指定上一步建立的数据库
#-pa 8：使用 8 个线程并行加速分析
#-LTRStruct：启动对 LTR结构的额外识别，结合 LTR_retriever 等工具增强对 LTR 元件的识别
#输出：consensi.fa.classified —— 自定义 repeat library。
##4.2 使用 RepeatMasker 进行注释---------
cd /data/gpfs03/ycui/wubin/Cymbidium/repeat_predict/RepeatMasker/repeatmasker
RepeatMasker -pa 16 \
    -lib /data/gpfs03/ycui/wubin/Cymbidium/repeat_predict/RepeatMasker/BuildDatabase/Cymbidium-families.fa \
    -gff  \
    /data/gpfs03/ycui/wubin/Cymbidium/0.rawdata/Cymbidium.shortchr.fna \
    -dir /data/gpfs03/ycui/wubin/Cymbidium/repeat_predict/RepeatMasker/repeatmasker
#-lib RM_*/consensi.fa.classified	指定自定义重复序列库
#-gff 输出gff
#genome/genome.fasta 输入的基因组序列文件
#-dir results/repeatmasker/	指定输出文件目录为 results/repeatmasker