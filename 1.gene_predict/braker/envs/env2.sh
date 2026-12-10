#base环境加载singularity
mamba install conda-forge::singularity -y
singularity --version
# 在合适的位置创建目录
mkdir -p /data/gpfs03/ycui/tools/braker3_singularity
cd /data/gpfs03/ycui/tools/braker3_singularity

# 构建 Singularity 镜像（这需要一些时间）
singularity build braker3.sif docker://teambraker/braker3:latest

# 复制测试脚本
singularity exec -B $PWD:$PWD braker3.sif cp /opt/BRAKER/example/singularity-tests/test1.sh .
singularity exec -B $PWD:$PWD braker3.sif cp /opt/BRAKER/example/singularity-tests/test2.sh .
singularity exec -B $PWD:$PWD braker3.sif cp /opt/BRAKER/example/singularity-tests/test3.sh .

# 设置环境变量
export BRAKER_SIF=/data/gpfs03/ycui/tools/braker3_singularity/braker3.sif

# 运行测试（可能需要修改脚本中的路径）
bash test1.sh
bash test2.sh
bash test3.sh

# 激活环境
conda activate braker2

# 安装 YAML 模块
mamba install -c bioconda perl-yaml -y

# 安装其他可能缺失的 Perl 模块
mamba install -c bioconda -c conda-forge \
    perl-app-cpanminus \
    perl-cwd \
    perl-data-dumper \
    perl-file-path \
    perl-file-spec \
    perl-file-temp \
    perl-findbin \
    perl-getopt-long \
    perl-hash-merge \
    perl-list-util \
    perl-mce-mutex \
    perl-math-utils \
    perl-parallel-forkmanager \
    perl-statistics-linefit \
    perl-storable \
    perl-thread-queue \
    perl-yaml-xs \
    perl-threads \
    -y
