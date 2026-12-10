setwd("D:/OneDrive/桌面/doing/芦荟/芦荟转录组25.5.20/火山图")
library(openxlsx)
Gel_Root<-read.xlsx("rawdata/Gel_Root.xlsx",sheet=1)
Gel_Stem<-read.xlsx("rawdata/Gel_Stem.xlsx",sheet=1)
Leaf_Gel<-read.xlsx("rawdata/Leaf_Gel.xlsx",sheet=1)
Leaf_Root<-read.xlsx("rawdata/Leaf_Root.xlsx",sheet=1)
Leaf_Stem<-read.xlsx("rawdata/Leaf_Stem.xlsx",sheet=1)
Root_Stem<-read.xlsx("rawdata/Root_Stem.xlsx",sheet=1)

#vocan
colnames(Gel_Root)
library(EnhancedVolcano)
# 去掉 log2FoldChange 或 padj 是 NA 的行
res_df_clean <- Gel_Root %>% 
  filter(!is.na(log2FoldChange), !is.na(padj))
nrow(Gel_Root)
nrow(res_df_clean)
# 假设你的差异表达数据是 res_df，含列 geneID, log2FoldChange, padj
p<-EnhancedVolcano(res_df_clean,
                lab = res_df_clean$geneID,
                x = "log2FoldChange",
                y = "padj",
                pCutoff = 0.01,
                FCcutoff = 5,
                pointSize = 2.0,
                labSize = 4.0,
                colAlpha = 0.8,
                legendPosition = "right",
                legendLabSize = 12,
                legendIconSize = 4.0,
                drawConnectors = TRUE,
                widthConnectors = 0.5)
ggsave("Gel_Root.pdf", plot = p, width = 16, height = 12)
