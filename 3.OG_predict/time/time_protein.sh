cd /data/gpfs03/ycui/wubin/Aloe/evolution2/time
mamba activate maketree
perl one_line_fasta.pl supermatrix.fas

aln_name="supermatrix_one_line.fa"
num=$( grep '>' $aln_name | wc -l )
len=$( sed -n '2,2p' $aln_name | sed 's/\r//' | sed 's/\n//' | wc -L )
perl FASTAtoPHYL.pl $aln_name $num $len

#1MCMCTree调用CODEML算海森矩阵
mcmctree mcmctree.ctl
#2.用更合适的蛋白质模型重新计算海森矩阵
#删除旧的计算文件，删除之前生成的 out.BV 和 rst 文件
#准备WAG模型文件：把 wag.dat（包含WAG模型经验矩阵的文件）从 dat 目录复制到你的工作目录
#修改tmp0001.ctl
#重新运行CODEML
codeml tmp0001.ctl
#重命名 rst2 为 in.BV
mv rst2 in.BV

#3.修改主控文件 mcmctree.ctl 使用近似似然法进行MCMC估计
#打开 mcmctree.ctl
usedata = 2 #启用近似似然法

#4.用MCMCTree正式运行MCMC估计分歧时间
mcmctree mcmctree.ctl
#读取你准备好的蛋白质数据、树、in.BV文件（海森矩阵），
#用近似似然方法快速计算似然函数，
#用MCMC采样来估计分歧时间
#结果会保存在指定的输出文件中