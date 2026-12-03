---
layout: default
title: Setup de RoboDK
nav_order: 4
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

### Vista interactiva de los modelos

Los siguientes visores muestran los modelos incorporados a la estación. Puedes arrastrar cada nave para cambiar el ángulo de vista y usar la rueda del ratón para acercar o alejar. El destructor imperial se utilizó en dos instancias dentro de la escena.

<div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(min(100%, 22rem), 1fr)); gap: 1.5rem; margin: 1rem 0 2rem;">
  <figure style="margin: 0; min-width: 0;">
    <model-viewer
      src="{{ '/star_wars_imperial_ii_star_destroyer.glb' | relative_url }}"
      alt="Modelo 3D de un destructor imperial"
      camera-controls
      auto-rotate
      loading="lazy"
      shadow-intensity="1"
      environment-image="neutral"
      style="width: 100%; height: 22rem; background: #111722; border: 1px solid rgba(215, 225, 239, .16); border-radius: .5rem;">
      <a href="{{ '/star_wars_imperial_ii_star_destroyer.glb' | relative_url }}">Abrir el modelo 3D del destructor imperial</a>
    </model-viewer>
    <figcaption>Destructor imperial · archivo <code>star_wars_imperial_ii_star_destroyer.glb</code>.</figcaption>
  </figure>
  <figure style="margin: 0; min-width: 0;">
    <model-viewer
      src="{{ '/venator_class_star_destroyer.glb' | relative_url }}"
      alt="Modelo 3D de una nave clase Venator"
      camera-controls
      auto-rotate
      loading="lazy"
      shadow-intensity="1"
      environment-image="neutral"
      style="width: 100%; height: 22rem; background: #111722; border: 1px solid rgba(215, 225, 239, .16); border-radius: .5rem;">
      <a href="{{ '/venator_class_star_destroyer.glb' | relative_url }}">Abrir el modelo 3D de la nave Venator</a>
    </model-viewer>
    <figcaption>Nave clase Venator · archivo <code>venator_class_star_destroyer.glb</code>.</figcaption>
  </figure>
</div>

<script type="module" src="https://ajax.googleapis.com/ajax/libs/model-viewer/4.0.0/model-viewer.min.js"></script>

## Composición y movimiento de la escena

La estación reúne el UR20 con la cámara montada en su herramienta y las tres naves ubicadas en el marco de la escena. Al conectar MATLAB con RoboDK, el programa localiza los objetos por los nombres de la tabla anterior y guarda sus poses absolutas iniciales con `PoseAbs()`. Esas poses sirven como referencia para calcular los desplazamientos durante la toma.

La coreografía utiliza el mismo tiempo `t` que la trayectoria de cámara. En cada intervalo se desplaza una nave mientras las demás conservan la última pose que recibieron:

| Intervalo de `t` | Objeto en movimiento | Desplazamiento aplicado |
|:--|:--|:--|
| `t < 2 s` | Ninguno; se restauran las poses iniciales de las tres naves | 0 mm |
| `2 <= t < 8 s` | Destructor imperial 1 | En dirección `Y+`, hasta `1250 * 16 = 20000 mm` |
| `8 <= t < 14 s` | Venator | En dirección `Y+`, hasta `1000 mm` |
| `14 <= t < 18 s` | Destructor imperial 2 | En dirección `Y-`, hasta `-1000 mm` |
| `t >= 18 s` | Ninguno; no hay una rama de actualización para este intervalo | Las naves mantienen la última pose alcanzada |

El desplazamiento de cada tramo se calcula con una interpolación lineal normalizada `u = (t - inicio) / (fin - inicio)` y se aplica sobre la pose original del objeto:

```matlab
obj.setPoseAbs(transl(0, u * desplazamiento, 0) * poseOriginal);
```

Al usar la pose original como referencia, el desplazamiento depende del tiempo actual y no se acumula entre llamadas. Los desplazamientos están definidos en milímetros; el valor `1250 * 16` del primer destructor equivale a `20000 mm` y conviene contrastarlo con la escala prevista para la estación.

La función `Mover_Destructores_Step` realiza la conexión, conserva las poses de referencia y actualiza cada objeto. El bloque adaptador que la llama desde Simulink y el código completo están descritos en [Integración MATLAB/Simulink]({{ '/03-integracion-simulink/' | relative_url }}). La conexión del robot con MATLAB se explica en [Configuración del UR20]({{ '/01-configuracion-ur20/' | relative_url }}).

<figure class="setup-robodk-figure">
  <img src="{{ '/setup_robodk.png' | relative_url }}" alt="Estación de RoboDK con el UR20 equipado con una cámara Intel RealSense D435 y tres naves" />
  <figcaption>Vista general de la estación y los elementos de la escena en RoboDK.</figcaption>
</figure>

Puedes descargar y abrir en RoboDK la estación utilizada para esta escena:

[Descargar estación de RoboDK `ultima_toma_final.rdk`]({{ '/ultima_toma_final.rdk' | relative_url }})
