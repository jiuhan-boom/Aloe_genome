conda create -n repeat -y
conda activate repeat
#安装trf
conda install bioconda::trf -y
#安装mist
#misa.pl安装位置 /data/gpfs03/ycui/wubin/database/misa/misa.pl
#调用方式perl /data/gpfs03/ycui/wubin/database/misa/misa.pl

#安装genometools
conda install bioconda::genometools-genometools -y
#安装ltr_finder
conda install bioconda::ltr_finder -y
conda install bioconda::ltr_finder_parallel -y
#repeatmodeler
conda install bioconda::repeatmodeler -y
#

