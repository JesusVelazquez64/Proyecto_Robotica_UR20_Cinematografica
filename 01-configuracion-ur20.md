---
layout: default
title: Configuración del UR20
nav_order: 2
---

# Configuración del UR20

## Sistema y conexiones

El proyecto emplea un **UR20** en una estación virtual de RoboDK. MATLAB y Simulink se utilizan para generar las posiciones deseadas, resolver la cinemática inversa y enviar las configuraciones articulares al gemelo digital del robot.

La comunicación probada en clase se realizó mediante los programas:

- `RoboDK_Joints_UR20.m`
- `RoboDK_moveRobot_UR20.m`
- `RoboDK_getRobot_UR20.m`

`RoboDK_getRobot_UR20` obtiene y conserva la referencia al robot `UR20` conectado en RoboDK. `RoboDK_Joints_UR20` consulta sus articulaciones actuales, y `RoboDK_moveRobot_UR20` envía una configuración de seis articulaciones para ejecutar un movimiento articular.

En la estación también se monta una cámara **Intel RealSense D435**, orientada para capturar la mayor parte de los elementos de la escena. Los movimientos se generan en MATLAB/Simulink y se aplican al modelo del UR20 en RoboDK.

| Elemento | Configuración |
|:--|:--|
| Modelo de robot | Universal Robots UR20 |
| Software de simulación | RoboDK |
| Interfaz de control | MATLAB y Simulink |
| Herramienta / cámara | Intel RealSense D435 |
| Marco de la cámara | Marco del TCP/Tool frame configurado en RoboDK |
| Marco de la escena | Marco de estación/base utilizado por la simulación |

## Marcos de referencia

El flujo utiliza las posiciones cartesianas `(xd, yd, zd)` respecto al marco de trabajo empleado por el bloque de cinemática inversa. La orientación de cámara se representa mediante el vector de la matriz de orientación `[n o a]`, de acuerdo con las tres orientaciones definidas a lo largo de la toma.

El modelo cinemático se basa en los siguientes parámetros DH del UR20:

| Eslabón | a | d | alpha |
|:--|--:|--:|--:|
| 1 | 0 | 0.2363 m | π/2 |
| 2 | -0.8620 m | 0 | 0 |
| 3 | -0.7287 m | 0 | 0 |
| 4 | 0 | 0.2010 m | π/2 |
| 5 | 0 | 0.1593 m | -π/2 |
| 6 | 0 | 0.1543 m | 0 |

Los parámetros compactos empleados por las funciones inversas son `a2 = -0.8620`, `a3 = -0.7287`, `d1 = 0.2363`, `d4 = 0.2010`, `d5 = 0.1593` y `d6 = 0.1543`.

## Cinemática directa

Para comprobar las soluciones articulares se construyen las matrices homogéneas `T01` a `T56` con los parámetros DH anteriores. La posición obtenida se extrae de `CD_UR20(1:3,4)`.

```matlab
CD_UR20 = T01 * T12 * T23 * T34 * T45 * T56;
x = CD_UR20(1,4);
y = CD_UR20(2,4);
z = CD_UR20(3,4);
```

La salida corresponde a la posición del extremo calculada a partir del vector de articulaciones recibido por la función de cinemática directa.

## Envío de posiciones a RoboDK

La función `Mover_UR20` convierte las juntas de radianes a grados y las entrega a RoboDK mediante `RoboDK_moveRobot_UR20`:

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

## Comprobaciones

- [ ] Confirmar el modelo y el TCP configurado en RoboDK.
- [ ] Verificar la orientación de montaje de la D435.
- [ ] Comprobar que la cinemática directa reproduce las posiciones objetivo.
- [ ] Guardar una captura de la estación y del encuadre.
