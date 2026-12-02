---
layout: default
title: Cinemática inversa
nav_order: 5
---

# Cinemática inversa

## Poses de cámara

Las posiciones cartesianas utilizadas por la trayectoria son:

| Punto | x (m) | y (m) | z (m) |
|:--|--:|--:|--:|
| Origen | 0.8825 | -0.2019 | 1.2574 |
| Punto inicial | -0.193008 | -0.783696 | 1.150197 |
| Punto B | 1.1471 | 0.161354 | 0.871922 |
| Toma intermedia | 0.270822 | 0.902174 | 0.747589 |

La cinemática inversa recibe además el tiempo `t` para seleccionar o interpolar la orientación asociada a cada tramo de la toma.

## Orientaciones empleadas

Se utilizaron tres matrices de orientación `[n o a]`:

| Tramo | R_d |
|:--|:--|
| `t < 8` | `[[0,1,0],[-1,0,0],[0,0,1]]` |
| `8 <= t < 14` | `[[0,0,1],[-1,0,0],[0,-1,0]]` |
| `14 <= t < 18` | `[[1,0,0],[0,0,1],[0,-1,0]]` |

Después de `t = 18`, una de las aproximaciones continúa con la orientación del segundo tramo.

## Enfoques implementados

Durante el proyecto se programaron tres aproximaciones distintas a la cinemática inversa.

### 1. Geométrica con candidatos

Esta versión calcula las ocho soluciones analíticas y selecciona aquella que minimiza un costo ponderado respecto a la configuración anterior.

Las características principales son:

- Generación de soluciones para los signos de `q1`, `q5` y `q2/q23`.
- Ajuste de cada articulación a múltiplos de `2*pi` dentro de `[-2*pi, 2*pi]`.
- Pesos de continuidad `[6, 5, 4, 2, 2, 1]`.
- Restricción de la posición del codo: `z_codo >= 0.05 m`.
- Selección de la solución de menor costo si existe una configuración válida.

### 2. Geométrica con condicionales

Esta versión selecciona directamente los signos de las raíces y de `q2` mediante condicionales asociados a intervalos de tiempo. Conserva la configuración previa si no puede calcular una solución finita.

Es una aproximación útil para comparar resultados entre tramos, pero no realiza la búsqueda de las ocho configuraciones ni las restricciones adicionales de la tercera función.

### 3. Geométrica con suavizado

Esta aproximación genera las ocho soluciones y además interpola suavemente las orientaciones durante ventanas de 1.5 segundos:

- `R1` a `R2` alrededor de `t = 8 s`.
- `R2` a `R3` alrededor de `t = 14 s`.
- `R3` a `R2` alrededor de `t = 18 s`.

La interpolación emplea la fórmula quintica de suavizado `10τ³ - 15τ⁴ + 6τ⁵` y una rotación en el eje de `SO(3)`. Además, verifica que `q4` no exceda `150°` y descarta soluciones con el codo por debajo de `0.05 m`.

El método fue creado para mejorar las transiciones entre orientaciones y demostrar la continuidad articular. No sustituyó el trabajo geométrico requerido en la entrega.

## Selección de configuración

Las soluciones se normalizan en cada articulación y se comparan con la configuración anterior mediante:

```matlab
costo = sum(pesos .* ((candidato - qAnterior).^2));
```

Así se favorece el cambio más pequeño entre configuraciones consecutivas. Cuando no existe memoria previa, se añade una preferencia por mantener el codo elevado.

## Validación

- [ ] Comparar las posiciones deseadas con las posiciones obtenidas por cinemática directa.
- [ ] Registrar el vector articular seleccionado en cada tramo.
- [ ] Verificar que no haya saltos entre soluciones consecutivas.
- [ ] Comprobar alcance y colisión dentro de los límites del UR20.
- [ ] Adjuntar capturas de las configuraciones empleadas.
