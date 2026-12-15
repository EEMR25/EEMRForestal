import numpy as np
from osgeo import gdal, gdalconst

# 1. Rutas
path_base = r'C:\Users\eredm\Desktop\Trabajo\puntacolorada\Raster\EE\ueol.tif'
path_desmonte = r'C:\Users\eredm\Desktop\Trabajo\puntacolorada\Raster\custf_1.tif'
path_out = r'C:\Users\eredm\Desktop\Trabajo\puntacolorada\Raster\EE\cu_ueol_desm_ee.tif'

# 2. Abrir archivos 
ds_base = gdal.Open(path_base)
ds_des = gdal.Open(path_desmonte)

# 3. CREAR UN RÁSTER TEMPORAL DEL DESMONTE ALINEADO AL GRANDE
# Esto remuestrea el desmonte para que tenga el mismo tamaño de píxel y extensión que el base
mem_driver = gdal.GetDriverByName('MEM')
ds_des_alin = mem_driver.Create('', ds_base.RasterXSize, ds_base.RasterYSize, 1, gdal.GDT_Float32)
ds_des_alin.SetGeoTransform(ds_base.GetGeoTransform())
ds_des_alin.SetProjection(ds_base.GetProjection())

# Llenar el temporal con NoData inicialmente
band_alin = ds_des_alin.GetRasterBand(1)
band_alin.SetNoDataValue(-9999.0)
band_alin.Fill(-9999.0)

# Reproyectar/Alinear el desmonte pequeño al molde del grande
gdal.ReprojectImage(ds_des, ds_des_alin, ds_des.GetProjection(), ds_base.GetProjection(), gdalconst.GRA_NearestNeighbour)

# 4. LEER MATRICES (Ahora ambas tienen el mismo tamaño exacto: filas x columnas)
data_base = ds_base.GetRasterBand(1).ReadAsArray().astype(np.float32)
data_des_ready = ds_des_alin.GetRasterBand(1).ReadAsArray().astype(np.float32)

# 5. SUPERPOSICIÓN LÓGICA
# Donde el desmonte alineado tenga datos válidos (distinto de -9999 y >= 0), reemplazamos
# Definimos qué es "NoData" en el ráster de desmonte
nodata_val = -9999.0

# La máscara ahora solo excluye el valor de NoData. 
# Permitimos valores negativos (como -0.3)
mask = (data_des_ready != nodata_val)

# Aplicamos el reemplazo
data_base[mask] = data_des_ready[mask]

# 6. GUARDAR EL RESULTADO FINAL
driver_tiff = gdal.GetDriverByName('GTiff')
ds_out = driver_tiff.Create(path_out, ds_base.RasterXSize, ds_base.RasterYSize, 1, gdal.GDT_Float32)
ds_out.SetGeoTransform(ds_base.GetGeoTransform())
ds_out.SetProjection(ds_base.GetProjection())

out_band = ds_out.GetRasterBand(1)
out_band.WriteArray(data_base)
out_band.SetNoDataValue(-9999.0)

# Limpiar y cerrar
ds_out.FlushCache()
ds_base = ds_des = ds_des_alin = ds_out = None

iface.addRasterLayer(path_out, "LS24_Final_Superpuesto")
print("¡Superposición forzada completada con éxito!")