from qgis.core import QgsProject, QgsRasterLayer
from qgis.analysis import QgsRasterCalculator, QgsRasterCalculatorEntry

# --- CONFIGURACIÓN DE RUTAS ---
ruta_ppi = 'C:/Users/eredm/Desktop/Trabajo/puntacolorada/Raster/Bh/Pp.tif'
ruta_cni = 'C:/Users/eredm/Desktop/Trabajo/puntacolorada/Raster/Bh/cn.tif'
ruta_salida = 'C:/Users/eredm/Desktop/Trabajo/puntacolorada/Raster/Bh/cu_esc_bh.tif'

# 1. Cargar las capas
lyr_ppi = QgsRasterLayer(ruta_ppi, 'Pp_calculo')
lyr_cni = QgsRasterLayer(ruta_cni, 'cn_calculo')

if not lyr_ppi.isValid() or not lyr_cni.isValid():
    raise Exception("No se pudieron cargar las capas. Verifica las rutas.")

# 2. Configurar entradas
entries = []
for lyr, ref in [(lyr_ppi, 'ppi@1'), (lyr_cni, 'cni@1')]:
    e = QgsRasterCalculatorEntry()
    e.ref = ref
    e.raster = lyr
    e.bandNumber = 1
    entries.append(e)

# 3. Definir la fórmula con la nueva condición
s_expr = "(25400 / cni@1 - 254)"
ia_expr = f"(0.2 * {s_expr})"

# LÓGICA:
# (ppi@1 > ia) * (Formula SCS)  <-- Si es mayor, calcula Q
# +
# (ppi@1 <= ia) * (ppi@1)       <-- Si es menor o igual, Q = P
formula = (
    f"( (ppi@1 > {ia_expr}) * ( (ppi@1 - {ia_expr}) * (ppi@1 - {ia_expr}) ) / ( ppi@1 + 0.8 * {s_expr} ) )"
    " + "
    f"( (ppi@1 <= {ia_expr}) * ppi@1 )"
)

# 4. Ejecutar el cálculo
calc = QgsRasterCalculator(
    formula, 
    ruta_salida, 
    'GTiff', 
    lyr_ppi.extent(), 
    lyr_ppi.width(), 
    lyr_ppi.height(), 
    entries
)

if calc.processCalculation() == QgsRasterCalculator.Success:
    print("Cálculo finalizado.")
    print(f"Lógica aplicada: Si P <= Ia, Q = P. Si P > Ia, Q = SCS.")
    iface.addRasterLayer(ruta_salida, "Escorrentía Q (Condicional)")
else:
    print("Error en el cálculo. Revisa la consola de log.")