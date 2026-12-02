---
layout: default
title: Setup de RoboDK
nav_order: 3
---

# Setup de RoboDK

Esta guía prepara la estación virtual que utiliza la conexión MATLAB–RoboDK descrita en [Configuración del UR20]({{ '/01-configuracion-ur20/' | relative_url }}). Guarda la estación como un archivo `.rdk` dentro de la carpeta del proyecto para poder reutilizarla.

## Descargar e insertar el gemelo digital del UR20

1. Abre RoboDK y utiliza **File → Open online library** (o **Open online library**, según la versión).
2. Busca **UR20** en la biblioteca de robots de RoboDK y selecciona el modelo de Universal Robots.
3. Descarga o abre el modelo y añádelo a una estación nueva. Si la biblioteca ofrece varios modelos, elige el UR20 estándar y comprueba que tenga seis ejes.
4. Cambia el nombre del elemento del robot a `UR20`. Las funciones de MATLAB buscan ese nombre exacto.
5. Guarda la estación y verifica que el robot se muestre correctamente antes de añadir la escena.

La biblioteca y las opciones de menú pueden variar entre versiones de RoboDK. Si el robot ya está instalado localmente, se puede añadir desde la biblioteca local en vez de volver a descargarlo.

## Añadir la cámara Intel RealSense D435

La cámara del proyecto es una **Intel RealSense D435**. Para representar su montaje, importa un modelo CAD de la cámara si está disponible en los recursos de Intel RealSense; si no, utiliza una geometría simplificada con las dimensiones exteriores como referencia. Una geometría en RoboDK sirve para visualizar el montaje: no simula por sí sola la captura de profundidad ni las imágenes de una RealSense física.

| Especificación de la D435 | Valor de referencia |
|:--|:--|
| Profundidad: resolución máxima | 1280 × 720 |
| Profundidad: frecuencia máxima | Hasta 90 fps |
| Campo de visión de profundidad | 87° × 58° |
| RGB: resolución máxima | 1920 × 1080 |
| RGB: frecuencia máxima | Hasta 30 fps |
| Alcance de profundidad | Aproximadamente 0.2–10 m; depende de la escena y las condiciones de captura |

Los máximos de resolución y frecuencia no necesariamente se alcanzan de forma simultánea; consulta la ficha técnica de la variante exacta antes de usar estos valores para dimensionar una captura real.

### Montaje en RoboDK

1. Importa la geometría de la cámara o crea un modelo visual simplificado.
2. Adjunta el modelo al `Tool` del UR20 (o al marco de herramienta que use la estación).
3. Ajusta la traslación y orientación para que el eje óptico apunte a la escena. Registra el TCP y el marco de cámara utilizados; la cinemática y las poses deben referirse a marcos compatibles.
4. Recorre visualmente la trayectoria y comprueba que la cámara conserve el encuadre y no atraviese el robot ni los objetos.

## Cargar los modelos de la escena

Importa los modelos 3D de las naves mediante la opción de abrir/importar objeto de RoboDK. Los formatos CAD y de malla habituales incluyen STEP, IGES, STL y OBJ. Si un modelo no aparece en la biblioteca de RoboDK, descárgalo desde la fuente de sus recursos y conviértelo a un formato que RoboDK pueda importar.

Después de importar cada archivo:

1. Ajusta la escala y las unidades para que coincidan con la estación; revisa que el tamaño sea razonable respecto al robot.
2. Coloca el modelo y define su pose inicial en el marco de la estación.
3. Renombra cada objeto exactamente como lo esperan las funciones que animan la escena:

| Nombre en RoboDK | Modelo |
|:--|:--|
| `star_wars_imperial_ii_star_destroyer` | Destructor imperial 1 |
| `star_wars_imperial_ii_star_destroyer2` | Destructor imperial 2 |
| `venator_class_star_destroyer` | Destructor clase Venator |

Los nombres distinguen mayúsculas y minúsculas y deben coincidir con los del programa. La coreografía y los desplazamientos de los objetos se detallan en [Escena en RoboDK]({{ '/04-escena-robodk/' | relative_url }}).

## Validación de la estación

- [ ] El robot UR20 está cargado y su elemento se llama `UR20`.
- [ ] La cámara está unida al marco de herramienta correcto, con su orientación y TCP documentados.
- [ ] Los modelos están a escala, tienen poses iniciales y conservan los nombres esperados.
- [ ] La escena está guardada en un archivo `.rdk`.
- [ ] La estación abre sin errores y puede utilizarse desde las funciones de conexión de MATLAB.
