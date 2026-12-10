from pyfaidx import Fasta

genome = Fasta('/data/gpfs03/ycui/wubin/Aloe/PlantiSMASH_25.7.13/rawdata/Chr.fasta')

window_size = 1000000

with open('gc_content.bed', 'w') as out:
    for chrom in genome.keys():
        length = len(genome[chrom])
        for start in range(0, length, window_size):
            end = min(start + window_size, length)
            seq = genome[chrom][start:end].seq.upper()
            gc = (seq.count('G') + seq.count('C')) / len(seq) if len(seq) > 0 else 0
            out.write(f"{chrom}\t{start}\t{end}\t{gc:.4f}\n")