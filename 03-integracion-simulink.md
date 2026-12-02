---
layout: default
title: Integración MATLAB/Simulink
nav_order: 4
---

# Integración MATLAB/Simulink

Para integrar el UR20 con RoboDK partimos de una plantilla de Simulink proporcionada por el docente y la organizamos como un flujo de planificación, cálculo cinemático, movimiento y comprobación. El tiempo de simulación `t` coordina las etapas: determina la posición y orientación deseadas de la cámara, se usa en el cálculo de las juntas y también permite sincronizar el movimiento de los elementos de la escena.

## Estructura del modelo de Simulink

El diagrama se organizó alrededor de tres bloques funcionales:

| Bloque o función | Entrada | Salida y función |
|:--|:--|:--|
| `Trayectorias_deseadas` | Tiempo `t` | Posición objetivo `(xd, yd, zd)` de la cámara. |
| `Inverso` | `(xd, yd, zd, t)` | Vector articular `q` de seis juntas, en radianes. |
| `Mover_UR20` y `cin_dir` | El mismo vector `q` | Envío de las juntas a RoboDK y cálculo de la posición cartesiana para validación, respectivamente. |

Así, la salida de la cinemática inversa se ramifica: una rama mueve el gemelo digital y otra reconstruye la posición del extremo con cinemática directa. El diagrama permite observar simultáneamente el movimiento y la correspondencia entre la posición deseada y la calculada. La interfaz MATLAB–RoboDK utilizada por el bloque de movimiento se describe en [Configuración del UR20]({{ '/01-configuracion-ur20/' | relative_url }}).

## Planificación de la trayectoria

En `Trayectorias_deseadas(t)` combinamos puntos clave de encuadre definidos heurísticamente con segmentos interpolados mediante polinomios de quinto grado. El mismo cálculo se aplica por separado a los ejes `x`, `y` y `z`; los segmentos están construidos para llegar a sus extremos con velocidad y aceleración nulas. Durante algunos intervalos el robot mantiene una posición, y en otros se desplaza entre los puntos de la toma.

La función entrega `(xd, yd, zd)` y la orientación se determina a partir del tiempo `t` en la función inversa. De este modo, posición y orientación siguen las fases de la toma. Los puntos, intervalos y matrices de orientación de la trayectoria están documentados en [Trayectorias de cámara]({{ '/03-trayectorias/' | relative_url }}) y [Cinemática inversa]({{ '/02-cinematica-inversa/' | relative_url }}).

## Alternativas de cinemática inversa

Para obtener `q` desarrollamos tres variantes geométricas en bloques MATLAB Function, usando los parámetros DH del UR20 que se muestran más adelante:

1. **Búsqueda entre candidatos:** calcula hasta ocho configuraciones, descarta las que no cumplen las restricciones articulares o de altura del codo y elige una solución con menor cambio respecto a la postura anterior.
2. **Selección mediante condicionales:** fija una rama de las soluciones geométricas según el intervalo temporal. Es una implementación más directa para comparar la configuración articular entre fases.
3. **Suavizado de orientación:** interpola las rotaciones en ventanas de 1.5 s mediante una interpolación quíntica en `SO(3)` y selecciona una solución que favorece la continuidad y aplica restricciones adicionales. Esta variante tuvo un desarrollo exploratorio con apoyo de IA generativa, por lo que se presenta como comparación y no como método requerido para la entrega.

Las alternativas se probaron como estrategias distintas; en el diagrama se conecta la función elegida a las dos ramas de salida. La lógica y las condiciones de cada variante se explican con más detalle en [Cinemática inversa]({{ '/02-cinematica-inversa/' | relative_url }}).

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

El bloque `cin_dir` recibe el vector `q` en radianes y calcula la pose del extremo mediante las matrices homogéneas de Denavit–Hartenberg. Para contrastar la posición resultante con la trayectoria deseada, se extrae la columna de traslación:

```matlab
CD_UR20 = T01 * T12 * T23 * T34 * T45 * T56;
x = CD_UR20(1,4);
y = CD_UR20(2,4);
z = CD_UR20(3,4);
```

La posición `(x, y, z)` calculada permite contrastar la solución articular de la cinemática inversa con `(xd, yd, zd)` durante la simulación.

## Conversión y envío de juntas a RoboDK

La cinemática inversa produce el vector de juntas `q` en radianes. En el bloque `Mover_UR20`, las juntas se convierten a grados —unidad que utiliza RoboDK para `MoveJ`— y se llama a `RoboDK_moveRobot_UR20` mediante `coder.extrinsic`:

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

## Movimiento de las naves desde Simulink

Además de mover el UR20, el modelo final actualiza las poses de las naves usando el mismo tiempo de simulación `t`. Para ello, un bloque MATLAB Function invoca `Mover_Destructores_Step` como función externa:

```matlab
function Mover_Destructores_Simulink(t)
%#codegen
coder.extrinsic('Mover_Destructores_Step');
Mover_Destructores_Step(t);
end
```

La función inicializa la conexión con RoboDK una sola vez, busca los tres objetos por sus nombres exactos y guarda sus poses absolutas originales. En cada intervalo mueve una nave con una interpolación lineal normalizada `u`, aplicando la traslación a partir de su pose inicial. Así el desplazamiento depende del tiempo y no se acumula de una llamada a la siguiente.

La secuencia y las distancias definidas en el código son:

| Intervalo de `t` | Objeto que se mueve | Desplazamiento máximo en Y |
|:--|:--|--:|
| `t < 2 s` | Los tres mantienen/restauran su pose original | 0 mm |
| `2 <= t < 8 s` | Destructor imperial 1 | `1250 * 16 = 20000 mm` |
| `8 <= t < 14 s` | Venator | `1000 mm` |
| `14 <= t < 18 s` | Destructor imperial 2 | `-1000 mm` |

En cada tramo solo se actualiza explícitamente la nave correspondiente; las otras conservan su última pose. Para `t >= 18 s` la función no define otra actualización, por lo que las naves permanecen en la última pose alcanzada. El desplazamiento de `20000 mm` del primer destructor es el valor literal del programa y debe contrastarse con la escala prevista para la estación.

La implementación utilizada es:

```matlab
function Mover_Destructores_Step(t)

persistent RDK obj1 obj2 obj3
persistent poseOriginal1 poseOriginal2 poseOriginal3

%% 1. CONEXION Y POSICIONES INICIALES (Solo una vez)
if isempty(RDK)
    RDK = Robolink();

    obj1 = RDK.Item('star_wars_imperial_ii_star_destroyer', 5);
    obj2 = RDK.Item('star_wars_imperial_ii_star_destroyer2', 5);
    obj3 = RDK.Item('venator_class_star_destroyer', 5);

    if ~obj1.Valid() || ~obj2.Valid() || ~obj3.Valid()
        error('No se encontro alguna de las 3 naves en la estacion de RoboDK.');
    end

    poseOriginal1 = obj1.PoseAbs();
    poseOriginal2 = obj2.PoseAbs();
    poseOriginal3 = obj3.PoseAbs();

    disp('Naves conectadas y poses originales guardadas.');
end

%% 2. DISTANCIAS DE DESPLAZAMIENTO (en mm)
desp_max_1 = 1250 * 16;   % Destructor 1 (Y+)
desp_max_3 = 1000;        % Venator (Y+)
desp_max_2 = -1000;       % Destructor 2 (Y-)

%% 3. COREOGRAFIA SINCRONIZADA CON t (Secuencia 1 -> 3 -> 2)
if t < 2
    obj1.setPoseAbs(poseOriginal1);
    obj2.setPoseAbs(poseOriginal2);
    obj3.setPoseAbs(poseOriginal3);

elseif t >= 2 && t < 8
    % SECUENCIA 1: Destructor Imperial 1 avanza en Y+
    u = (t - 2) / (8 - 2);
    obj1.setPoseAbs(transl(0, u * desp_max_1, 0) * poseOriginal1);

elseif t >= 8 && t < 14
    % SECUENCIA 3: Venator avanza en Y+
    u = (t - 8) / (14 - 8);
    obj3.setPoseAbs(transl(0, u * desp_max_3, 0) * poseOriginal3);

elseif t >= 14 && t < 18
    % SECUENCIA 2: Destructor Imperial 2 avanza en Y-
    u = (t - 14) / (18 - 14);
    obj2.setPoseAbs(transl(0, u * desp_max_2, 0) * poseOriginal2);
end

end
```

## Flujo integrado

En conjunto, la ejecución de cada instante sigue esta secuencia:

1. `t` determina la posición deseada y la fase de orientación de la cámara.
2. La cinemática inversa calcula `q` a partir de la pose objetivo.
3. `Mover_UR20` convierte `q` a grados y envía el movimiento articular a RoboDK.
4. `cin_dir` usa el mismo `q` para calcular `(x, y, z)` y contrastarlo con `(xd, yd, zd)`.
5. Un bloque separado pasa `t` a `Mover_Destructores_Simulink`, que actualiza las poses de las naves en RoboDK.

La coreografía también se describe en [Escena en RoboDK]({{ '/04-escena-robodk/' | relative_url }}). El flujo general de simulación y sus resultados se presentan en [Simulación y resultados]({{ '/05-simulacion-resultados/' | relative_url }}).
