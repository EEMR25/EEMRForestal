install.packages("climatol")
library(climatol)
dat <- read.csv("C:/Users/eredm/Desktop/CentroGeo/IV/ejercicio4nov25/clima_ags.csv")
estacion=unique(dat$nsta)[1]
mth=unique(dat$mth)


df=rbind( sapply(mth,FUN=function(m,data){mean(data[data$mth==m,9],na.rm=TRUE)}, dat[dat$nsta==estacion & dat$yr>=1980 & dat$yr<=2020,]),
          sapply(mth,FUN=function(m,data){mean(data[data$mth==m,11],na.rm=TRUE)}, dat[dat$nsta==estacion & dat$yr>=1980 & dat$yr<=2020,]),
          sapply(mth,FUN=function(m,data){mean(data[data$mth==m,13],na.rm=TRUE)}, dat[dat$nsta==estacion & dat$yr>=1980 & dat$yr<=2020,]),
          sapply(mth,FUN=function(m,data){mean(data[data$mth==m,14],na.rm=TRUE)}, dat[dat$nsta==estacion & dat$yr>=1980 & dat$yr<=2020,])
)

data(climatol_data)

colnames(df)=colnames(datcli)
rownames(df)=rownames(datcli)

diagwl(df,cols=NULL,est=paste(estacion,"de Aguascalientes"),alt=unique(dat[dat$nsta==estacion,'alt']),per="1980-2020",mlab="en")


===================================================================================
  
  library(fmsb)
dat <- read.csv("C:/Users/eredm/Desktop/CentroGeo/IV/ejercicio4nov25/clima_ags.csv")
estacion=unique(dat$nsta)[1]
mth=unique(dat$mth)

i=15
#Preparacion  de los datos
yr=unique(dat[dat$nsta==estacion & dat$yr>=1980 & dat$yr<=2020,'yr'])



data=sapply(mth, FUN= function(mth,dat,field){return(dat[dat$mth==mth,field])},dat[dat$nsta==estacion & dat$yr>=1980 & dat$yr<=2020,],names(dat)[i])
datamax=sapply(mth, FUN= function(mth,dat,field){return(max(dat[dat$mth==mth,field],na.rm=T ))},dat[dat$nsta==estacion & dat$yr>=1980 & dat$yr<=2020,],names(dat)[i])
datamin=sapply(mth, FUN= function(mth,dat,field){return(min(dat[dat$mth==mth,field],na.rm=T ))},dat[dat$nsta==estacion & dat$yr>=1980 & dat$yr<=2020,],names(dat)[i])
rownames(data)=yr

#Elimino todos los años qeu no tienen datos
data=data[!is.na(rowSums(data)),]
#Radar chart
plotYr="1985"
plotDat=rbind(datamax,datamin,data[plotYr,] )
rownames(plotDat)=c("max","min",plotYr)
radarchart(as.data.frame(plotDat))


#Radar chart

iyr=1980+5*(0:7)
plotYr=paste(iyr,iyr+5,sep='-')
data=t(
  sapply(iyr,FUN=function(yr,dat,mth){
    sapply(mth, FUN= function(mth,dat,field,yr){return(mean(dat[dat$mth==mth,field],na.rm=T ))  },dat[dat$nsta==estacion & dat$yr>=yr & dat$yr<=(yr+4),],names(dat)[i])},dat,mth))
rownames(data)=plotYr
datamax=sapply(mth, FUN= function(mth,dat){return(max(dat[,mth],na.rm=T ))},data)
datamin=sapply(mth, FUN= function(mth,dat){return(min(dat[,mth],na.rm=T ))},data)

plotDat=rbind(datamax,datamin,data[plotYr,] )
rownames(plotDat)=c("max","min",plotYr)
# plotDat=rbind(  datamax,datamin,data[plotYr,] )
# rownames(plotDat)=c("max","min",plotYr)
# radarchart(as.data.frame(plotDat),pcol=heat.colors(length(plotYr),rev=T), pfcol=heat.colors(length(plotYr),rev=T,alpha=0.3),plw=3,plty=1, axistype=2,axislabcol="grey",vlcex=0.7)
# legend(x=1.5,y=0.4,legend=plotYr, bty = "n", pch=20 , col=heat.colors(length(plotYr),rev=T), text.col = "grey", cex=1.5, pt.cex=5)

radarchart(as.data.frame(plotDat),pcol=rainbow(length(plotYr),start=0.0, end=0.65, rev=T,alpha=1), pfcol=rainbow(length(plotYr),start=0.0, end=0.65, rev=T,alpha=0.3),plw=3,plty=1, axistype=2,axislabcol="grey",vlcex=0.7)
legend(x=1.075,y=1.12,legend=plotYr, bty = "n", pch=20 , col=rainbow(length(plotYr),start=0.0, end=0.65, rev=T,alpha=1), text.col = "grey5", cex=0.6, pt.cex=2)