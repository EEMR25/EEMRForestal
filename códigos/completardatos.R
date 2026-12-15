install.packages('dplyr')
install.packages('VIM')
install.packages('zoo')
install.packages('laeken')
install.packages('missForest')
library(dplyr)

datos <- read.csv("C:/Users/eredm/Desktop/CentroGeo/IV/ejercicio4nov25/clima_ags.csv")
# Cargar los datos biblioteca readr

datos=rename(datos,precipitacion = `LLUVIA.TOTAL.MENSUAL`,
             tmax = `TEMPERATURA.MÁXIMA.PROMEDIO`,
             tmin = `TEMPERATURA.MÍNIMA.PROMEDIO`,
             tmed = `TEMPERATURA.MEDIA.MENSUAL`)
# Seleccionar una estación ejemplo
estacion <- unique(datos$nsta)[1]

serie=datos[datos$nsta==estacion,]


library(zoo)

#Interpolación lineal, rule=2 indica que los puntos fuera de rango de tiempo se les dará el último valor
serie$tmed_interp <- na.approx(serie$tmed, rule=2)


mar=par('mar')
#Cambiamos los margenes de graficación
par(mar=c(mar[1]+3,mar[2:4]))

plot(serie$tmed_interp, type='s', col='#f72f2f', xaxt='n', xlab='',
     main=paste('Interpolación lineal de temperatura -', estacion),
     ylab='Temperatura media (°C)')
points(serie$tmed_interp,col='#d42a2a',cex=0.35,pch=19)
grid(nx = NULL, ny = NULL, lty = 2, col = "gray",  lwd = 2)
#Ponemos las etiquetas solo cada k meses
k=5
xpos=k*(1:as.integer(nrow(serie)/k)) #Posiciones de las etiquetas
xlabels=paste(serie$yr,serie$mth,sep='.')[xpos] #Etiquetas seleccionadas
#Se aplican las etiquetas
axis(1, at=xpos,labels=xlabels, las=2)
#Ponemos título al eje x
title(xlab="Fecha", line=5, cex.lab=1.2, family="Calibri Light")

serie$tmed_interp <- serie$tmed
mth=unique(serie$mth)
for (m in mth)
  serie$tmed_interp[serie$mth==m] <-na.approx(serie$tmed[serie$mth==m], rule=2)


mar=par('mar')
#Cambiamos los margenes de graficación
par(mar=c(mar[1]+3,mar[2:4]))

plot(serie$tmed_interp, type='s', col='#f72f2f', xaxt='n', xlab='',
     main=paste('Interpolación lineal de temperatura -', estacion),
     ylab='Temperatura media (°C)')
points(serie$tmed_interp,col='#d42a2a',cex=0.35,pch=19)
grid(nx = NULL, ny = NULL, lty = 2, col = "gray",  lwd = 2)
#Ponemos las etiquetas solo cada k meses
k=5
xpos=k*(1:as.integer(nrow(serie)/k)) #Posiciones de las etiquetas
xlabels=paste(serie$yr,serie$mth,sep='.')[xpos] #Etiquetas seleccionadas
#Se aplican las etiquetas
axis(1, at=xpos,labels=xlabels, las=2)
#Ponemos título al eje x
title(xlab="Fecha", line=5, cex.lab=1.2, family="Calibri Light")

____________

serie=serie[serie$yr>=1965,]
serie$tmed_interp <- serie$tmed
mth=unique(serie$mth)
for (m in mth)
  serie$tmed_interp[serie$mth==m] <-na.approx(serie$tmed[serie$mth==m], rule=2)

mar=par('mar')
#Cambiamos los margenes de graficación
par(mar=c(mar[1]+3,mar[2:4]))

plot(serie$tmed_interp, type='s', col='#f72f2f', xaxt='n', xlab='',
     main=paste('Interpolación lineal de temperatura -', estacion),
     ylab='Temperatura media (°C)')
points(serie$tmed,col=4,cex=0.65,pch=19)
points(serie$tmed_interp,col='#d42a2a',cex=0.25,pch=19)

grid(nx = NULL, ny = NULL, lty = 2, col = "gray",  lwd = 2)
#Ponemos las etiquetas solo cada k meses
k=5
xpos=k*(1:as.integer(nrow(serie)/k)) #Posiciones de las etiquetas
xlabels=paste(serie$yr,serie$mth,sep='.')[xpos] #Etiquetas seleccionadas
#Se aplican las etiquetas
axis(1, at=xpos,labels=xlabels, las=2)
#Ponemos título al eje x
title(xlab="Fecha", line=5, cex.lab=1.2, family="Calibri Light")

par(mar=mar)

library(VIM)

#Que variables son importantes para la precipitacion?
modelo <- lm(precipitacion ~ tmed + tmax + tmin, data=datos)
print(modelo)

# Imputación con k vecinos más cercanos
datos_kNN <- kNN(datos[, c("precipitacion", "tmed",'tmax','tmin')])

skNN=datos_kNN[datos$nsta==estacion & datos$yr>=1965,]

mar=par('mar')
#Cambiamos los margenes de graficación
par(mar=c(mar[1]+3,mar[2:4]))

plot(skNN$precipitacion, type='l', col='#f72f2f', xaxt='n', xlab='',
     main=paste('Interpolación con kNN  de precipitación-', estacion),
     ylab='Precipitación (mm)')
points(skNN$precipitacion,col=4,cex=0.65,pch=19)
points(serie$precipitacion,col='#d42a2a',cex=0.25,pch=19)

grid(nx = NULL, ny = NULL, lty = 2, col = "gray",  lwd = 2)
#Ponemos las etiquetas solo cada k meses
k=5
xpos=k*(1:as.integer(nrow(serie)/k)) #Posiciones de las etiquetas
xlabels=paste(serie$yr,serie$mth,sep='.')[xpos] #Etiquetas seleccionadas
#Se aplican las etiquetas
axis(1, at=xpos,labels=xlabels, las=2)
#Ponemos título al eje x
title(xlab="Fecha", line=5, cex.lab=1.2, family="Calibri Light")
============================
library(VIM)
#Que variables son importantes para la precipitacion?
modelo <- lm(precipitacion ~ tmed + tmax + tmin, data=datos)
summary(modelo)

# Imputación con k vecinos más cercanos
datos_kNN <- kNN(datos[, c("precipitacion", "tmed",'tmax','tmin')])

skNN=datos_kNN[datos$nsta==estacion & datos$yr>=1965,]

mar=par('mar')
#Cambiamos los margenes de graficación
par(mar=c(mar[1]+3,mar[2:4]))

plot(skNN$precipitacion, type='l', col='#f72f2f', xaxt='n', xlab='',
     main=paste('Interpolación con kNN  de precipitación-', estacion),
     ylab='Precipitación (mm)')
points(skNN$precipitacion,col=4,cex=0.65,pch=19)
points(serie$precipitacion,col='#d42a2a',cex=0.25,pch=19)

grid(nx = NULL, ny = NULL, lty = 2, col = "gray",  lwd = 2)
#Ponemos las etiquetas solo cada k meses
k=5
xpos=k*(1:as.integer(nrow(serie)/k)) #Posiciones de las etiquetas
xlabels=paste(serie$yr,serie$mth,sep='.')[xpos] #Etiquetas seleccionadas
#Se aplican las etiquetas
axis(1, at=xpos,labels=xlabels, las=2)
#Ponemos título al eje x
title(xlab="Fecha", line=5, cex.lab=1.2, family="Calibri Light")

par(mar=mar)


library(laeken)
datos_kNN <- kNN(datos[, c("precipitacion", "tmed",'tmax','tmin')], numFun = weightedMean, weightDist=TRUE)



# Imputación con Random Forest
datos_rf <- missForest(datos[, c("precipitacion", "tmed", "tmax", "tmin")])

sRF=datos_rf$ximp[datos$nsta==estacion & datos$yr>=1965,]

mar=par('mar')
#Cambiamos los margenes de graficación
par(mar = c(4, 4, 2, 1))  # márgenes más compactos


plot(sRF$precipitacion, type='s', col='#f72f2f', xaxt='n', xlab='',
     main=paste('Interpolación con Random forest de Precipitación -', estacion),
     ylab='Precipitación (mm)')
points(sRF$precipitacion,col=4,cex=0.65,pch=19)
points(serie$precipitacion,col='#d42a2a',cex=0.25,pch=19)

grid(nx = NULL, ny = NULL, lty = 2, col = "gray",  lwd = 2)
#Ponemos las etiquetas solo cada k meses
k=5
xpos=k*(1:as.integer(nrow(serie)/k)) #Posiciones de las etiquetas
xlabels=paste(serie$yr,serie$mth,sep='.')[xpos] #Etiquetas seleccionadas
#Se aplican las etiquetas
axis(1, at=xpos,labels=xlabels, las=2)
#Ponemos título al eje x
title(xlab="Fecha", line=5, cex.lab=1.2, family="Calibri Light")