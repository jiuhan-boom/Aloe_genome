cd /data/gpfs03/ycui/wubin/Aloe2/evolution/genome/genome/Hemerocallidaceae/Hemerocallis_citrina
gunzip Hemerocallis_citrina.fna.gz

#或者用这个命令只看序列部分（跳过标题行）
grep -v "^>" Hemerocallis_citrina.fna | head -n 5

mamba activate braker2
dir_genome="/data/gpfs03/ycui/wubin/Aloe2/evolution/genome/genome/Hemerocallidaceae/Hemerocallis_citrina/Hemerocallis_citrina.fna"
dir_env="/data/gpfs03/ycui/wubin/Aloe2/evolution/genome/genome/combined_protein_evidence.faa"
dir_result="/data/gpfs03/ycui/wubin/Aloe2/evolution/genome/genome/Hemerocallidaceae/Hemerocallis_citrina/annotation"
braker.pl \
    --genome=$dir_genome \
    --prot_seq=$dir_env \
    --softmasking \
    --cores=20 \
    --gff3 \
    --workingdir=$dir_result \
    --species=Hemerocallis_citrina

# 设置 PROTHINT_PATH
export PROTHINT_PATH=/data/gpfs03/ycui/wubin/Aloe2/package/ProtHint-2.6.0/bin
# 验证路径
ls $PROTHINT_PATH/prothint.py

export GENEMARK_PATH=/data/gpfs03/ycui/anaconda3/envs/braker2/share/gmes_linux64/gmes_linux_64_4
echo $GENEMARK_PATH
ls $GENEMARK_PATH/gmes_petap.pl

dir_genome="/data/gpfs03/ycui/wubin/Aloe2/evolution/genome/genome/Hemerocallidaceae/Hemerocallis_citrina/Hemerocallis_citrina.fna"
dir_env="/data/gpfs03/ycui/wubin/Aloe2/evolution/genome/genome/combined_protein_evidence.faa"
dir_result="/data/gpfs03/ycui/wubin/Aloe2/evolution/genome/genome/Hemerocallidaceae/Hemerocallis_citrina/result"
braker.pl \
    --genome=$dir_genome \
    --prot_seq=$dir_env \
    --softmasking \
    --cores=20 \
    --gff3 \
    --workingdir=$dir_result \
    --species=Hemerocallis_citrina