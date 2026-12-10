rm(list=ls())
setwd("D:/OneDrive/桌面/doing/芦荟/芦荟转录组25.5.20/enrich/GO")

library(clusterProfiler)
library(dplyr)
library(tidyr)
library(stringr)
library(readr)

# 读取GO注释文件
library(openxlsx, help, pos = 2, lib.loc = NULL)
df <- read.xlsx("GO_annotation_results.xlsx",sheet=1)  # 修改为你的文件路径
colnames(df)

extract_go <- function(go_text, category) {
  if (is.na(go_text) || go_text == "") return(tibble())
  
  # 匹配 描述(GO:xxxxxxx) 结构
  # 用正则提取描述和GO ID
  matches <- str_match_all(go_text, "(.*?)\\(GO:(\\d{7})\\)")[[1]]
  
  if (nrow(matches) == 0) return(tibble())
  
  tibble(
    Description = str_trim(matches[,2]),
    GO = paste0("GO:", matches[,3]),
    Ontology = category
  )
}

# 展开每个GO类型并添加类型标签
df_long <- df %>%
  rowwise() %>%
  mutate(GO_BP = list(extract_go(GO_BP, "BP")),
         GO_CC = list(extract_go(GO_CC, "CC")),
         GO_MF = list(extract_go(GO_MF, "MF"))) %>%
  mutate(all_go = list(bind_rows(GO_BP, GO_CC, GO_MF))) %>%
  unnest(all_go) %>%
  dplyr::select(GeneID = Gene_ID, GO, Ontology, Description)

# 输出检查
head(df_long)
write.xlsx(df_long,"GO_annotation_rebuild2.xlsx")
