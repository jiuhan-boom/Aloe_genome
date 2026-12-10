setwd("D:/OneDrive/桌面/doing/芦荟/芦荟转录组25.5.20/火山图")
#install.packages("UpSetR")
library(UpSetR)
library(dplyr)
#read data
library(openxlsx)
Gel_Root<-read.xlsx("filter_Gel_Root.xlsx",sheet=1)
Gel_Stem<-read.xlsx("filter_Gel_Stem.xlsx",sheet=1)
Leaf_Gel<-read.xlsx("filter_Leaf_Gel.xlsx",sheet=1)
Leaf_Root<-read.xlsx("filter_Leaf_Root.xlsx",sheet=1)
Leaf_Stem<-read.xlsx("filter_Leaf_Stem.xlsx",sheet=1)
Root_Stem<-read.xlsx("filter_Root_Stem.xlsx",sheet=1)
# 将多个 DEG 向量组合成列表
deg_list <- list(
  Gel_Root = Gel_Root$geneID,
  Gel_Stem = Gel_Stem$geneID,
  Leaf_Gel = Leaf_Gel$geneID,
  Leaf_Root = Leaf_Root$geneID,
  Leaf_Stem = Leaf_Stem$geneID,
  Root_Stem = Root_Stem$geneID
)

pdf("upset_plot.pdf", width = 8, height = 6) 
upset(fromList(deg_list), order.by = "freq")
dev.off()  # 关闭设备，保存文件

# 将多个 DEG 向量组合成列表
deg_list <- list(
  Root_Gel = Gel_Root$geneID,
  Root_Leaf = Leaf_Root$geneID,
  Root_Stem = Root_Stem$geneID
)

pdf("upset_plot.pdf", width = 8, height = 6) 
upset(fromList(deg_list), order.by = "freq")
dev.off()  # 关闭设备，保存文件
