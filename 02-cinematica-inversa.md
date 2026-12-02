---
layout: default
title: Marco teórico
nav_order: 3
---

# Marco teórico

Este capítulo presenta los conceptos necesarios para modelar y mover un manipulador desde MATLAB/Simulink. Se comienza con las relaciones entre eslabones, articulaciones y pose; después se introducen las transformaciones homogéneas y el método Denavit–Hartenberg. Finalmente, se conectan esos fundamentos con la cinemática y las trayectorias utilizadas para la toma con el UR20.

## 1. Definiciones y conceptos fundamentales

Un **manipulador robótico** es una cadena de cuerpos rígidos, llamados **eslabones**, unidos por **articulaciones**. Las articulaciones permiten movimiento relativo entre eslabones; pueden ser revolutas, si giran alrededor de un eje, o prismáticas, si se desplazan a lo largo de un eje.

La **configuración articular** se representa con el vector `q`. En un robot de seis articulaciones revolutas, `q = [q1, q2, q3, q4, q5, q6]` describe los ángulos de las seis juntas. La **pose** de la herramienta combina su posición en el espacio con su orientación.

La **cinemática** relaciona el movimiento y la geometría del robot sin analizar las fuerzas que lo producen. En particular:

- La **cinemática directa** obtiene la pose de la herramienta a partir de `q`.
- La **cinemática inversa** busca una configuración articular `q` que alcance una pose objetivo.
- Una **trayectoria** especifica cómo evoluciona una posición o pose con el tiempo.
- El **espacio articular** describe configuraciones mediante las variables de las juntas; el **espacio cartesiano** describe posiciones y orientaciones en el entorno.

## 2. Espacios de trabajo y grados de libertad

Los **grados de libertad (GDL)** indican cuántas variables independientes se necesitan para determinar la configuración del manipulador. El UR20 utilizado en el proyecto tiene seis articulaciones revolutas y, por tanto, seis GDL. Esto permite controlar la posición y orientación de su herramienta en el espacio, dentro de su alcance y de las restricciones de la configuración.

El **espacio de trabajo alcanzable** reúne los puntos a los que puede llegar algún punto de la herramienta. El espacio de trabajo diestro o dexterous es el subconjunto en el que, además, puede alcanzarse la orientación requerida. Ambos se ven limitados por la geometría del robot, los límites articulares, singularidades, obstáculos y colisiones con el entorno.

Tener seis GDL no garantiza que cualquier pose cartesiana sea alcanzable ni que tenga una única solución. Una misma pose puede corresponder a distintas configuraciones —por ejemplo, distintas posturas de hombro, codo o muñeca—, y cerca de una singularidad algunas direcciones de movimiento se vuelven difíciles o pierden independencia.

## 3. Transformaciones homogéneas y orientación

Para expresar la pose de un marco `{T}` respecto a otro marco `{O}` se utiliza una transformación homogénea:

$$
{}^{O}T_{T} =
\begin{bmatrix}
{}^{O}R_{T} & {}^{O}p_{T} \\
0\ 0\ 0 & 1
\end{bmatrix}
$$

La matriz de rotación `R` describe la orientación y el vector `p` la posición del origen de `{T}` expresada en `{O}`. Un punto homogéneo se transforma mediante:

$$
{}^{O}p = {}^{O}T_{T}\,{}^{T}p
$$

Cuando se concatenan marcos intermedios, sus transformaciones se multiplican en orden. Por ejemplo, `^O T_T = ^O T_1 · ^1 T_2 · ^2 T_T`. La transformación inversa permite expresar la relación en el sentido contrario.

En las funciones del proyecto, la orientación se representa mediante las columnas `[n o a]` de la matriz de rotación. Estas columnas describen los ejes del marco de la herramienta expresados en el marco de referencia seleccionado. Por ello, posición, orientación, base del robot, herramienta y cámara deben usar convenciones de marcos compatibles.

## 4. Metodología y algoritmo de Denavit–Hartenberg (D-H)

El método **Denavit–Hartenberg (D-H)** asigna marcos consecutivos a los eslabones de una cadena abierta y describe la transformación entre ellos con cuatro parámetros geométricos. El procedimiento usual consiste en:

1. Identificar los ejes de las articulaciones consecutivas y asignarles los ejes `z` de los marcos.
2. Elegir el eje `x` sobre la normal común entre los ejes `z` consecutivos; si estos se intersectan, se escoge una dirección perpendicular a ambos.
3. Ubicar el origen del marco en la intersección correspondiente con su eje `z`.
4. Completar el eje `y` con la regla de la mano derecha.
5. Medir los parámetros D-H entre marcos adyacentes y establecer los marcos de base y herramienta.

### Los cuatro parámetros D-H

Para la convención estándar asociada a la matriz que se muestra abajo:

| Parámetro | Significado |
|:--|:--|
| `θᵢ` | Giro alrededor de `zᵢ₋₁` que alinea `xᵢ₋₁` con `xᵢ`. Es variable para una articulación revoluta. |
| `dᵢ` | Desplazamiento a lo largo de `zᵢ₋₁` entre los orígenes definidos por los marcos. Es variable para una articulación prismática. |
| `aᵢ` | Longitud de la normal común entre `zᵢ₋₁` y `zᵢ`, medida sobre `xᵢ`. |
| `αᵢ` | Giro alrededor de `xᵢ` que lleva `zᵢ₋₁` a `zᵢ`. |

### Matriz de transformación D-H

La transformación de un marco al siguiente es:

$$
{}^{i-1}T_i =
\begin{bmatrix}
\cos\theta_i & -\sin\theta_i\cos\alpha_i & \sin\theta_i\sin\alpha_i & a_i\cos\theta_i \\
\sin\theta_i & \cos\theta_i\cos\alpha_i & -\cos\theta_i\sin\alpha_i & a_i\sin\theta_i \\
0 & \sin\alpha_i & \cos\alpha_i & d_i \\
0 & 0 & 0 & 1
\end{bmatrix}
$$

La cinemática directa global se obtiene encadenando las transformaciones de los eslabones hasta la herramienta:

$$
{}^{0}T_{\text{tool}} =
{}^{0}T_1\,{}^{1}T_2\cdots{}^{n-1}T_n\,{}^{n}T_{\text{tool}}
$$

La última transformación representa el desplazamiento fijo entre el último marco del robot y la herramienta, si se define uno.

## 5. Cinemática directa e inversa: UR3/UR3e y Levenberg–Marquardt

En un manipulador como el UR3 o UR3e, la cinemática directa se calcula con el mismo principio de encadenamiento de marcos: dados los parámetros D-H y los ángulos articulares, el producto de las transformaciones determina la pose de la herramienta. Las dimensiones y parámetros deben corresponder al modelo de robot específico; no se deben intercambiar tablas D-H entre modelos.

La cinemática inversa plantea el problema contrario. A partir de una pose objetivo `T_d`, se buscan juntas `q` tales que la cinemática directa `T(q)` reproduzca esa pose. Puede resolverse con expresiones geométricas o analíticas cuando la geometría lo permite, o con métodos numéricos iterativos.

### Levenberg–Marquardt como método numérico

Levenberg–Marquardt (LM) es una alternativa numérica para reducir iterativamente el error entre la pose actual y la pose objetivo. En cada iteración se calcula un vector de error `e` y se usa el Jacobiano `J` para estimar una corrección articular amortiguada:

$$
\Delta q = J^{T}\left(JJ^{T} + \lambda^{2}I\right)^{-1}e,
\qquad
q_{k+1}=q_k+\Delta q
$$

El término de amortiguamiento `λ` regula el paso: ayuda a estabilizar la actualización cerca de singularidades, aunque su elección afecta la rapidez de convergencia. El proceso requiere una configuración inicial, un criterio de convergencia y controles para respetar límites articulares. Para una pose completa, el error debe incluir tanto posición como orientación; la orientación se puede expresar con un error de rotación consistente con el Jacobiano.

LM se presenta aquí como referencia para resolver numéricamente la cinemática inversa de manipuladores de la familia UR, incluidos UR3/UR3e. **No fue el método implementado en este proyecto**: para el UR20 se desarrollaron las alternativas geométricas descritas en [Integración MATLAB/Simulink]({{ '/03-integracion-simulink/' | relative_url }}).

## 6. Generación de trayectorias suaves

La planificación de trayectoria define cómo cambian las referencias con el tiempo. En lugar de ordenar saltos instantáneos entre puntos, se interpola la posición —y, cuando se requiere, la orientación— para limitar cambios bruscos de velocidad y aceleración. Esto reduce vibraciones, esfuerzos mecánicos y errores de seguimiento.

Una interpolación quintica permite especificar posición, velocidad y aceleración al inicio y al final de cada tramo. Para una transición normalizada `u ∈ [0,1]`, una ley de posición habitual es:

$$
s(u)=10u^3-15u^4+6u^5,
\qquad
p(u)=p_0+s(u)(p_f-p_0)
$$

Esta ley comienza y termina con velocidad y aceleración nulas. En el proyecto se aplicaron polinomios de quinto grado a cada coordenada cartesiana entre puntos de paso. En una variante de la cinemática inversa también se interpoló la orientación sobre `SO(3)` para suavizar los giros de cámara. Los puntos, intervalos y código concretos se describen en [Integración MATLAB/Simulink]({{ '/03-integracion-simulink/' | relative_url }}).

## Aplicación al proyecto UR20

### Poses objetivo de la cámara

Las posiciones utilizadas en la toma se expresan en metros respecto al marco de trabajo de la trayectoria:

| Punto | x (m) | y (m) | z (m) |
|:--|--:|--:|--:|
| Origen | 0.8825 | -0.2019 | 1.2574 |
| Punto inicial | -0.193008 | -0.783696 | 1.150197 |
| Punto B | 1.1471 | 0.161354 | 0.871922 |
| Toma intermedia | 0.270822 | 0.902174 | 0.747589 |

La cinemática inversa recibe además el tiempo `t`, que determina la orientación asociada a cada fase:

| Fase | Intervalo | Matriz de orientación `[n o a]` |
|:--|:--|:--|
| `R1` | `t < 8 s` | `[[0,1,0],[-1,0,0],[0,0,1]]` |
| `R2` | `8 <= t < 14 s` y fase final | `[[0,0,1],[-1,0,0],[0,-1,0]]` |
| `R3` | `14 <= t < 18 s` | `[[1,0,0],[0,0,1],[0,-1,0]]` |

### Alternativas geométricas desarrolladas

Para el UR20 se desarrollaron tres variantes de cinemática inversa:

1. **Búsqueda geométrica con candidatos:** genera hasta ocho soluciones analíticas, normaliza las juntas dentro de `[-2π, 2π]`, descarta configuraciones con `z_codo < 0.05 m` y elige una solución que minimiza el cambio respecto a la postura previa usando los pesos `[6, 5, 4, 2, 2, 1]`.
2. **Selección geométrica con condicionales:** fija los signos de las raíces de acuerdo con el intervalo temporal y conserva la configuración anterior si obtiene valores no finitos.
3. **Orientación suavizada:** interpola las rotaciones en ventanas de `1.5 s` y selecciona entre soluciones geométricas con restricciones adicionales, incluido `|q4| <= 150°`. Fue una variante exploratoria con apoyo de IA generativa, presentada como comparación y no como sustituto del método geométrico requerido en la entrega.

Las tres funciones comparten la firma `Inverso(xd, yd, zd, t)`; en Simulink se selecciona una sola para alimentar el movimiento del robot y la validación por cinemática directa. Sus códigos completos y la explicación del flujo están en [Integración MATLAB/Simulink]({{ '/03-integracion-simulink/' | relative_url }}).

### Validación del modelo

- Comparar las posiciones objetivo con las obtenidas por cinemática directa.
- Registrar el vector articular seleccionado en cada tramo.
- Verificar continuidad entre configuraciones consecutivas.
- Comprobar alcance, límites articulares y colisiones en RoboDK.
