from qgis import processing
from qgis.core import QgsVectorLayer, QgsRectangle

# 1. Configuración de rutas
input_path = r'C:/Users/eredm/Desktop/CaboReal26/CaboReal/vector26/desmonte26.shp'
output_path = r'C:/Users/eredm/Desktop/CaboReal26/CaboReal/vector26/desmonte26_raster_fijo.tif'

# 2. Definición de la extensión exacta (xmin, ymin, xmax, ymax)
# Basado en tus datos: 625433.99, 2541302.20 : 628703.07, 2545770.03
ext = QgsRectangle(625433.99, 2541302.20, 628703.07, 2545770.03)

# 3. Parámetros de rasterización
# Usamos UNITS: 0 para indicar que definiremos el ancho y alto en PIXELES
params = {
    'INPUT': input_path,
    'FIELD': 'LS',         # Cambia 'VALOR' por el nombre real de tu columna
    'UNITS': 0,               # 0 = Píxeles
    'WIDTH': 327,             # Ancho exacto
    'HEIGHT': 447,            # Alto exacto
    'EXTENT': ext,
    'NODATA': -9999,          # El "vacío" será NA, permitiendo que el 0 sea valor real
    'DATA_TYPE': 5,           # Float32
    'INIT': None,             # No inicializar con valor (para que respete el NODATA)
    'OUTPUT': output_path
}

# 4. Ejecución
try:
    # Verificamos si la capa carga antes de procesar
    v_layer = QgsVectorLayer(input_path, "capa_temp", "ogr")
    if not v_layer.isValid():
        raise Exception("No se pudo cargar el archivo .shp")

    processing.run("gdal:rasterize", params)
    
    # Cargar al mapa para verificar
    iface.addRasterLayer(output_path, "Desmonte Raster Final")
    print("Rasterización completada con dimensiones 327x447.")
    
except Exception as e:
    print(f"Error: {e}")