# 1. 进入你的蛋白目录
cd /data/gpfs03/ycui/wubin/Aloe2/evolution/genome/protein

# 3. 解压所有的 .gz 文件到新目录
gunzip -c *.gz  # 这个命令会解压到当前目录，但让我们用更安全的方式：

# 5. 现在合并所有解压后的文件
cat *.faa > combined_protein_evidence/combined_protein_evidence.faa

# 6. 检查合并后的文件
cd combined_protein_evidence
grep -c "^>" combined_protein_evidence.faa

# 7. 将合并文件移动到你的工作目录（根据你的项目结构调整路径）
mv combined_protein_evidence.faa /path/to/your/phormium_tenax_project/evidence/

cd-hit -i combined_protein_evidence.faa -o combined_protein_evidence_deduplicated_95.faa -c 0.95



#############
cd /data/gpfs03/ycui/wubin/Aloe2/evolution/genome/protein
cat Apostasia_Shenzhenica.faa Asparagus_officinalis.faa > combined_protein_evidence/combined_protein_evidence_min.faa

cd-hit -i combined_protein_evidence_min.faa -o combined_protein_evidence_min_0.9.faa -c 0.9