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

Los puntos usados por la función están expresados en metros:

| Punto | `(x, y, z)` |
|:--|:--|
| Origen | `(0.8825, -0.2019, 1.2574)` |
| Punto inicial | `(-0.193008, -0.783696, 1.150197)` |
| Punto B | `(1.1471, 0.161354, 0.871922)` |
| Toma intermedia | `(0.270822, 0.902174, 0.747589)` |

La secuencia temporal aplicada a esos puntos es:

| Tiempo | Comportamiento |
|:--|:--|
| `t < 2 s` | Mantiene el origen. |
| `2 <= t < 4 s` | Interpola del origen al punto inicial. |
| `4 <= t < 8 s` | Interpola del punto inicial al punto B. |
| `8 <= t < 10 s` | Mantiene el punto B. |
| `10 <= t < 14 s` | Evalúa el tramo quintico definido entre `8` y `14 s`, del punto B a la toma intermedia. |
| `t >= 14 s` | Evalúa el retorno quintico de la toma intermedia al origen, definido entre `14` y `18 s`. |

### Código: `Trayectorias_deseadas`

La función selecciona el tramo según `t` y evalúa cada coordenada con la misma función quintica:

```matlab
function [xd, yd, zd] = Trayectorias_deseadas(t)

origen = [0.8825 -0.2019 1.2574];
punto_inicial = [-0.193008 -0.783696 1.150197];
punto_b = [1.1471 0.161354 0.871922];
punto_toma_intermedia = [0.270822 0.902174 0.747589];

if t < 2
    xd = origen(1);
    yd = origen(2);
    zd = origen(3);
elseif t >= 2 && t < 4
    xd = tray_quintica(t, 2, 4, origen(1), punto_inicial(1));
    yd = tray_quintica(t, 2, 4, origen(2), punto_inicial(2));
    zd = tray_quintica(t, 2, 4, origen(3), punto_inicial(3));
elseif t >= 4 && t < 8
    xd = tray_quintica(t, 4, 8, punto_inicial(1), punto_b(1));
    yd = tray_quintica(t, 4, 8, punto_inicial(2), punto_b(2));
    zd = tray_quintica(t, 4, 8, punto_inicial(3), punto_b(3));
elseif t >= 8 && t < 10
    xd = punto_b(1);
    yd = punto_b(2);
    zd = punto_b(3);
elseif t >= 10 && t < 14
    xd = tray_quintica(t, 8, 14, punto_b(1), punto_toma_intermedia(1));
    yd = tray_quintica(t, 8, 14, punto_b(2), punto_toma_intermedia(2));
    zd = tray_quintica(t, 8, 14, punto_b(3), punto_toma_intermedia(3));
else
    xd = tray_quintica(t, 14, 18, punto_toma_intermedia(1), origen(1));
    yd = tray_quintica(t, 14, 18, punto_toma_intermedia(2), origen(2));
    zd = tray_quintica(t, 14, 18, punto_toma_intermedia(3), origen(3));
end

end
```

### Código: `tray_quintica`

Para cada segmento se calculan los coeficientes del polinomio imponiendo posición, velocidad y aceleración en ambos extremos. En esta trayectoria, las velocidades y aceleraciones de frontera se fijan en cero:

```matlab
function [posicion, velocidad] = tray_quintica(t, to, tf, xo, xf)

vo = 0;
aco = 0;
vf = 0;
acf = 0;

A = [to^5, to^4, to^3, to^2, to, 1;
     5*to^4, 4*to^3, 3*to^2, 2*to, 1, 0;
     20*to^3, 12*to^2, 6*to, 2, 0, 0;
     tf^5, tf^4, tf^3, tf^2, tf, 1;
     5*tf^4, 4*tf^3, 3*tf^2, 2*tf, 1, 0;
     20*tf^3, 12*tf^2, 6*tf, 2, 0, 0];

B = [xo; vo; aco; xf; vf; acf];
X = inv(A) * B;

a5 = X(1);
a4 = X(2);
a3 = X(3);
a2 = X(4);
a1 = X(5);
a0 = X(6);

posicion = a5*t.^5 + a4*t.^4 + a3*t.^3 + a2*t.^2 + a1.*t + a0;
velocidad = a1 + 2*a2*t + 3*a3*t.^2 + 4*a4*t.^3 + 5*a5*t.^4;

end
```

La llamada al tramo entre `8` y `14 s` empieza en `t = 10 s`, aunque el polinomio se define desde `t = 8 s`; por ello, el intervalo de evaluación no cubre el inicio completo de ese polinomio. De igual forma, después de `18 s` el `else` sigue evaluando el polinomio de retorno fuera de su intervalo definido. Estas condiciones se conservan aquí tal como aparecen en la función compartida y deben tenerse en cuenta al interpretar la simulación.

## Alternativas de cinemática inversa

Para obtener `q` desarrollamos tres variantes geométricas en bloques MATLAB Function, usando los parámetros DH del UR20 que se muestran más adelante:

1. **Búsqueda entre candidatos:** calcula hasta ocho configuraciones, descarta las que no cumplen las restricciones articulares o de altura del codo y elige una solución con menor cambio respecto a la postura anterior.
2. **Selección mediante condicionales:** fija una rama de las soluciones geométricas según el intervalo temporal. Es una implementación más directa para comparar la configuración articular entre fases.
3. **Suavizado de orientación:** interpola las rotaciones en ventanas de 1.5 s mediante una interpolación quíntica en `SO(3)` y selecciona una solución que favorece la continuidad y aplica restricciones adicionales. Esta variante tuvo un desarrollo exploratorio con apoyo de IA generativa, por lo que se presenta como comparación y no como método requerido para la entrega.

Las alternativas se probaron como estrategias distintas; en el diagrama se conecta la función elegida a las dos ramas de salida. La lógica y las condiciones de cada variante se explican con más detalle en [Cinemática inversa]({{ '/02-cinematica-inversa/' | relative_url }}).

La primera y la tercera variantes exploran las ocho ramas analíticas y comparan candidatas con la postura previa. La búsqueda usa los pesos `[6, 5, 4, 2, 2, 1]`, limita las articulaciones a valores equivalentes dentro de `[-2π, 2π]` y exige una altura del codo de al menos `0.05 m`; la tercera agrega el límite `|q4| <= 150°`. En la primera versión, si ninguna candidata pasa los filtros, `mejorSolucion` permanece en cero; la tercera versión, en cambio, genera un error si no encuentra solución válida. Antes de tener una postura previa, la primera favorece las configuraciones con el codo más alto mediante el término `-2.0*z_codo` de su costo. La segunda fija los signos de las raíces de `q1` y `q2` mediante condiciones sobre `t`, por lo que sigue una rama determinada en cada fase en vez de comparar todas las candidatas; si el vector resultante no es finito, conserva la configuración anterior.

En las tres funciones, la orientación se expresa con las columnas `[n o a]`. Las dos primeras usan orientaciones por intervalos temporales; la variante suavizada conecta las matrices de orientación con la ley `s = 10τ³ - 15τ⁴ + 6τ⁵` y una interpolación de Rodrigues en `SO(3)`.

Las orientaciones de referencia usadas por los bloques son:

| Fase | Intervalo | Matriz `[n o a]` |
|:--|:--|:--|
| `R1` | `t < 8 s` | `[[0,1,0],[-1,0,0],[0,0,1]]` |
| `R2` | `8 <= t < 14 s` y fase final | `[[0,0,1],[-1,0,0],[0,-1,0]]` |
| `R3` | `14 <= t < 18 s` | `[[1,0,0],[0,0,1],[0,-1,0]]` |

En las versiones de orientación fija, el cambio ocurre al cruzar el límite temporal. La variante suavizada inicia la transición 1.5 s antes de cada cambio (en `t = 8`, `14` y `18 s`) y mezcla las rotaciones en lugar de saltar de una matriz a otra.

### Código: criterios que distinguen las variantes

La inversa geométrica calcula hasta ocho ramas analíticas al combinar las alternativas de hombro, muñeca y codo. La búsqueda de candidatos normaliza las juntas probando desplazamientos de `2π` y conserva representaciones dentro de `[-2π, 2π]`. Cada candidato válido se compara con la postura anterior; los pesos dan mayor importancia a las primeras articulaciones y la restricción de altura descarta configuraciones con el codo demasiado bajo:

```matlab
pesos = [6; 5; 4; 2; 2; 1];
z_min_codo = 0.05;

z_codo = d1 + a2 * sin(candidato(2));
if z_codo < z_min_codo
    continue;
end

costo = sum(pesos .* ((candidato - qAnterior).^2));
```

Cuando la muñeca se acerca a una singularidad (`S5` próximo a cero), las versiones que mantienen memoria reutilizan `q6` de la muestra anterior en vez de calcularlo dividiendo por un valor casi nulo. Si todavía no hay una postura anterior, la inicializan con ceros.

La versión con condicionales escoge los signos de las raíces en función de la fase temporal. El siguiente extracto muestra la selección de ramas para `q1` y `q2`; las demás juntas se calculan a partir de esas raíces y de la orientación:

```matlab
if t < 8
    q1 = atan2(py - ay*d6, px - ax*d6) - atan2(-d4, raiz_q1);
    q2 = atan2(B, A) + atan2(C, raiz_q2);
elseif t >= 8 && t < 14
    q1 = atan2(py - ay*d6, px - ax*d6) - atan2(-d4, -raiz_q1);
    q2 = atan2(B, A) - atan2(C, -raiz_q2);
elseif t >= 14 && t < 18
    q1 = atan2(py - ay*d6, px - ax*d6) - atan2(-d4, -raiz_q1);
    q2 = atan2(B, A) - atan2(C, raiz_q2);
else
    q1 = atan2(py - ay*d6, px - ax*d6) - atan2(-d4, raiz_q1);
    q2 = atan2(B, A) - atan2(C, -raiz_q2);
end
```

En la alternativa suavizada, `τ` se limita al intervalo `[0,1]`, se aplica la curva quíntica y se interpola la rotación relativa usando la fórmula de Rodrigues:

```matlab
tau = max(0.0, min(1.0, tau));
s = 10*tau^3 - 15*tau^4 + 6*tau^5;

R_rel = R_ini' * R_fin;
cos_theta = max(-1.0, min(1.0, (trace(R_rel) - 1.0) / 2.0));
theta = acos(cos_theta);

if theta < 1e-6
    R_d = R_ini;
else
    k = [R_rel(3,2) - R_rel(2,3);
         R_rel(1,3) - R_rel(3,1);
         R_rel(2,1) - R_rel(1,2)] / (2.0 * sin(theta));
    K = [0, -k(3), k(2);
         k(3), 0, -k(1);
         -k(2), k(1), 0];
    R_d = R_ini * (eye(3) + sin(s*theta)*K + (1 - cos(s*theta))*(K*K));
end
```

Tras generar las candidatas, esta alternativa también limita `q4` a ±150° además de comprobar la altura del codo y la continuidad. Si no queda ninguna solución dentro de esas restricciones, la función reporta que no encontró una configuración válida.

Los fragmentos anteriores muestran la diferencia entre las estrategias; el bloque `Inverso` activo entrega un solo vector `q` a las dos ramas de salida del modelo. Los detalles de cada planteamiento y sus orientaciones se organizan también en [Cinemática inversa]({{ '/02-cinematica-inversa/' | relative_url }}).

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
function [x, y, z] = cin_dir(q)

theta1 = q(1);
theta2 = q(2);
theta3 = q(3);
theta4 = q(4);
theta5 = q(5);
theta6 = q(6);

a1 = 0;         d1 = 0.2363;  alpha1 = pi/2;
a2 = -0.8620;   d2 = 0;       alpha2 = 0;
a3 = -0.7287;   d3 = 0;       alpha3 = 0;
a4 = 0;         d4 = 0.2010;  alpha4 = pi/2;
a5 = 0;         d5 = 0.1593;  alpha5 = -pi/2;
a6 = 0;         d6 = 0.1543;  alpha6 = 0;

T01 = [cos(theta1), -sin(theta1)*cos(alpha1),  sin(theta1)*sin(alpha1), a1*cos(theta1);
       sin(theta1),  cos(theta1)*cos(alpha1), -cos(theta1)*sin(alpha1), a1*sin(theta1);
       0,            sin(alpha1),              cos(alpha1),             d1;
       0,            0,                        0,                       1];

T12 = [cos(theta2), -sin(theta2)*cos(alpha2),  sin(theta2)*sin(alpha2), a2*cos(theta2);
       sin(theta2),  cos(theta2)*cos(alpha2), -cos(theta2)*sin(alpha2), a2*sin(theta2);
       0,            sin(alpha2),              cos(alpha2),             d2;
       0,            0,                        0,                       1];

T23 = [cos(theta3), -sin(theta3)*cos(alpha3),  sin(theta3)*sin(alpha3), a3*cos(theta3);
       sin(theta3),  cos(theta3)*cos(alpha3), -cos(theta3)*sin(alpha3), a3*sin(theta3);
       0,            sin(alpha3),              cos(alpha3),             d3;
       0,            0,                        0,                       1];

T34 = [cos(theta4), -sin(theta4)*cos(alpha4),  sin(theta4)*sin(alpha4), a4*cos(theta4);
       sin(theta4),  cos(theta4)*cos(alpha4), -cos(theta4)*sin(alpha4), a4*sin(theta4);
       0,            sin(alpha4),              cos(alpha4),             d4;
       0,            0,                        0,                       1];

T45 = [cos(theta5), -sin(theta5)*cos(alpha5),  sin(theta5)*sin(alpha5), a5*cos(theta5);
       sin(theta5),  cos(theta5)*cos(alpha5), -cos(theta5)*sin(alpha5), a5*sin(theta5);
       0,            sin(alpha5),              cos(alpha5),             d5;
       0,            0,                        0,                       1];

T56 = [cos(theta6), -sin(theta6)*cos(alpha6),  sin(theta6)*sin(alpha6), a6*cos(theta6);
       sin(theta6),  cos(theta6)*cos(alpha6), -cos(theta6)*sin(alpha6), a6*sin(theta6);
       0,            sin(alpha6),              cos(alpha6),             d6;
       0,            0,                        0,                       1];

CD_UR20 = T01 * T12 * T23 * T34 * T45 * T56;
x = CD_UR20(1,4);
y = CD_UR20(2,4);
z = CD_UR20(3,4);

end
```

La posición `(x, y, z)` calculada permite contrastar la solución articular de la cinemática inversa con `(xd, yd, zd)` durante la simulación.

## Conversión y envío de juntas a RoboDK

La cinemática inversa produce el vector de juntas `q` en radianes. En el bloque `Mover_UR20`, las juntas se convierten a grados —unidad que utiliza RoboDK para `MoveJ`— y se llama a `RoboDK_moveRobot_UR20` mediante `coder.extrinsic`. El comentario del bloque indica que el robot debe iniciar en `Home`:

```matlab
function q_robot1 = Mover_UR20(q)

r1_th1 = q(1);
r1_th2 = q(2);
r1_th3 = q(3);
r1_th4 = q(4);
r1_th5 = q(5);
r1_th6 = q(6);

r1_q1 = rad2deg(r1_th1);
r1_q2 = rad2deg(r1_th2);
r1_q3 = rad2deg(r1_th3);
r1_q4 = rad2deg(r1_th4);
r1_q5 = rad2deg(r1_th5);
r1_q6 = rad2deg(r1_th6);

joints_r1 = [r1_q1, r1_q2, r1_q3, r1_q4, r1_q5, r1_q6];

coder.extrinsic('RoboDK_moveRobot_UR20');
RoboDK_moveRobot_UR20(joints_r1);
q_robot1 = joints_r1;

end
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

La composición y la coreografía de la estación se describen en [Setup de RoboDK]({{ '/02-setup-robodk/' | relative_url }}). El flujo general de simulación y sus resultados se presentan en [Simulación y resultados]({{ '/05-simulacion-resultados/' | relative_url }}).
