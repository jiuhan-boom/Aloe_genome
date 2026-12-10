rm(list=ls())
setwd("D:/OneDrive/桌面/doing/芦荟/芦荟转录组25.5.20/enrich/KEGG")

library(clusterProfiler)
library(openxlsx)
library(dplyr)
library(tidyr)
library(stringr)

#读取数据 ------------
library(openxlsx)
kegg_anno <- read.xlsx("kegg_annotation_results.xlsx", sheet = 1)
# 拆分多个 pathway
kegg_long <- kegg_anno %>%
  mutate(ko_split = strsplit(as.character(`ko_ID:ko_name`), "\\|")) %>%
  unnest(ko_split) %>%
  mutate(
    ko_ID = str_extract(ko_split, "^ko\\d+"),
    Description = str_replace(ko_split, "^ko\\d+:", "")
  ) %>%
  select(gene_ID, ko_ID, Description)

# 构建 TERM2GENE 和 TERM2NAME
TERM2GENE <- kegg_long %>% select(ko_ID, gene_ID)
TERM2NAME <- kegg_long %>% select(ko_ID, Description) %>% distinct()

#读取list
deg_list <- read.xlsx("D:/OneDrive/桌面/doing/芦荟/芦荟转录组25.5.20/enrich/genelist/filter_Leaf_Stem.xlsx",
    sheet=1)
names(deg_list)

# 运行富集分析
kegg_enrich <- enricher(
  gene = deg_list$geneID,
  TERM2GENE = TERM2GENE,
  TERM2NAME = TERM2NAME,
  minGSSize = 1
)

#查看结果 -------------------
head(kegg_enrich)
write.xlsx(as.data.frame(kegg_enrich), "KEGG结果/KEGG_Leaf_Stem.xlsx")


#绘制气泡图
# 加载绘图包
library(enrichplot)

# 绘制气泡图
library(enrichplot)
library(ggplot2)
p<-dotplot(kegg_enrich, showCategory = 20, font.size = 10, title = "Leaf_Stem_Enrichment Bubble Plot")
ggsave("dotplot/KEGG_Bubble_Leaf_Stem.pdf", plot = p, width = 10, height = 8) 
