---
layout: default
title: Misión UR20
nav_order: 1
---

<section class="mission-hero" aria-labelledby="mission-title">
  <div class="mission-hero__copy">
    <p class="mission-kicker">EXPEDIENTE DE MISIÓN · ROBÓTICA CINEMATOGRÁFICA</p>
    <h1 id="mission-title">UR20:<br><span>cámara en órbita</span></h1>
    <p class="mission-hero__lead">Configuración de trayectorias y cinemática inversa para mover una cámara montada en un UR20 a través de una escena virtual de naves en RoboDK.</p>
    <dl class="mission-meta">
      <div>
        <dt>Plataforma</dt>
        <dd>Robot colaborativo UR20</dd>
      </div>
      <div>
        <dt>Entorno</dt>
        <dd>RoboDK · escena virtual</dd>
      </div>
      <div>
        <dt>Objetivo</dt>
        <dd>Recorrido de cámara cinematográfico</dd>
      </div>
    </dl>
  </div>
  <div class="mission-visual" role="img" aria-label="Representación esquemática de una cámara robótica en una escena espacial">
    <div class="mission-visual__orbit mission-visual__orbit--outer"></div>
    <div class="mission-visual__orbit mission-visual__orbit--inner"></div>
    <span class="mission-visual__star mission-visual__star--one"></span>
    <span class="mission-visual__star mission-visual__star--two"></span>
    <span class="mission-visual__star mission-visual__star--three"></span>
    <div class="mission-visual__rig">
      <span class="mission-visual__arm"></span>
      <span class="mission-visual__camera">CAM</span>
    </div>
    <p>UR20 <span>·</span> RIG DE CÁMARA</p>
  </div>
</section>

<section class="mission-intro" aria-labelledby="project-overview">
  <p class="mission-kicker">EL PROYECTO</p>
  <h2 id="project-overview">Una toma virtual, planificada en el espacio articular</h2>
  <p>El proyecto utiliza un UR20 con una cámara montada en el extremo del robot para recorrer virtualmente una escena construida en RoboDK. La documentación reúne la configuración del conjunto robot-cámara, el planteamiento de la cinemática inversa, el diseño de trayectorias y la preparación de la captura con modelos de naves.</p>
</section>

<section class="mission-objectives" aria-labelledby="objectives-heading">
  <div class="mission-section-heading">
    <div>
      <p class="mission-kicker">OBJETIVOS DE LA MISIÓN</p>
      <h2 id="objectives-heading">Del modelo a la toma</h2>
    </div>
    <p>Modelar · Resolver · Planificar · Capturar</p>
  </div>
  <ul>
    <li>Definir la relación entre el robot UR20, la herramienta de cámara y los marcos de referencia de la escena.</li>
    <li>Configurar y validar soluciones de cinemática inversa para las poses de cámara requeridas.</li>
    <li>Planificar un recorrido continuo que encuadre los modelos de naves de acuerdo con la intención cinematográfica.</li>
    <li>Documentar la simulación y la evidencia de la captura virtual realizada en RoboDK.</li>
  </ul>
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

<section class="mission-note" aria-labelledby="status-heading">
  <p class="mission-kicker">ESTADO DEL EXPEDIENTE</p>
  <h2 id="status-heading">Arquitectura documentada; validación pendiente</h2>
  <p>Ya se encuentra incorporada la configuración cinemática, las poses de trayectoria, los métodos inversos y la coreografía de naves descritos en el proyecto. Restan validar en la estación real o virtual el TCP de cámara, los resultados articulares, el encuadre final y el material audiovisual de entrega.</p>
</section>
