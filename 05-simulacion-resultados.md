---
layout: default
title: Simulación y resultados
nav_order: 6
---

# Simulación y resultados

## Resultados por método

Cada video corresponde a una variante de la cinemática inversa:

<div class="simulation-videos">
	<figure class="simulation-video">
		<iframe src="https://www.youtube-nocookie.com/embed/TnEcG7qkPK0" title="Cinemática inversa geométrica con candidatos" loading="lazy" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" allowfullscreen></iframe>
		<figcaption>Cinemática inversa geométrica con candidatos</figcaption>
	</figure>
	<figure class="simulation-video">
		<iframe src="https://www.youtube-nocookie.com/embed/mFaTs13msLA" title="Cinemática inversa geométrica con condicionales if" loading="lazy" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" allowfullscreen></iframe>
		<figcaption>Cinemática inversa geométrica con condicionales (`if`)</figcaption>
	</figure>
	<figure class="simulation-video">
		<iframe src="https://www.youtube-nocookie.com/embed/LdATY-L7VP8" title="Cinemática inversa con suavizado" loading="lazy" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" allowfullscreen></iframe>
		<figcaption>Cinemática inversa suavizada</figcaption>
	</figure>
</div>

## Comparación de enfoques inversos

Se evaluaron tres aproximaciones a la cinemática inversa:

| Método | Ventaja observada | Consideración |
|:--|:--|:--|
| Geométrica con candidatos | Evalúa todas las soluciones y penaliza cambios articulares | Debe validar alcance y selección continua |
| Geométrica con condicionales | Implementación directa por intervalos | Cambios bruscos posibles entre tramas |
| Geométrica con suavizado | Transiciones más suaves al cambiar orientación | Utiliza IA generativa en su desarrollo y no corresponde al trabajo inverso exigido en la entrega |

La variante con suavizado fue utilizada como comparación y demostración de continuidad; la entrega académica documentó métodos realizados sin IA generativa.

## Conclusiones

El proyecto reúne el gemelo digital del UR20, una cámara Intel RealSense D435 y tres naves en una estación de RoboDK, y conecta esa escena con MATLAB/Simulink. La conexión y el envío de posiciones articulares al robot se probaron correctamente; los videos de esta sección documentan las tomas obtenidas en la simulación.

La cámara sigue una trayectoria cartesiana definida por cuatro puntos, con pausas y tramos interpolados con polinomios de quinto grado. La orientación se asigna según la fase temporal de la toma. En paralelo, el mismo tiempo coordina el desplazamiento secuencial de los dos destructores imperiales y la nave Venator. Así, la escena combina el movimiento del punto de vista con la coreografía de los objetos, en vez de animar cada elemento de forma independiente.

También se documentaron tres alternativas para la cinemática inversa: selección entre candidatos geométricos, selección por condiciones temporales y suavizado de orientación. Estas variantes permiten comparar continuidad articular y transiciones de orientación dentro del mismo planteamiento. La variante con suavizado se presenta como comparación exploratoria, mientras que las otras describen las estrategias geométricas implementadas.

Los resultados muestran la integración funcional del robot, la cámara y los elementos de la escena en una simulación cinematográfica. La documentación disponible no incluye mediciones numéricas de error cartesiano ni de variación articular; por ello, las conclusiones se limitan a la ejecución y coordinación visual observables en las tomas.
