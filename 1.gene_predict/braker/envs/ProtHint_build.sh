cd /data/gpfs03/ycui/wubin/Aloe2/package
tar -xzf ProtHint-2.6.0.tar.gz

cd /data/gpfs03/ycui/wubin/Aloe2/package/ProtHint-2.6.0
ls -la bin/
# 设置 ProtHint 路径为 bin 目录
export PROTHINT_PATH=$(pwd)/bin

# 将 ProtHint 添加到 PATH
export PATH=$PROTHINT_PATH:$PATH

# 设置执行权限
chmod +x $PROTHINT_PATH/*.py
chmod +x $PROTHINT_PATH/*.pl 2>/dev/null

# 验证设置
ls -la $PROTHINT_PATH/prothint.py
