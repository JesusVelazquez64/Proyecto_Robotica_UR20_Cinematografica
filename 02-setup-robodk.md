---
layout: default
title: Setup de RoboDK
nav_order: 3
---

# Setup de RoboDK

Para construir la escena virtual en RoboDK incorporamos el gemelo digital del UR20, la cámara y los modelos de las naves. Esta estación permitió visualizar el montaje cinematográfico y fue la escena utilizada desde MATLAB/Simulink.

## Robot y montaje de la cámara

Utilizamos el modelo de robot [`UR20.robot`]({{ '/UR20.robot' | relative_url }}) incluido en el proyecto y lo agregamos a la estación de RoboDK con el nombre `UR20`, que es el nombre que buscan las funciones de conexión de MATLAB.

Como cámara empleamos una Intel RealSense D435, representada con el modelo CAD [`Intel-RealSense-D435-Camera.sld`]({{ '/Intel-RealSense-D435-Camera.sld' | relative_url }}). La cámara se incorporó como herramienta en el extremo del robot. Al colocarla, ajustamos su posición respecto a la brida para que no quedara incrustada en ella: es necesario dejar el espacio suficiente entre ambos modelos para evitar colisiones y para que el montaje visual sea coherente. También orientamos el eje óptico hacia la escena de las naves.

## Parámetros de la cámara en RoboDK

Configuramos la vista de cámara para obtener el encuadre y la representación deseados durante la simulación:

| Parámetro | Configuración utilizada | Función en la escena |
|:--|:--|:--|
| Longitud focal | 5.00 mm | Define la distancia óptica entre la lente y el sensor y afecta el aumento de la toma. |
| Tamaño de píxel | 2.481 µm | Define la dimensión de cada píxel del sensor virtual para calcular la escala de proyección. |
| Campo de visión (FOV) | 30.00° | Delimita el ángulo de la toma; el ángulo cerrado concentra el encuadre en las naves y evita el aspecto de gran angular. |
| Distancia de trabajo / plano lejano | 40000.0 mm (40 m) | Establece el límite de recorte lejano para que los objetos de la escena sigan visibles hasta esa distancia. |
| Tamaño de sensor fijado | Desactivado; vista de 640 × 480 px | Mantiene desactivada la resolución fija y utiliza una proporción base 4:3 para la vista previa. |
| Vista de perspectiva | Activada | Usa proyección en perspectiva para representar la profundidad de la escena. |
| Tipo de vista | Color | Muestra la salida RGB en lugar de una vista de profundidad o escala de grises. |
| Vista del muelle | Desactivada | Mantiene la visualización de la cámara en una ventana flotante e independiente de la interfaz principal. |
| Parámetros de luz | Desactivados; color por defecto | Deja la iluminación y el fondo bajo la configuración global de la estación. |

Estos valores corresponden a la configuración de visualización utilizada en RoboDK para la simulación; no representan necesariamente los límites físicos de captura de la cámara.

## Modelos de las naves

Incorporamos los modelos 3D disponibles en el proyecto: [`star_wars_imperial_ii_star_destroyer.glb`]({{ '/star_wars_imperial_ii_star_destroyer.glb' | relative_url }}) y [`venator_class_star_destroyer.glb`]({{ '/venator_class_star_destroyer.glb' | relative_url }}). El destructor imperial se agregó como dos instancias para representar las dos naves de ese tipo; el modelo Venator se añadió como una tercera nave. Ajustamos su escala y poses iniciales para componer la escena junto al UR20.

En RoboDK asignamos a los objetos los nombres que utiliza el código para identificarlos y animarlos:

| Nombre del objeto | Modelo utilizado |
|:--|:--|
| `star_wars_imperial_ii_star_destroyer` | Primera instancia del destructor imperial |
| `star_wars_imperial_ii_star_destroyer2` | Segunda instancia del destructor imperial |
| `venator_class_star_destroyer` | Nave clase Venator |

Con el robot, la cámara y las tres naves incorporados quedó formada la estación virtual para la toma. La animación de los objetos y su sincronización con el movimiento de cámara se explican en [Escena en RoboDK]({{ '/04-escena-robodk/' | relative_url }}); la conexión con el robot se describe en [Configuración del UR20]({{ '/01-configuracion-ur20/' | relative_url }}).
