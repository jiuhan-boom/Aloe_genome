setwd("D:/OneDrive/桌面/doing/芦荟/芦荟转录组25.5.20/火山图")
library(ggplot2)
library(dplyr)
#read data
library(openxlsx)
#------------
res_df<-read.xlsx("rawdata/Gel_Root.xlsx",sheet=1)
res_df_rm <- res_df %>%
  filter(abs(log2FoldChange) >= 1 & padj <= 0.05)
nrow(res_df)
nrow(res_df_rm)
write.xlsx(res_df_rm,"filter_Gel_Root.xlsx")
