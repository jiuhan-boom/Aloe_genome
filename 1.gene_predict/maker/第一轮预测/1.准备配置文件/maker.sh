#激活环境
mamba activate maker

cd /data/gpfs03/ycui/wubin/Aloe2/evolution/genome/genome/Hemerocallidaceae/Hemerocallis_citrina/maker/first_round
# 创建maker配置文件
maker -CTL

# MAKER会自动识别当前目录下的这4个文件
maker -cpus 8