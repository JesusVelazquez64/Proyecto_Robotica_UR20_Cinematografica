---
layout: default
title: Trayectorias de cámara
nav_order: 6
---

# Trayectorias de cámara

## Intención cinematográfica

La trayectoria imita el movimiento de una cámara de película espacial. El recorrido presenta un punto de vista inicial, avanza hacia el interior de la escena, mantiene brevemente una composición, cambia la orientación y regresa al origen.

La coreografía busca sincronizar el movimiento del robot con el desplazamiento de tres destructores de *Star Wars* utilizados como elementos visuales.

## Método de planificación

La función principal calcula una posición `(xd, yd, zd)` para cada instante `t`. Cada eje se separa y se aplica un polinomio quintico con condiciones de posición, velocidad y aceleración cero en los extremos.

El polinomio se expresa como:

```text
p(t) = a5 t^5 + a4 t^4 + a3 t^3 + a2 t^2 + a1 t + a0
```

Las condiciones iniciales son `v0 = 0`, `a0 = 0`, `vf = 0` y `acf = 0`. Los coeficientes se obtienen resolviendo el sistema lineal en el intervalo `[to, tf]` con `A \ B`.

## Puntos de paso

| Punto | Coordenadas `(x, y, z)` |
|:--|:--|
| Origen | `(0.8825, -0.2019, 1.2574)` m |
| Punto inicial | `(-0.193008, -0.783696, 1.150197)` m |
| Punto B | `(1.1471, 0.161354, 0.871922)` m |
| Toma intermedia | `(0.270822, 0.902174, 0.747589)` m |

## Secuencia temporal

| Tiempo | Movimiento |
|:--|:--|
| `t < 2 s` | Mantiene el origen |
| `2 <= t < 4 s` | Polinomio quintico del origen al punto inicial |
| `4 <= t < 8 s` | Polinomio quintico del punto inicial al punto B |
| `8 <= t < 10 s` | Mantiene el punto B |
| `10 <= t < 14 s` | Polinomio quintico del punto B a la toma intermedia |
| `14 <= t < 18 s` | Regreso policónico del punto intermedio al origen |
| `t >= 18 s` | Continúa evaluando el polinomio final; conviene limitar su uso al intervalo definido |

La trayectoria combina tramos estacionarios con segmentos quinticos. El intervalo `10 <= t < 14 s` usa el polinomio con intervalo nominal `8 <= t <= 14 s`, por lo que comienza desde el punto B sin volver a calcularlo en el origen temporal.

## Continuidad y encuadre

La cámara cambia de orientación en tres fases:

- `t < 8 s`: orientación inicial.
- `8 <= t < 14 s`: orientación lateral.
- `14 <= t < 18 s`: orientación final.
- `t >= 18 s`: continuidad con la orientación lateral en las funciones que usan orientación fija.

En la aproximación suavizada, las matrices se interpolan durante 1.5 segundos, evitando cambios bruscos en el marco de cámara.

## Validación

- [ ] Evaluar posición y velocidad en los límites de cada segmento.
- [ ] Comprobar continuidad cartesiana entre tramos.
- [ ] Verificar continuidad de las juntas seleccionadas.
- [ ] Comprobar alcance y colisiones en RoboDK.
- [ ] Registrar una vista superior y una vista de cámara de la trayectoria.
