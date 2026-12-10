# 激活环境
mamba activate braker3

mamba install bioconda::braker3 -y
mamba install bioconda::tsebra -y
mamba install bioconda::augustus -y

#检查Perl模块是否已安装
# 检查Perl版本
perl --version

# 检查Perl模块是否已安装
perl -e "use File::Spec::Functions; print \"File::Spec::Functions OK\n\";"
perl -e "use Hash::Merge; print \"Hash::Merge OK\n\";"
perl -e "use List::Util; print \"List::Util OK\n\";"
perl -e "use MCE::Mutex; print \"MCE::Mutex OK\n\";"
perl -e "use Module::Load::Conditional; print \"Module::Load::Conditional OK\n\";"
perl -e "use Parallel::ForkManager; print \"Parallel::ForkManager OK\n\";"
perl -e "use POSIX; print \"POSIX OK\n\";"
perl -e "use Scalar::Util::Numeric; print \"Scalar::Util::Numeric OK\n\";"
perl -e "use YAML; print \"YAML OK\n\";"
perl -e "use Math::Utils; print \"Math::Utils OK\n\";"
perl -e "use File::HomeDir; print \"File::HomeDir OK\n\";"

# GeneMark-ETP相关的额外模块
perl -e "use YAML::XS; print \"YAML::XS OK\n\";"
perl -e "use Data::Dumper; print \"Data::Dumper OK\n\";"
perl -e "use Thread::Queue; print \"Thread::Queue OK\n\";"
perl -e "use threads; print \"threads OK\n\";"

#检查 BRAKER 组件
# 1. 首先找到 braker.pl 的主目录，这是最关键的一步
which braker.pl
#查看组件
ls -la ~/anaconda3/envs/braker3/bin/ | grep -E "(filterGenemark|filterIntronsFindStrand|helpMod_braker|findGenesInIntrons|downsample_traingenes|ensure_n_training_genes|get_gc_content|get_etp_hints)"
#组件安装正常

####################
#安装GeneMark-ETP
cd /data/gpfs03/ycui/app/GeneMark-ETP
# 确保在包含 tar.gz 文件的目录中
ls -la
# 解压 GeneMark-ETP
tar -xzvf GeneMark-ETP.tar.gz

# 进入解压后的目录（名称可能类似 GeneMark-ETP 或 gmes_etp_linux_64）
cd GeneMark-ETP
# 获取当前绝对路径
ETP_PATH=$(pwd)
echo "GeneMark-ETP 安装路径: $ETP_PATH"
# 设置环境变量
export GENEMARK_PATH=$ETP_PATH
# 设置仅对该 conda 环境有效的环境变量
#在base文件后加入
export PATH=/data/gpfs03/ycui/app/GeneMark-ETP/GeneMark-ETP/bin:$PATH
export PATH=/data/gpfs03/ycui/app/GeneMark-ETP/GeneMark-ETP/bin/gmes:$PATH

# 检查工具是否在 PATH 中
which gmes_petap.pl
which gmetp.pl

# 运行安装检查脚本
chmod +x check_install.pl
# 即使换行符有问题，perl 命令通常也能处理
perl check_install.pl
#少这个
mamba install hcc::perl-statistics-linefit -y
# 运行详细测试（需要较长时间）
perl check_install.pl

####################
# 安装必须软件
mamba install bioconda::stringtie -y
mamba install bioconda::bedtools -y
mamba install bioconda::gffread -y


echo 'export PROTHINT_PATH=/data/gpfs03/ycui/wubin/Aloe2/package/ProtHint-2.6.0' >> ~/.bashrc


mamba install bioconda::seqkit -y
mamba install bioconda::agat -y
mamba install bioconda::sra-tools -y

mamba install bioconda::hisat2 -y
mamba install bioconda::fastp -y