---
layout: default
title: Misión UR20
nav_order: 1
---

<section class="mission-hero" aria-labelledby="mission-title">
  <div class="mission-hero__copy">
    <h1 id="mission-title">Sistema de Motion Control Cinematográfico mediante Cinemática Inversa, Planificación de Trayectorias y Sincronización de Escena en UR20</h1>
    <p class="mission-hero__lead">Proyecto de control de movimiento cinematográfico para un UR20 que integra cinemática inversa, planificación de trayectorias y sincronización de escena en RoboDK.</p>
  </div>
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
      <span class="mission-chapter__text"><strong>Configuración del UR20</strong><small>Robot, montaje de cámara y marcos de referencia</small></span>
    </a>
    <a class="mission-chapter" href="{{ '/02-cinematica-inversa/' | relative_url }}">
      <span class="mission-chapter__number">02</span>
      <span class="mission-chapter__text"><strong>Cinemática inversa</strong><small>Poses objetivo, soluciones y validación</small></span>
    </a>
    <a class="mission-chapter" href="{{ '/03-trayectorias/' | relative_url }}">
      <span class="mission-chapter__number">03</span>
      <span class="mission-chapter__text"><strong>Trayectorias de cámara</strong><small>Planificación y continuidad del recorrido</small></span>
    </a>
    <a class="mission-chapter" href="{{ '/04-escena-robodk/' | relative_url }}">
      <span class="mission-chapter__number">04</span>
      <span class="mission-chapter__text"><strong>Escena en RoboDK</strong><small>Estación virtual, naves y composición</small></span>
    </a>
    <a class="mission-chapter" href="{{ '/05-simulacion-resultados/' | relative_url }}">
      <span class="mission-chapter__number">05</span>
      <span class="mission-chapter__text"><strong>Simulación y resultados</strong><small>Captura, evaluación y conclusiones</small></span>
    </a>
  </div>
</section>
