#进化基因组
mamba activate envolution
#1.orthofinder分析
#解压所有.gz文件
cd /data/gpfs03/ycui/wubin/Aloe/evolution2/protein_input
#进行orthofinder分析
orthofinder -f prefixed

#2.筛选低拷贝单拷贝基因LCN genes建树
#在至少14个物种中有基因（覆盖率 ≥ 21/23）
#每个物种最多含2个基因（允许少量重复，但控制多拷贝）
cd /data/gpfs03/ycui/wubin/Aloe/evolution2/protein_input/prefixed/OrthoFinder/Results_Aug01/Orthogroups
mkdir -p filter

python filter_orthogroups2.py
#提取筛选得到的LNG基因
cut -f1 LNG_candidate_orthogroups.tsv > LNG.txt
sed -i 's/\r$//' LNG.txt #debug:去除非法字符
#见getogs.sh


#3.在筛选的OG fa文件中每个物种只保留最长的序列作为单拷贝
cd /data/gpfs03/ycui/wubin/Aloe/evolution2/iqtree
mkdir -p Filtered_OG_SingleCopy
input_dir="Filtered_OG_FASTA"
output_dir="Filtered_OG_SingleCopy"

python keep_longest_per_species.py -i $input_dir -o $output_dir

#4.对每一个OG构建进化树：多序列比对 + 修剪 + 基因树构建（单个OG）
#见MAS.sh

#拼接所有剪切文件
AMAS.py concat \
 -i MSA_filtered/*.trimmed \
 -f fasta -d aa \
 -t supermatrix.fas \
 -p partitions.txt

#建树
#为partitions_iqtree添加表头
sed 's/^/PROT, /' partitions.txt > partitions_iqtree.txt
grep ">" supermatrix.fas

mkdir -p iqtree
mkdir -p iqtree/g
mkdir -p iqtree/spmbb

iqtree -s supermatrix.fas \
        -p partitions_iqtree.txt \
        -m MFP+MERGE \
        -bb 1000\
        -T AUTO \
        -pre iqtree/spmbb/supertree

iqtree -s supermatrix.fas \
        -p partitions_iqtree.txt \
        -g SpeciesTree_rooted_node_labels.txt \
        -m MFP+MERGE \
        -bb 1000 \
        -T AUTO \
        -pre iqtree/g/supertree

nw_reroot supertree.treefile Musa_acuminata Ananas_comosus > rerooted_tree.nwk
