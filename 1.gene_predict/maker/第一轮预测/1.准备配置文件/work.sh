#BSUB -J maker
#BSUB -n 20
#BSUB -q normal_2week
#BSUB -o work.out
#BSUB -e work.err
#BSUB -R "rusage[mem=5000]"     
#BSUB -M 100000                 

# MAKER会自动识别当前目录下的这4个文件
maker -fix_nucleotides -cpu 20
