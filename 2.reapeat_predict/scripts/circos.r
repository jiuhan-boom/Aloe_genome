# 安装并加载包（如未安装先运行一次install.packages）
# install.packages("circlize")
library(circlize)

# --- 1. 读取染色体长度文件 ---
# 格式：chr<tab>length
chrom_len <- read.table("chrom_length.txt", header=FALSE, col.names=c("chr", "length"))

# --- 2. 读取重复元素BED文件 ---
# 统一格式：chr start end
ltr <- read.table("LTR.bed", header=FALSE, col.names=c("chr","start","end"))
repeatmasker <- read.table("RepeatMasker.bed", header=FALSE, col.names=c("chr","start","end"))
misa <- read.table("MISA.bed", header=FALSE, col.names=c("chr","start","end"))
trf <- read.table("TRF.bed", header=FALSE, col.names=c("chr","start","end"))

# --- 3. 初始化circos ---
circos.clear()
circos.par("start.degree"=90)  # 圆起始角度，可调整

circos.initialize(factors = chrom_len$chr,
                  xlim = cbind(rep(0, nrow(chrom_len)), chrom_len$length))

# --- 4. 绘制轨道函数 ---
plot_track <- function(data, col, track.height=0.1){
  circos.genomicTrackPlotRegion(data, ylim=c(0,1),
                               panel.fun = function(region, value, ...) {
                                 circos.genomicRect(region, value, col = col, border = NA, ...)
                               },
                               track.height = track.height,
                               bg.border = NA)
}

# --- 5. 画各个轨道 ---
plot_track(ltr, "red", 0.1)
plot_track(repeatmasker, "blue", 0.1)
plot_track(misa, "green", 0.1)
plot_track(trf, "orange", 0.1)

# --- 6. 添加染色体标签 ---
circos.trackPlotRegion(ylim = c(0, 1), track.height=0.05, bg.border=NA,
                       panel.fun = function(x, y) {
                         chr = CELL_META$sector.index
                         xcenter = (CELL_META$xlim[1] + CELL_META$xlim[2]) / 2
                         circos.text(xcenter, 0.5, chr, facing = "bending.inside",
                                     niceFacing = TRUE, cex=0.6)
                       })

# --- 7. 完成 ---
circos.clear()
