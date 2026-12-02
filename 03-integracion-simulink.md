---
layout: default
title: Integración MATLAB/Simulink
nav_order: 4
---

# Integración MATLAB/Simulink

Esta sección reúne las convenciones y funciones que sirven de base para integrar el UR20 con el modelo final de Simulink. El flujo conecta las posiciones y orientaciones deseadas de la cámara con la cinemática inversa, y entrega las juntas calculadas a RoboDK mediante la interfaz MATLAB descrita en [Configuración del UR20]({{ '/01-configuracion-ur20/' | relative_url }}).

## Marcos de referencia y parámetros cinemáticos

Las posiciones cartesianas `(xd, yd, zd)` se interpretan respecto al marco de trabajo utilizado por el bloque de cinemática inversa. La orientación de cámara se representa mediante el vector de la matriz de orientación `[n o a]`, de acuerdo con las tres orientaciones definidas para la toma. Es importante mantener consistentes los marcos de la estación, la base del robot, la herramienta y la cámara al construir las poses objetivo.

El modelo cinemático del UR20 utiliza los siguientes parámetros Denavit–Hartenberg:

| Eslabón | a | d | alpha |
|:--|--:|--:|--:|
| 1 | 0 | 0.2363 m | π/2 |
| 2 | -0.8620 m | 0 | 0 |
| 3 | -0.7287 m | 0 | 0 |
| 4 | 0 | 0.2010 m | π/2 |
| 5 | 0 | 0.1593 m | -π/2 |
| 6 | 0 | 0.1543 m | 0 |

Los parámetros compactos utilizados por las funciones cinemáticas son `a2 = -0.8620`, `a3 = -0.7287`, `d1 = 0.2363`, `d4 = 0.2010`, `d5 = 0.1593` y `d6 = 0.1543`.

## Cinemática directa como validación

La cinemática directa calcula la pose del extremo a partir de las seis juntas. Para obtener la posición se multiplican las matrices homogéneas de cada eslabón y se extrae la última columna de la matriz resultante:

```matlab
CD_UR20 = T01 * T12 * T23 * T34 * T45 * T56;
x = CD_UR20(1,4);
y = CD_UR20(2,4);
z = CD_UR20(3,4);
```

La posición calculada permite contrastar la solución articular de la cinemática inversa con la posición objetivo antes o durante la simulación.

## Conversión y envío de juntas a RoboDK

La cinemática inversa produce el vector de juntas `q` en radianes. Antes de enviarlo con `RoboDK_moveRobot_UR20`, la función `Mover_UR20` convierte cada junta a grados:

```matlab
r1_q1 = rad2deg(q(1));
r1_q2 = rad2deg(q(2));
r1_q3 = rad2deg(q(3));
r1_q4 = rad2deg(q(4));
r1_q5 = rad2deg(q(5));
r1_q6 = rad2deg(q(6));

joints_r1 = [r1_q1 r1_q2 r1_q3 r1_q4 r1_q5 r1_q6];
RoboDK_moveRobot_UR20(joints_r1);
```

La interfaz de RoboDK ejecuta el movimiento articular y permite visualizar la configuración calculada en el gemelo digital. La conexión y el envío de posiciones específicas al UR20 se probaron correctamente.

## Modelos 3D de la escena

Estos son los modelos de las naves que incorporamos a la estación de RoboDK. Puedes arrastrar cada modelo para cambiar el ángulo de vista y usar la rueda del ratón para acercar o alejar. El destructor imperial se utilizó en dos instancias dentro de la escena.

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

## Relación con el modelo final

En la integración, estos elementos forman la cadena entre la trayectoria y el robot:

1. La trayectoria define la posición y orientación deseadas de la cámara.
2. La cinemática inversa calcula las juntas requeridas.
3. La cinemática directa permite validar la posición resultante.
4. Las juntas se convierten a grados y se envían a RoboDK.

El flujo completo de simulación, junto con la sincronización de los objetos de la escena, se describe en [Simulación y resultados]({{ '/05-simulacion-resultados/' | relative_url }}).
