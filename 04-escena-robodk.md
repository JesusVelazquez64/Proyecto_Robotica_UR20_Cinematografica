---
layout: default
title: Escena en RoboDK
nav_order: 7
---

# Escena en RoboDK

## Estación virtual

La estación combina el UR20, la herramienta de cámara, la escena de las naves y los marcos de referencia necesarios para mover los elementos. La simulación se controla desde MATLAB/Simulink y las posiciones finales se transfieren al gemelo digital mediante las funciones de RoboDK.

## Modelos utilizados

| Objeto en RoboDK | Uso |
|:--|:--|
| `star_wars_imperial_ii_star_destroyer` | Destructor imperial 1 |
| `star_wars_imperial_ii_star_destroyer2` | Destructor imperial 2 |
| `venator_class_star_destroyer` | Destructores clase Venator |

Las poses iniciales se obtienen una vez al conectar con RoboDK y se guardan con `PoseAbs()`.

## Coreografía de las naves

El movimiento está sincronizado con el mismo tiempo `t` empleado en la trayectoria de la cámara:

| Intervalo | Objeto | Movimiento |
|:--|:--|:--|
| `t < 2 s` | Tres naves | Poses originales |
| `2 <= t < 8 s` | Destructor 1 | Desplazamiento positivo en Y |
| `8 <= t < 14 s` | Venator | Desplazamiento positivo en Y |
| `14 <= t < 18 s` | Destructor 2 | Desplazamiento negativo en Y |

Los desplazamientos se calculan mediante una interpolación lineal normalizada `u = (t - inicio) / (fin - inicio)` y se aplican como una transformación adicional respecto a la pose original:

```matlab
obj.setPoseAbs(transl(0, u * desplazamiento, 0) * poseOriginal);
```

Los valores definidos en el programa son:

- Destructor 1: `desp_max_1 = 1250 * 16` mm.
- Venator: `desp_max_3 = 1000` mm.
- Destructor 2: `desp_max_2 = -1000` mm.

El valor `1250 * 16` equivale a `20000 mm` en el código. Debe verificarse si se pretendía expresar otra unidad o si el multiplicador corresponde a una escala específica de la estación.

## Montaje de cámara

Se empleó una Intel RealSense D435 para montar la cámara en el extremo del UR20. La configuración buscó que el campo de visión incluyera la mayor cantidad posible de naves y conservara los elementos principales durante los cambios de orientación.

## Integración con MATLAB

La función `Mover_Destructores_Simulink(t)` declara `Mover_Destructores_Step(t)` como externa para generar código, y permite invocar desde el modelo de Simulink la actualización de las poses de los objetos.

```matlab
function Mover_Destructores_Simulink(t)
%#codegen
coder.extrinsic('Mover_Destructores_Step');
Mover_Destructores_Step(t);
end
```

## Preparación de la simulación

- [ ] Guardar la estación de RoboDK del proyecto.
- [ ] Validar los nombres exactos de los tres objetos.
- [ ] Confirmar si los desplazamientos están expresados en milímetros.
- [ ] Comprobar la visibilidad de la cámara durante toda la secuencia.
- [ ] Revisar colisiones y alcance antes de generar la captura.
- [ ] Añadir imágenes de la estación y de la trayectoria validada.
