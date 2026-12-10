#提取 kmer 对
cd /data/gpfs03/ycui/wubin/Aloe/survey/jellyfish
seq_dir="/data/gpfs03/ycui/wubin/Aloe/survey/fastp"
FastK -v -t16 -k21 -M50 -T16 \
    $seq_dir/guangdongluhui_1.fastq \
    $seq_dir/guangdongluhui_2.fastq \
    -Nkmer_db

smudgeplot.py hetmers -L 18 -t 16 -o guangdongluhui_k21_L18 \
    --verbose kmer_db

smudgeplot.py all \
  -cov_min 19 \
  -o guangdongluhui \
  -t 16 \
  guangdongluhui_k21_L2_text.smu

Histex -G kmer_db  > kmer_k21.hist
genomescope2 -i kmer_k21.hist -k 21 -p 4 -o kmer_k21_4
