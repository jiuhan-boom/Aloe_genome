mamba create -n genome_survey
mamba activate genome_survey

mamba install bioconda::jellyfish -y
mamba install bioconda::genomescope2 -y
mamba install bioconda::fastp -y
mamba install bioconda::smudgeplot -y

mamab activate survey
mamba install bioconda::fastk -y
mamba install bioconda::smudgeplot -y
mamba install bioconda::kmc -y
mamba install bioconda::genomescope2 -y