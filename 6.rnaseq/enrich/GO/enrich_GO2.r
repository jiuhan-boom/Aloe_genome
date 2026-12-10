rm(list=ls())
setwd("D:/OneDrive/桌面/doing/芦荟/芦荟转录组25.5.20/enrich/GO")

library(clusterProfiler)
library(openxlsx)
library(dplyr)

#读取数据 ------------
library(openxlsx)
gene_list <- read.xlsx("D:/OneDrive/桌面/doing/芦荟/芦荟转录组25.5.20/enrich/genelist/filter_Root_Stem.xlsx",
    sheet=1)
names(gene_list)
gene2go <- read.xlsx("GO_annotation_rebuild2.xlsx", sheet = 1)

# 构建 TERM2GENE（GO 和 GeneID）
TERM2GENE <- gene2go %>% 
  dplyr::select(GO, GeneID) %>% 
  distinct()

# 构建 TERM2NAME（GO 和 Description）
TERM2NAME <- gene2go %>%
  dplyr::select(GO, Description) %>%
  distinct()

# 运行富集分析
ego <- enricher(
  gene = gene_list$geneID,
  TERM2GENE = TERM2GENE,
  TERM2NAME = TERM2NAME,
  minGSSize = 1
)
#查看结果 -------------------
head(ego)
# 保存结果（转换为数据框）
write.xlsx(as.data.frame(ego), "结果/GO_Root_Stem_with_description2.xlsx")

#绘制气泡图
# 加载绘图包
library(enrichplot)

# 绘制气泡图
library(enrichplot)
library(ggplot2)
p<-dotplot(ego, showCategory = 20, font.size = 10, title = "Root_Stem_Enrichment Bubble Plot")
ggsave("dotplot/GO_Bubble_Root_Stem.pdf", plot = p, width = 10, height = 8) 
