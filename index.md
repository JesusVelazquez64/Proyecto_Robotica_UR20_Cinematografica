---
layout: default
title: Motion Control UR20–RoboDK
nav_order: 1
---

<section class="mission-hero" aria-labelledby="mission-title">
  <div class="mission-hero__copy">
    <h1 id="mission-title">Sistema de Motion Control Cinematográfico mediante Cinemática Inversa, Planificación de Trayectorias y Sincronización de Escena en UR20</h1>
  </div>
</section>

<section class="mission-intro" aria-labelledby="project-introduction">
  <h2 id="project-introduction">Introducción</h2>
  <p>El presente proyecto corresponde a la entrega final práctica de la asignatura de Robótica y tiene como propósito integrar los fundamentos del modelado y control de manipuladores —cinemática directa, cinemática inversa, control cinemático y planificación de trayectorias— dentro de una arquitectura acoplada entre <strong>MATLAB/Simulink</strong> y <strong>RoboDK</strong> para comandar un robot de la familia Universal Robots.</p>
  <p>Para este desarrollo se asignó el manipulador <strong>UR20</strong>, orientando su aplicación hacia el área de <strong>innovación</strong>. Gracias a sus seis grados de libertad y a su amplio espacio de trabajo ($1750\text{ mm}$ de alcance), esta plataforma ofrece la libertad espacial necesaria para explorar aplicaciones fuera de las tareas industriales convencionales de manufactura o ensamblaje.</p>
  <p>La propuesta se inspira en la historia de los efectos visuales en el cine, particularmente en el desarrollo de los sistemas de control de movimiento (<em>motion control</em>) creados para la filmación de <em>Star Wars</em>, como la cámara <strong>Dykstraflex</strong>. Tomando como referencia la capacidad de estos equipos para ejecutar desplazamientos espaciales precisos y repetibles alrededor de modelos a escala, el proyecto adapta el UR20 como un sistema de cámara robótica capaz de ejecutar trayectorias suaves y sincronizadas que emulan una toma cinematográfica dentro del gemelo digital.</p>
</section>

<section class="mission-chapters" aria-labelledby="chapters-heading">
  <div class="mission-section-heading">
    <div>
      <p class="mission-kicker">ARCHIVO DE VUELO</p>
      <h2 id="chapters-heading">Recorrido de documentación</h2>
    </div>
    <p>Secciones del proyecto</p>
  </div>
  <div class="mission-chapter-grid">
    <a class="mission-chapter" href="{{ '/01-configuracion-ur20/' | relative_url }}">
      <span class="mission-chapter__number">01</span>
      <span class="mission-chapter__text"><strong>Configuración del UR20</strong><small>Parámetros cinemáticos y conexión MATLAB–RoboDK</small></span>
    </a>
    <a class="mission-chapter" href="{{ '/02-setup-robodk/' | relative_url }}">
      <span class="mission-chapter__number">02</span>
      <span class="mission-chapter__text"><strong>Setup de RoboDK</strong><small>Gemelo digital, cámara y modelos de la escena</small></span>
    </a>
    <a class="mission-chapter" href="{{ '/03-integracion-simulink/' | relative_url }}">
      <span class="mission-chapter__number">03</span>
      <span class="mission-chapter__text"><strong>Integración MATLAB/Simulink</strong><small>Marcos, cinemática directa y envío de juntas</small></span>
    </a>
    <a class="mission-chapter" href="{{ '/02-cinematica-inversa/' | relative_url }}">
      <span class="mission-chapter__number">04</span>
      <span class="mission-chapter__text"><strong>Cinemática inversa</strong><small>Poses objetivo, soluciones y validación</small></span>
    </a>
    <a class="mission-chapter" href="{{ '/03-trayectorias/' | relative_url }}">
      <span class="mission-chapter__number">05</span>
      <span class="mission-chapter__text"><strong>Trayectorias de cámara</strong><small>Planificación y continuidad del recorrido</small></span>
    </a>
    <a class="mission-chapter" href="{{ '/04-escena-robodk/' | relative_url }}">
      <span class="mission-chapter__number">06</span>
      <span class="mission-chapter__text"><strong>Escena en RoboDK</strong><small>Estación virtual, naves y composición</small></span>
    </a>
    <a class="mission-chapter" href="{{ '/05-simulacion-resultados/' | relative_url }}">
      <span class="mission-chapter__number">07</span>
      <span class="mission-chapter__text"><strong>Simulación y resultados</strong><small>Captura, evaluación y conclusiones</small></span>
    </a>
  </div>
</section>
