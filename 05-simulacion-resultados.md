---
layout: default
title: Simulación y resultados
nav_order: 8
---

# Simulación y resultados

## Flujo de simulación

El flujo general utilizado en MATLAB/Simulink fue:

1. Generar `(xd, yd, zd)` desde la función de trayectorias.
2. Resolver la cinemática inversa para obtener un vector de seis articulaciones.
3. Convertir las juntas de radianes a grados.
4. Enviar las juntas a RoboDK mediante `RoboDK_moveRobot_UR20`.
5. Actualizar las posiciones de las naves desde el tiempo de simulación.
6. Evaluar la posición obtenida mediante cinemática directa.
7. Capturar o grabar el movimiento desde la cámara configurada.

Durante las pruebas se realizó el movimiento combinado de cámara y objetos en el gemelo digital. Los nombres de los modelos y las posiciones se encuentran definidos dentro de la función `Mover_Destructores_Step`.

## Comparación de enfoques inversos

Se evaluaron tres aproximaciones a la cinemática inversa:

| Método | Ventaja observada | Consideración |
|:--|:--|:--|
| Geométrica con candidatos | Evalúa todas las soluciones y penaliza cambios articulares | Debe validar alcance y selección continua |
| Geométrica con condicionales | Implementación directa por intervalos | Cambios bruscos posibles entre tramas |
| Geométrica con suavizado | Transiciones más suaves al cambiar orientación | Utiliza IA generativa en su desarrollo y no corresponde al trabajo inverso exigido en la entrega |

La variante con suavizado fue utilizada como comparación y demostración de continuidad; la entrega académica documentó métodos realizados sin IA generativa.

## Pruebas recomendadas

- Comparar las posiciones objetivo con las obtenidas por cinemática directa.
- Medir cambios máximos por intervalo entre las seis juntas.
- Registrar la configuración seleccionada en los tiempos `2`, `4`, `8`, `10`, `14` y `18 s`.
- Comprobar si la cámara mantiene visible la mayor parte de la escena.
- Revisar si existe colisión al realizar los cambios de orientación.
- Comparar el movimiento real con el storyboard planeado.

## Ajustes pendientes de validar

- Verificar el desplazamiento `1250 * 16` aplicado al primer destructor.
- Confirmar el TCP de cámara y la orientación utilizada en la escena.
- Verificar la continuidad entre el punto B y el punto intermedio.
- Revisar el comportamiento después de `t = 18 s` en la función principal.
- Incorporar resultados numéricos de cada solución articular.

## Conclusiones

El proyecto integra cinemática directa, cinemática inversa, planificación quintica y control de posiciones en RoboDK dentro de una aplicación inspirada en tomas espaciales de cine. La contribución principal es el control sincronizado de una trayectoria de cámara y el movimiento de los elementos de la escena.

Las conclusiones finales deben incorporar las métricas obtenidas durante la ejecución real: error cartesiano, continuidad articular, alcance, colisiones y calidad del encuadre.

## Material de entrega

- [ ] Video o secuencia final de la simulación.
- [ ] Capturas del UR20 y de la estación de RoboDK.
- [ ] Capturas de los puntos principales de la trayectoria.
- [ ] Archivo o enlace a la estación de RoboDK.
- [ ] Modelo de Simulink y funciones MATLAB utilizadas.
- [ ] Registro de resultados y configuraciones articulares.
