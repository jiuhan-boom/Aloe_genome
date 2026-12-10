#BSUB -n 10
#BSUB -J blastp
#BSUB -o %J.out
#BSUB -e %J.err
#BSUB -q normal_2week

MCScanX -s 3 -m 50 -e 1e-3 -a all