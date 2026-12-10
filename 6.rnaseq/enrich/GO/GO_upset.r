rm(list=ls())
setwd("D:/OneDrive/桌面/doing/芦荟/芦荟转录组25.5.20/enrich/GO")
#install.packages("UpSetR")
library(UpSetR)
library(dplyr)
#read data
library(openxlsx)
Gel_Root<-read.xlsx("结果/GO_Gel_Root_with_description.xlsx",sheet=1)
Gel_Stem<-read.xlsx("结果/GO_Gel_Stem_with_description.xlsx",sheet=1)
Leaf_Gel<-read.xlsx("结果/GO_Leaf_Gel_with_description.xlsx",sheet=1)
Leaf_Root<-read.xlsx("结果/GO_Leaf_Root_with_description.xlsx",sheet=1)
Leaf_Stem<-read.xlsx("结果/GO_Leaf_Stem_with_description.xlsx",sheet=1)
Root_Stem<-read.xlsx("结果/GO_Root_Stem_with_description.xlsx",sheet=1)
# 将多个 DEG 向量组合成列表
deg_list <- list(
  Gel_Root = Gel_Root$ID,
  Gel_Stem = Gel_Stem$ID,
  Leaf_Gel = Leaf_Gel$ID,
  Leaf_Root = Leaf_Root$ID,
  Leaf_Stem = Leaf_Stem$ID,
  Root_Stem = Root_Stem$ID
)

pdf("upset/upset_plot.pdf", width = 8, height = 6) 
upset(fromList(deg_list),order.by = "freq",
    sets = c("Gel_Root", "Gel_Stem", "Leaf_Gel", "Leaf_Root", "Leaf_Stem", "Root_Stem")
)
dev.off()  # 关闭设备，保存文件

# 取六个组的交集
common_genes <- Reduce(intersect, deg_list)
# 输出交集基因
print(common_genes)
names(Gel_Root)
#获取交集基因信息
common_GO<-Gel_Root[which(Gel_Root$ID %in% common_genes),c(1,2)]
write.xlsx(common_GO,"upset/common_GO.xlsx")
