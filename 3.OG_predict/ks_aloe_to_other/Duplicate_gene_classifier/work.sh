#BSUB -n 10
#BSUB -J duplicate
#BSUB -o %J.out
#BSUB -e %J.err
#BSUB -q normal_1day_new

duplicate_gene_classifier Aloe -s 3 -m 50 -e 1e-3