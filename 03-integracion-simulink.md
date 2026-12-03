---
layout: default
title: Integración MATLAB/Simulink
nav_order: 5
---

# Integración MATLAB/Simulink

Para integrar el UR20 con RoboDK partimos de una plantilla de Simulink proporcionada por el docente y la organizamos como un flujo de planificación, cálculo cinemático, movimiento y comprobación. El tiempo de simulación `t` coordina las etapas: determina la posición y orientación deseadas de la cámara, se usa en el cálculo de las juntas y también permite sincronizar el movimiento de los elementos de la escena.

## Estructura del modelo de Simulink

El modelo se entiende mejor como un flujo de señales: el tiempo `t` alimenta la trayectoria y la cinemática inversa; el vector articular `q` se divide entre el movimiento del robot y la validación cartesiana. En paralelo, ese mismo tiempo sincroniza el movimiento de las naves.

<figure class="simulink-flow">
  <svg viewBox="0 0 1120 510" role="img" aria-labelledby="simulink-flow-title simulink-flow-description">
    <title id="simulink-flow-title">Flujo de integración entre Simulink y RoboDK</title>
    <desc id="simulink-flow-description">El tiempo alimenta la trayectoria y la cinemática inversa. El vector q se divide entre el movimiento del UR20 y la cinemática directa. En paralelo, el tiempo controla el movimiento de las naves en RoboDK.</desc>
    <defs>
            <marker id="simulink-arrow" class="simulink-flow__arrow" markerWidth="10" markerHeight="8" refX="9" refY="4" orient="auto">
        <path d="M0,0 L10,4 L0,8 Z" />
      </marker>
            <marker id="simulink-arrow-parallel" class="simulink-flow__arrow--parallel" markerWidth="10" markerHeight="8" refX="9" refY="4" orient="auto">
                <path d="M0,0 L10,4 L0,8 Z" />
            </marker>
            <pattern id="simulink-grid" width="28" height="28" patternUnits="userSpaceOnUse">
                <path d="M28 0H0V28" fill="none" />
            </pattern>
            <filter id="simulink-shadow" x="-20%" y="-20%" width="140%" height="150%">
                <feDropShadow dx="0" dy="5" stdDeviation="5" flood-color="#000000" flood-opacity=".28" />
            </filter>
    </defs>
        <rect class="simulink-flow__backdrop" x="0" y="0" width="1120" height="480" rx="16" />
        <rect class="simulink-flow__grid" x="0" y="0" width="1120" height="480" rx="16" />
    <g class="simulink-flow__connectors">
      <path d="M130 112 H170" />
      <path d="M330 112 H370" />
      <path d="M560 112 H610" />
      <path d="M610 112 V75 H660" />
      <path d="M610 112 V190 H660" />
      <path d="M825 75 H875" />
      <path d="M825 190 H875" />
        </g>
        <g class="simulink-flow__connectors simulink-flow__connectors--parallel">
            <path marker-end="url(#simulink-arrow-parallel)" d="M80 150 V350 H170" />
            <path marker-end="url(#simulink-arrow-parallel)" d="M330 390 H370" />
            <path marker-end="url(#simulink-arrow-parallel)" d="M560 390 H600" />
    </g>
    <g class="simulink-flow__nodes">
            <rect class="simulink-flow__node--time" x="20" y="78" width="110" height="68" rx="12" />
      <text x="75" y="108" text-anchor="middle"><tspan x="75">Tiempo</tspan><tspan x="75" dy="21">t</tspan></text>

    <rect class="simulink-flow__node--planning" x="170" y="70" width="160" height="84" rx="12" />
      <text x="250" y="103" text-anchor="middle"><tspan x="250">Trayectorias</tspan><tspan x="250" dy="22">xd, yd, zd</tspan></text>

    <rect class="simulink-flow__node--compute" x="370" y="70" width="190" height="84" rx="12" />
      <text x="465" y="102" text-anchor="middle"><tspan x="465">Cinemática inversa</tspan><tspan x="465" dy="22">orientación + posición</tspan></text>

    <rect class="simulink-flow__node--execute" x="660" y="42" width="165" height="66" rx="12" />
      <text x="742" y="70" text-anchor="middle"><tspan x="742">Mover_UR20</tspan><tspan x="742" dy="20">q → grados</tspan></text>

    <rect class="simulink-flow__node--robot" x="875" y="42" width="205" height="66" rx="12" />
      <text x="977" y="70" text-anchor="middle"><tspan x="977">RoboDK</tspan><tspan x="977" dy="20">gemelo UR20</tspan></text>

    <rect class="simulink-flow__node--compute" x="660" y="157" width="165" height="66" rx="12" />
      <text x="742" y="185" text-anchor="middle"><tspan x="742">cin_dir</tspan><tspan x="742" dy="20">q → x, y, z</tspan></text>

    <rect class="simulink-flow__node--validation" x="875" y="157" width="205" height="66" rx="12" />
      <text x="977" y="185" text-anchor="middle"><tspan x="977">Validación</tspan><tspan x="977" dy="20">(x, y, z) vs. objetivo</tspan></text>

      <text class="simulink-flow__branch-label" x="20" y="322">Rama paralela sincronizada con t</text>

    <rect class="simulink-flow__node--parallel" x="170" y="350" width="160" height="80" rx="12" />
      <text x="250" y="380" text-anchor="middle"><tspan x="250">Mover_Destructores</tspan><tspan x="250" dy="22">Simulink</tspan></text>

    <rect class="simulink-flow__node--parallel" x="370" y="350" width="190" height="80" rx="12" />
      <text x="465" y="380" text-anchor="middle"><tspan x="465">Mover_Destructores</tspan><tspan x="465" dy="22">Step(t)</tspan></text>

    <rect class="simulink-flow__node--parallel" x="600" y="350" width="205" height="80" rx="12" />
      <text x="702" y="380" text-anchor="middle"><tspan x="702">RoboDK</tspan><tspan x="702" dy="22">tres naves de la escena</tspan></text>
    </g>
    <g class="simulink-flow__signal-labels">
      <text x="345" y="101">xd, yd, zd, t</text>
      <text x="575" y="101">q</text>
    </g>
  </svg>
  <figcaption>Flujo de señales y ramas paralelas del modelo de Simulink.</figcaption>
</figure>

La rama superior convierte la trayectoria cartesiana en juntas y las envía al gemelo digital, mientras calcula en paralelo la posición directa para contrastarla con el objetivo. La rama inferior usa `t` para actualizar la coreografía de la escena. La conexión MATLAB–RoboDK utilizada por el robot se describe en [Configuración del UR20]({{ '/01-configuracion-ur20/' | relative_url }}).

### Modelo del proyecto para cinemática inversa del UR20

El modelo principal del proyecto está guardado como `Cntr_Cin_UR3_RoboDk2_Inversa_labuena.slx`. Aunque el nombre conserva la referencia a UR3, el modelo resuelve la cinemática inversa para el UR20 e incluye variantes de cinemática inversa geométrica y planificación de trayectorias:

[Descargar modelo Simulink del proyecto UR20]({{ '/Cntr_Cin_UR3_RoboDk2_Inversa_labuena.slx' | relative_url }})

## Trayectoria de cámara y alternativas de cinemática inversa

### Trayectoria cartesiana de entrada

En `Trayectorias_deseadas(t)` combinamos puntos clave de encuadre definidos heurísticamente con segmentos interpolados mediante polinomios de quinto grado. El mismo cálculo se aplica por separado a los ejes `x`, `y` y `z`; los segmentos están construidos para llegar a sus extremos con velocidad y aceleración nulas. Durante algunos intervalos el robot mantiene una posición, y en otros se desplaza entre los puntos de la toma.

La función entrega `(xd, yd, zd)` y la orientación se determina a partir del tiempo `t` en la función inversa. De este modo, posición y orientación siguen las fases de la toma.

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

### Alternativas de cinemática inversa

La trayectoria de cámara y el cálculo de las juntas se diseñaron como partes del mismo proceso: cada pose cartesiana `(xd, yd, zd)` junto con la orientación determinada por `t` es la entrada al bloque `Inverso`. Desarrollamos tres variantes geométricas en bloques MATLAB Function, usando los parámetros DH del UR20 que se muestran más adelante:

1. **Búsqueda entre candidatos:** calcula hasta ocho configuraciones, descarta las que no cumplen las restricciones articulares o de altura del codo y elige una solución con menor cambio respecto a la postura anterior.
2. **Selección mediante condicionales:** fija una rama de las soluciones geométricas según el intervalo temporal. Es una implementación más directa para comparar la configuración articular entre fases.
3. **Suavizado de orientación:** interpola las rotaciones en ventanas de 1.5 s mediante una interpolación quíntica en `SO(3)` y selecciona una solución que favorece la continuidad y aplica restricciones adicionales. Esta variante tuvo un desarrollo exploratorio con apoyo de IA generativa, por lo que se presenta como comparación y no como método requerido para la entrega.

Las alternativas se probaron como estrategias distintas; en el diagrama se conecta la función elegida a las dos ramas de salida. A continuación se documentan sus implementaciones completas.

La primera y la tercera variantes exploran las ocho ramas analíticas y comparan candidatas con la postura previa. La búsqueda usa los pesos `[6, 5, 4, 2, 2, 1]`, limita las articulaciones a valores equivalentes dentro de `[-2π, 2π]` y exige una altura del codo de al menos `0.05 m`; la tercera agrega el límite `|q4| <= 150°`. En la primera versión, si ninguna candidata pasa los filtros, `mejorSolucion` permanece en cero; la tercera versión, en cambio, genera un error si no encuentra solución válida. Antes de tener una postura previa, la primera favorece las configuraciones con el codo más alto mediante el término `-2.0*z_codo` de su costo. La segunda fija los signos de las raíces de `q1` y `q2` mediante condiciones sobre `t`, por lo que sigue una rama determinada en cada fase en vez de comparar todas las candidatas; si el vector resultante no es finito, conserva la configuración anterior.

En las tres funciones, la orientación se expresa con las columnas `[n o a]`. Las dos primeras usan orientaciones por intervalos temporales; la variante suavizada conecta las matrices de orientación con la ley `s = 10τ³ - 15τ⁴ + 6τ⁵` y una interpolación de Rodrigues en `SO(3)`.

Las orientaciones de referencia usadas por los bloques son:

| Fase | Intervalo | Matriz `[n o a]` |
|:--|:--|:--|
| `R1` | `t < 8 s` | `[[0,1,0],[-1,0,0],[0,0,1]]` |
| `R2` | `8 <= t < 14 s` y fase final | `[[0,0,1],[-1,0,0],[0,-1,0]]` |
| `R3` | `14 <= t < 18 s` | `[[1,0,0],[0,0,1],[0,-1,0]]` |

En las versiones de orientación fija, el cambio ocurre al cruzar el límite temporal. La variante suavizada inicia la transición 1.5 s antes de cada cambio (en `t = 8`, `14` y `18 s`) y mezcla las rotaciones en lugar de saltar de una matriz a otra.

Las tres alternativas son implementaciones distintas de una función llamada `Inverso(xd, yd, zd, t)`. En el modelo se selecciona una sola para alimentar el resto de bloques. Las versiones 1 y 3 exploran las ocho configuraciones analíticas y comparan candidatas; la versión 2 elige las ramas con condicionales temporales. En todas, la orientación se representa mediante las columnas `[n o a]`.

### Alternativa 1: inversa geométrica con candidatos

Esta versión calcula hasta ocho soluciones analíticas del UR20. Después normaliza las juntas a representaciones dentro de `[-2π, 2π]`, descarta configuraciones cuyo codo queda por debajo de `0.05 m` y elige la solución de menor costo ponderado respecto a la postura anterior. Los pesos `[6, 5, 4, 2, 2, 1]` priorizan la continuidad de las primeras articulaciones. Cerca de una singularidad de muñeca, reutiliza la orientación articular anterior.

```matlab
function q = Inverso(xd, yd, zd, t)

persistent qAnterior inicializado

if isempty(inicializado)
    qAnterior = zeros(6,1);
    inicializado = false;
end

a2 = -0.8620;
a3 = -0.7287;
d1 = 0.2363;
d4 = 0.2010;
d5 = 0.1593;
d6 = 0.1543;

if t < 8
    nx = 0; ox = 1; ax = 0;
    ny = -1; oy = 0; ay = 0;
    nz = 0; oz = 0; az = 1;
elseif t >= 8 && t < 14
    nx = 0; ox = 0; ax = 1;
    ny = -1; oy = 0; ay = 0;
    nz = 0; oz = -1; az = 0;
elseif t >= 14 && t < 18
    nx = 1; ox = 0; ax = 0;
    ny = 0; oy = 0; ay = 1;
    nz = 0; oz = -1; az = 0;
else
    nx = 0; ox = 0; ax = 1;
    ny = -1; oy = 0; ay = 0;
    nz = 0; oz = -1; az = 0;
end

P05x = xd - ax*d6;
P05y = yd - ay*d6;
R1 = P05x^2 + P05y^2 - d4^2;

if R1 < -1e-10
    error('Posicion fuera del espacio de trabajo del UR20');
end

sqrt_R1 = sqrt(max(0, R1));
soluciones = zeros(6, 8);
valida = false(1, 8);
idx = 0;
signos = [1, -1];

for ih = 1:2
    q1 = atan2(P05y, P05x) - atan2(-d4, signos(ih) * sqrt_R1);
    S5_mag = sqrt((-sin(q1)*nx + cos(q1)*ny)^2 + ...
                  (-sin(q1)*ox + cos(q1)*oy)^2);
    T5 = sin(q1)*ax - cos(q1)*ay;

    for im = 1:2
        S5 = signos(im) * S5_mag;
        q5 = atan2(S5, T5);

        if abs(S5) > 1e-4
            S6 = (-sin(q1)*ox + cos(q1)*oy) / S5;
            C6 = (sin(q1)*nx - cos(q1)*ny) / S5;
            q6 = atan2(S6, C6);
            q234 = atan2(-az / S5, ...
                         -(cos(q1)*ax + sin(q1)*ay) / S5);
        else
            if inicializado
                q6 = qAnterior(6);
                q234 = qAnterior(2) + qAnterior(3) + qAnterior(4);
            else
                q6 = 0;
                q234 = 0;
            end
        end

        B1 = cos(q1)*xd + sin(q1)*yd - d5*sin(q234) + ...
             d6*cos(q234)*S5;
        B2 = zd - d1 + d5*cos(q234) + d6*sin(q234)*S5;
        A = -2*B2*a2;
        B = 2*B1*a2;
        C = B1^2 + B2^2 + a2^2 - a3^2;
        R2_sq = A^2 + B^2 - C^2;

        for ic = 1:2
            idx = idx + 1;
            if R2_sq < -1e-10
                continue;
            end

            R2 = signos(ic) * sqrt(max(0, R2_sq));
            q2 = atan2(B, A) - atan2(C, R2);
            q23 = atan2((B2 - a2*sin(q2))/a3, ...
                        (B1 - a2*cos(q2))/a3);
            q3 = q23 - q2;
            q4 = q234 - q23;
            soluciones(:, idx) = [q1; q2; q3; q4; q5; q6];
            valida(idx) = true;
        end
    end
end

mejorSolucion = zeros(6,1);
menorCosto = inf;
solucionEncontrada = false;
pesos = [6; 5; 4; 2; 2; 1];
z_min_codo = 0.05;

for j = 1:8
    if ~valida(j)
        continue;
    end

    candidato = soluciones(:, j);
    enLimites = true;

    for i = 1:6
        mejorAngulo = candidato(i);
        menorDif = inf;
        encontrado = false;

        for k = -2:2
            angulo = candidato(i) + 2*pi*k;
            if angulo >= -2*pi && angulo <= 2*pi
                if inicializado
                    dif = abs(angulo - qAnterior(i));
                else
                    dif = abs(angulo);
                end

                if dif < menorDif
                    menorDif = dif;
                    mejorAngulo = angulo;
                    encontrado = true;
                end
            end
        end

        if ~encontrado
            enLimites = false;
            break;
        end

        candidato(i) = mejorAngulo;
    end

    if ~enLimites
        continue;
    end

    z_codo = d1 + a2 * sin(candidato(2));
    if z_codo < z_min_codo
        continue;
    end

    if inicializado
        costo = sum(pesos .* ((candidato - qAnterior).^2));
    else
        costo = sum(pesos .* (candidato.^2)) - 2.0 * z_codo;
    end

    if costo < menorCosto
        menorCosto = costo;
        mejorSolucion = candidato;
        solucionEncontrada = true;
    end
end

qAnterior = mejorSolucion;
inicializado = true;
q = mejorSolucion;

end
```

En el código original, si no queda ninguna candidata válida, `mejorSolucion` permanece en cero; se conserva ese comportamiento para documentar la versión utilizada.

### Alternativa 2: inversa geométrica con condicionales

Esta implementación fija los signos de las raíces de `q1` y `q2` con base en el intervalo temporal. Así selecciona una rama cinemática por fase en vez de comparar las ocho combinaciones. Si la muñeca se aproxima a una singularidad, mantiene el valor anterior de `q6`; si el vector resultante contiene valores no finitos, conserva la configuración previa.

```matlab
function q = Inverso(xd, yd, zd, t)

persistent qAnterior inicializado

if isempty(inicializado)
    qAnterior = zeros(6,1);
    inicializado = false;
end

a2 = -0.8620;
a3 = -0.7287;
d1 = 0.2363;
d4 = 0.2010;
d5 = 0.1593;
d6 = 0.1543;

px = xd;
py = yd;
pz = zd;

if t < 8
    nx = 0; ox = 1; ax = 0;
    ny = -1; oy = 0; ay = 0;
    nz = 0; oz = 0; az = 1;
elseif t >= 8 && t < 14
    nx = 0; ox = 0; ax = 1;
    ny = -1; oy = 0; ay = 0;
    nz = 0; oz = -1; az = 0;
elseif t >= 14 && t < 18
    nx = 1; ox = 0; ax = 0;
    ny = 0; oy = 0; ay = 1;
    nz = 0; oz = -1; az = 0;
else
    nx = 0; ox = 0; ax = 1;
    ny = -1; oy = 0; ay = 0;
    nz = 0; oz = -1; az = 0;
end

raiz_q1 = sqrt(max(0, (px - ax*d6)^2 + (py - ay*d6)^2 - d4^2));

if t < 8
    q1 = atan2(py - ay*d6, px - ax*d6) - atan2(-d4, raiz_q1);
    S5 = sqrt((-sin(q1)*nx + cos(q1)*ny)^2 + ...
              (-sin(q1)*ox + cos(q1)*oy)^2);
elseif t >= 8 && t < 14
    q1 = atan2(py - ay*d6, px - ax*d6) - atan2(-d4, -raiz_q1);
    S5 = sqrt((-sin(q1)*nx + cos(q1)*ny)^2 + ...
              (-sin(q1)*ox + cos(q1)*oy)^2);
elseif t >= 14 && t < 18
    q1 = atan2(py - ay*d6, px - ax*d6) - atan2(-d4, -raiz_q1);
    S5 = sqrt((-sin(q1)*nx + cos(q1)*ny)^2 + ...
              (-sin(q1)*ox + cos(q1)*oy)^2);
else
    q1 = atan2(py - ay*d6, px - ax*d6) - atan2(-d4, raiz_q1);
    S5 = sqrt((-sin(q1)*nx + cos(q1)*ny)^2 + ...
              (-sin(q1)*ox + cos(q1)*oy)^2);
end

q5 = atan2(S5, sin(q1)*ax - cos(q1)*ay);

if abs(S5) < 1e-8
    q6 = qAnterior(6);
else
    q6 = atan2((-sin(q1)*ox + cos(q1)*oy)/S5, ...
               (sin(q1)*nx - cos(q1)*ny)/S5);
end

q234 = atan2(-az/S5, ...
             -(cos(q1)*ax + sin(q1)*ay)/S5);

B1 = cos(q1)*px + sin(q1)*py - d5*sin(q234) + ...
     d6*cos(q234)*S5;
B2 = pz - d1 + d5*cos(q234) + d6*sin(q234)*S5;
A = -2*B2*a2;
B = 2*B1*a2;
C = B1^2 + B2^2 + a2^2 - a3^2;
raiz_q2 = sqrt(max(0, A^2 + B^2 - C^2));

if t < 8
    q2 = atan2(B,A) + atan2(C, raiz_q2);
elseif t >= 8 && t < 14
    q2 = atan2(B,A) - atan2(C, -raiz_q2);
elseif t >= 14 && t < 18
    q2 = atan2(B,A) - atan2(C, raiz_q2);
else
    q2 = atan2(B,A) - atan2(C, -raiz_q2);
end

q23 = atan2((B2 - a2*sin(q2))/a3, ...
            (B1 - a2*cos(q2))/a3);
q3 = q23 - q2;
q4 = q234 - q23;
q = [q1; q2; q3; q4; q5; q6];

if all(isfinite(q))
    qAnterior = q;
    inicializado = true;
else
    q = qAnterior;
end

end
```

### Alternativa 3: inversa geométrica con orientación suavizada

Esta variante explora las ocho soluciones analíticas, pero interpola las orientaciones entre fases durante ventanas de `1.5 s`. La interpolación usa un polinomio quíntico y la fórmula de Rodrigues en `SO(3)`. Al seleccionar juntas también aplica la continuidad ponderada, la altura mínima del codo y el límite `|q4| <= 150°`; si no encuentra una solución válida, genera un error. Se desarrolló como variante exploratoria con apoyo de IA generativa, por lo que se incluye para comparación y no como sustituto del método geométrico requerido en la entrega.

```matlab
function q = Inverso(xd, yd, zd, t)
%#codegen

persistent qAnterior inicializado

if isempty(inicializado)
    qAnterior = zeros(6,1);
    inicializado = false;
end

a2 = -0.8620;
a3 = -0.7287;
d1 = 0.2363;
d4 = 0.2010;
d5 = 0.1593;
d6 = 0.1543;

R1 = [0, 1, 0;
     -1, 0, 0;
      0, 0, 1];
R2 = [0, 0, 1;
     -1, 0, 0;
      0, -1, 0];
R3 = [1, 0, 0;
      0, 0, 1;
      0, -1, 0];

dt_rot = 1.5;

if t <= (8.0 - dt_rot)
    R_d = R1;
elseif t < 8.0
    R_d = interpRotacion(R1, R2, (t - (8.0 - dt_rot)) / dt_rot);
elseif t <= (14.0 - dt_rot)
    R_d = R2;
elseif t < 14.0
    R_d = interpRotacion(R2, R3, (t - (14.0 - dt_rot)) / dt_rot);
elseif t <= (18.0 - dt_rot)
    R_d = R3;
elseif t < 18.0
    R_d = interpRotacion(R3, R2, (t - (18.0 - dt_rot)) / dt_rot);
else
    R_d = R2;
end

nx = R_d(1,1); ox = R_d(1,2); ax = R_d(1,3);
ny = R_d(2,1); oy = R_d(2,2); ay = R_d(2,3);
nz = R_d(3,1); oz = R_d(3,2); az = R_d(3,3);

P05x = xd - ax*d6;
P05y = yd - ay*d6;
R1_cil = P05x^2 + P05y^2 - d4^2;

if R1_cil < -1e-10
    error('Posicion fuera del espacio de trabajo del UR20');
end

sqrt_R1 = sqrt(max(0, R1_cil));
soluciones = zeros(6, 8);
valida = false(1, 8);
idx = 0;
signos = [1, -1];

for ih = 1:2
    q1 = atan2(P05y, P05x) - atan2(-d4, signos(ih) * sqrt_R1);
    S5_mag = sqrt((-sin(q1)*nx + cos(q1)*ny)^2 + ...
                  (-sin(q1)*ox + cos(q1)*oy)^2);
    T5 = sin(q1)*ax - cos(q1)*ay;

    for im = 1:2
        S5 = signos(im) * S5_mag;
        q5 = atan2(S5, T5);

        if abs(S5) > 1e-4
            S6 = (-sin(q1)*ox + cos(q1)*oy) / S5;
            C6 = (sin(q1)*nx - cos(q1)*ny) / S5;
            q6 = atan2(S6, C6);
            q234 = atan2(-az / S5, ...
                         -(cos(q1)*ax + sin(q1)*ay) / S5);
        else
            if inicializado
                q6 = qAnterior(6);
                q234 = qAnterior(2) + qAnterior(3) + qAnterior(4);
            else
                q6 = 0;
                q234 = 0;
            end
        end

        B1 = cos(q1)*xd + sin(q1)*yd - d5*sin(q234) + ...
             d6*cos(q234)*S5;
        B2 = zd - d1 + d5*cos(q234) + d6*sin(q234)*S5;
        A = -2*B2*a2;
        B = 2*B1*a2;
        C = B1^2 + B2^2 + a2^2 - a3^2;
        R2_sq = A^2 + B^2 - C^2;

        for ic = 1:2
            idx = idx + 1;
            if R2_sq < -1e-10
                continue;
            end

            R2_val = signos(ic) * sqrt(max(0, R2_sq));
            q2 = atan2(B, A) - atan2(C, R2_val);
            q23 = atan2((B2 - a2*sin(q2))/a3, ...
                        (B1 - a2*cos(q2))/a3);
            q3 = q23 - q2;
            q4 = q234 - q23;
            soluciones(:, idx) = [q1; q2; q3; q4; q5; q6];
            valida(idx) = true;
        end
    end
end

mejorSolucion = zeros(6,1);
menorCosto = inf;
solucionEncontrada = false;
pesos = [6; 5; 4; 2; 2; 1];
z_min_codo = 0.05;

for j = 1:8
    if ~valida(j)
        continue;
    end

    candidato = soluciones(:, j);
    enLimites = true;

    for i = 1:6
        mejorAngulo = candidato(i);
        menorDif = inf;
        encontrado = false;

        for k = -2:2
            angulo = candidato(i) + 2*pi*k;
            if angulo >= -2*pi && angulo <= 2*pi
                if inicializado
                    dif = abs(angulo - qAnterior(i));
                else
                    dif = abs(angulo);
                end

                if dif < menorDif
                    menorDif = dif;
                    mejorAngulo = angulo;
                    encontrado = true;
                end
            end
        end

        if ~encontrado
            enLimites = false;
            break;
        end
        candidato(i) = mejorAngulo;
    end

    if ~enLimites
        continue;
    end

    z_codo = d1 + a2 * sin(candidato(2));
    if z_codo < z_min_codo
        continue;
    end

    q4_norm = atan2(sin(candidato(4)), cos(candidato(4)));
    if abs(q4_norm) > deg2rad(150)
        continue;
    end

    if inicializado
        costo = sum(pesos .* ((candidato - qAnterior).^2));
    else
        costo = sum(pesos .* (candidato.^2)) - 2.0 * z_codo;
    end

    if costo < menorCosto
        menorCosto = costo;
        mejorSolucion = candidato;
        solucionEncontrada = true;
    end
end

if ~solucionEncontrada
    error('No se encontro solucion valida dentro de limites articulares');
end

qAnterior = mejorSolucion;
inicializado = true;
q = mejorSolucion;

end

function R_d = interpRotacion(R_ini, R_fin, tau)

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
    R_d = R_ini * (eye(3) + sin(s*theta)*K + ...
                   (1 - cos(s*theta))*(K*K));
end

end
```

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

<figure class="simulink-model-figure">
    <img src="{{ '/simulink_proyecto_robotica.png' | relative_url }}" alt="Modelo de Simulink con planificación de trayectorias, tres alternativas de cinemática inversa, movimiento del UR20 y cálculo de cinemática directa" />
    <figcaption>Modelo de Simulink utilizado para la integración con RoboDK.</figcaption>
</figure>
