# UR20 · Cinemática y trayectorias cinematográficas

Sitio de documentación del proyecto de configuración de trayectorias y cinemática inversa para un robot UR20 equipado con una cámara. El robot se utiliza en RoboDK para recorrer virtualmente una escena con modelos de naves y generar una toma cinematográfica.

El sitio está construido con Jekyll y el tema [Just the Docs](https://just-the-docs.com/). La configuración del sitio está en `_config.yml`; las páginas se escriben en Markdown y los estilos visuales en `assets/css/custom.css`.

## Desarrollo local

El proyecto está preparado para publicarse con GitHub Pages y `jekyll-remote-theme`. Para previsualizarlo localmente, instala las dependencias y ejecuta:

```sh
bundle install
bundle exec jekyll serve
```

Consulta la documentación del sitio para completar los parámetros del robot, la configuración de cámara, las trayectorias y la evidencia de RoboDK.
