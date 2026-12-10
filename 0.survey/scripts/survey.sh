mamba activate genome_survey
# 1) 质控 + 去接头
dir_raw="/data/gpfs03/ycui/wubin/Aloe/survey/rawdata"
dir_out="/data/gpfs03/ycui/wubin/Aloe/survey/fastp"
fastp -i $dir_raw/guangdongluhui_gen_1.fq \
    -I $dir_raw/guangdongluhui_gen_2.fq \
    -o $dir_out/guangdongluhui_1.fq.gz \
    -O $dir_out/guangdongluhui_2.fq.gz \
    -w 20

#快速判断质体影响
cd /data/gpfs03/ycui/wubin/Aloe/survey/jellyfish
# 计数 k=31，大小可以设大一些避免溢出（比如 -s 5G）
seq_dir="/data/gpfs03/ycui/wubin/Aloe/survey/fastp"
jellyfish count -C -m 17 -s 5G -t 16 \
    $seq_dir/guangdongluhui_1.fastq $seq_dir/guangdongluhui_2.fastq \
    -o aloe31.jf

jellyfish histo -t 16 aloe31.jf > aloe31.histo

# 看 histogram 前几个频率（若有超高拷贝峰会很明显）
head -n 50 aloe31.histo

#用 GenomeScope2 拟合
genomescope2 -i aloe17.histo -k 17 -o aloe17_2

#从 Jellyfish DB dump k-mer + 计数
# L = lower cutoff，U = upper cutoff（比如 1e6）
jellyfish dump -c -L 2 -U 1000000 aloe31.jf > aloe31.dump
#Smudgeplot 提取 het-kmer pairs
smudgeplot.py hetkmers -o aloe31.kpair -k 21 aloe31.dump

# 方法 A：先生成 coverage table（hetkmers 已生成），再一键 plot 或 all
smudgeplot.py plot aloe31.kpair_coverages.tsv -o aloe31_smudgeplot
# 或（新版 README 有个 all 命令）
smudgeplot.py all -o aloe31_all aloe31.kpair.smu
