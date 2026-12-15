import numpy as np
from osgeo import gdal
from scipy.ndimage import generic_filter
import os

# --- CONFIGURACIÓN ---
input_path = r"C:/Users/eredm/Desktop/Trabajo/puntacolorada/Raster/Bh/qmed.tif"
output_path = r"C:/Users/eredm/Desktop/Trabajo/puntacolorada/Raster/Bh/cu_esc_bh.tif"
umbral_maximo = 332.0 
# ---------------------

# 1. Cargar Dataset
ds = gdal.Open(input_path)
if ds is None:
    raise FileNotFoundError(f"No se encontró el archivo en: {input_path}")

band = ds.GetRasterBand(1)
data = band.ReadAsArray().astype(np.float32)
nodata = band.GetNoDataValue()

print(f"--- Estadísticas Iniciales ---")
print(f"Máximo detectado: {np.nanmax(data)}")

# 2. Definir filtro robusto
def mean_filter(window):
    # window[4] es el centro en una matriz 3x3 aplanada
    centro = window[4]
    
    # Si el valor es correcto Y no es NoData, lo dejamos igual
    if centro <= umbral_maximo and centro != nodata:
        return centro
    
    # Si es un spike (>332) o NoData, buscamos vecinos válidos
    # Solo tomamos vecinos que cumplan: <= umbral Y != nodata
    validos = window[(window <= umbral_maximo) & (window != nodata)]
    
    if validos.size > 0:
        return np.mean(validos)
    else:
        # Si de plano no hay ningún vecino bueno, devolvemos NoData para no inventar datos
        return nodata if nodata is not None else 0

# 3. Ejecutar proceso
print(f"Filtrando spikes superiores a {umbral_maximo}...")
# El modo 'mirror' ayuda a tratar los bordes del raster
result = generic_filter(data, mean_filter, size=3, mode='mirror')

# 4. Guardar resultado
driver = gdal.GetDriverByName('GTiff')
out_ds = driver.Create(output_path, ds.RasterXSize, ds.RasterYSize, 1, gdal.GDT_Float32)
out_ds.SetProjection(ds.GetProjection())
out_ds.SetGeoTransform(ds.GetGeoTransform())

out_band = out_ds.GetRasterBand(1)
out_band.WriteArray(result)

if nodata is not None:
    out_band.SetNoDataValue(nodata)

# Cerrar archivos de forma segura
out_band.FlushCache()
out_ds = None
ds = None

print(f"--- Proceso Finalizado ---")
print(f"Archivo guardado en: {output_path}")
print(f"Nuevo Máximo: {np.nanmax(result[result != nodata]) if nodata is not None else np.max(result)}")