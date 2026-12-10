jar tf /data/gpfs03/ycui/anaconda3/envs/maketree/lib/batik-all-1.17.jar | grep SVGGraphics2D

# 编译
javac -cp ".:/data/gpfs03/ycui/anaconda3/envs/maketree/lib/batik-all-1.17.jar" dot_plotter.java

# 运行
java -Djava.awt.headless=true -cp ".:/data/gpfs03/ycui/anaconda3/envs/maketree/lib/batik-all-1.17.jar" dot_plotter \
   -g all.kb.gff -s all.collinearity -c dot.ctl -o aloe.svg
