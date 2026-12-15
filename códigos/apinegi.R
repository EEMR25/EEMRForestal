library(jsonlite)
library(tidyverse)

inegi = jsonlite::fromJSON(
  "https://www.inegi.org.mx/app/api/denue/v1/consulta/Buscar/todos/19.72384,-101.218881/250/YOUR_INEGI_TOKEN",
  flatten = T
) %>%
  as_tibble()

library(leaflet)
inegi = inegi %>%
  mutate(Longitud=as.numeric(Longitud),
         Latitud=as.numeric(Latitud))

leaflet()%>%
  addProviderTiles(
    providers$OpenStreetMap
  )%>%
  addCircles(data=inegi,
             lng = ~Longitud,
             lat = ~Latitud
  )%>%
  addMeasure(primaryLengthUnit = "meters")

library(osmdata)  #open street map 
library(osrm)  #open source routing machine 

#Mi primer isocronas 
iso1=osrmIsochrone(loc= c(-101.218881, 19.72384),
                   breaks = c(5,10,15),  #cortes de tiempo en minutos 
                   osrm.profile = "foot", #modalidad 
)

iso2=osrmIsochrone(loc= c(-101.218881, 19.72384),
                   breaks = c(5,10,15),  #cortes de tiempo en minutos 
                   osrm.profile = "foot", #modalidad 
                   res=80)  #resoliución
iso1
iso2

leaflet()%>%
  addProviderTiles(providers$OpenStreetMap) %>%
  addPolygons(data=iso2)

$geocoding

library(mapboxapi)
mb_geocode(search_text = "Mexico,Morelia, Lago 3",
           country= "mex",
           output= "sf", access_token= 'YOUR_MAPBOX_TOKEN')