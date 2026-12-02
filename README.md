# UR20 · Cinemática y trayectorias cinematográficas

Sitio de documentación del proyecto de configuración de trayectorias y cinemática inversa para un robot UR20 equipado con una cámara. El robot se utiliza en RoboDK para recorrer virtualmente una escena con modelos de naves y generar una toma cinematográfica.

## Sitio publicado

[Abrir el sitio UR20 · Cinemática cinematográfica](https://jesusvelazquez64.github.io/Proyecto_Robotica_UR20_Cinematografica/)

## Publicación en GitHub Pages

GitHub Pages ya está habilitado para este repositorio y publica desde la rama `main`, carpeta raíz (`/`). Para comprobarlo o cambiarlo, ve a **Settings → Pages → Build and deployment** y selecciona **Deploy from a branch**, `main` y `/(root)`. Al subir cambios a esa rama, GitHub Pages reconstruye el sitio automáticamente.

El sitio está construido con Jekyll y el tema [Just the Docs](https://just-the-docs.com/). La configuración del sitio está en `_config.yml`; las páginas se escriben en Markdown y los estilos visuales en `assets/css/custom.css`.

## Desarrollo local

El proyecto está preparado para publicarse con GitHub Pages y `jekyll-remote-theme`. Para previsualizarlo localmente, instala las dependencias y ejecuta:

```sh
bundle install
bundle exec jekyll serve
```

Consulta la documentación del sitio para completar los parámetros del robot, la configuración de cámara, las trayectorias y la evidencia de RoboDK.
