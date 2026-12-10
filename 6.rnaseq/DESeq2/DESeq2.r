setwd("D:/OneDrive/桌面/doing/芦荟/芦荟转录组25.5.20/DESeq2")

library(openxlsx, help, pos = 2, lib.loc = NULL)
library(DESeq2)
# 读取计数数据和样本信息
countData <- read.xlsx("aloe_genecount.xlsx",sheet=1)
rownames(countData)<-countData[,1] #赋值行名
countData<-countData[,-1] #删除第一列
colnames(countData) <- c("Gel4", "Gel6", "Gel7", "Leaf4", "Leaf6", "Leaf7",
                         "Root4", "Root6", "Root7", "Stem4", "Stem6", "Stem7")
sampleInfo <- read.xlsx("sample_info.xlsx", sheet=1)
head(sampleInfo)
# 创建 DESeq 数据集对象
dds <- DESeqDataSetFromMatrix(countData = countData,
                              colData = sampleInfo,
                              design = ~ condition) #condition为sampleInfo里指定分类的列
#可能会有Warning，将sampleInfo进行factor转化，不影响后续
# 运行差异表达分析
dds <- DESeq(dds)

#提取Leaf vs Root
res <- results(dds, contrast=c("condition", "Leaf", "Root"))
res$geneID<-rownames(res)
write.xlsx(res,"Leaf_Root.xlsx")
#提取Leaf vs Gel
res <- results(dds, contrast=c("condition", "Leaf", "Gel"))
res$geneID<-rownames(res)
write.xlsx(res,"Leaf_Gel.xlsx")
#提取Leaf vs Stem
res <- results(dds, contrast=c("condition", "Leaf", "Stem"))
res$geneID<-rownames(res)
write.xlsx(res,"Leaf_Stem.xlsx")
#提取Gel vs Root
res <- results(dds, contrast=c("condition", "Gel", "Root"))
res$geneID<-rownames(res)
write.xlsx(res,"Gel_Root.xlsx")
#提取Gel vs Stem
res <- results(dds, contrast=c("condition", "Gel", "Stem"))
res$geneID<-rownames(res)
write.xlsx(res,"Gel_Stem.xlsx")
#提取Root vs Stem
res <- results(dds, contrast=c("condition", "Root", "Stem"))
res$geneID<-rownames(res)
write.xlsx(res,"Root_Stem.xlsx")
