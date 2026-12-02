# UR20 · Cinemática y trayectorias cinematográficas

Sitio de documentación del proyecto de configuración de trayectorias y cinemática inversa para un robot UR20 equipado con una cámara. El robot se utiliza en RoboDK para recorrer virtualmente una escena con modelos de naves y generar una toma cinematográfica.

## Sitio publicado

[Abrir el sitio UR20 · Cinemática cinematográfica](https://jesusvelazquez64.github.io/Proyecto_Robotica_UR20_Cinematografica/)

## Publicación en GitHub Pages

GitHub Pages ya está habilitado para este repositorio y publica desde la rama `main`, carpeta raíz (`/`). Para comprobarlo o cambiarlo, ve a **Settings → Pages → Build and deployment** y selecciona **Deploy from a branch**, `main` y `/(root)`. Al subir cambios a esa rama, GitHub Pages reconstruye el sitio automáticamente.

El sitio está construido con Jekyll y el tema [Just the Docs](https://just-the-docs.com/). La configuración del sitio está en `_config.yml`; las páginas se escriben en Markdown y los estilos visuales en `assets/css/custom.css`.

## Conexión MATLAB–RoboDK

Los archivos MATLAB de conexión con el robot están en la raíz del repositorio. Puedes abrir el código aquí mismo o seguir el enlace al archivo original:

### [`RoboDK_getRobot_UR20.m`](./RoboDK_getRobot_UR20.m)

Conecta con RoboDK y obtiene el elemento `UR20`.

```matlab
function robot_item = RoboDK_getRobot_UR20()

persistent RDK
persistent robot

if isempty(robot)
    RDK = Robolink();
    RDK.setRunMode(1);  %SIMULACION
%     RDK.setRunMode(6); %REAL
    robot = RDK.Item('UR20');
    if robot.Valid() == 0
        error('No robot selected or available');
    end
    fprintf('Robot selected: %s\n', robot.Name());
end

robot_item = robot;
```

### [`RoboDK_Joints_UR20.m`](./RoboDK_Joints_UR20.m)

Devuelve las articulaciones actuales del robot.

```matlab
function q_robot = RoboDK_Joints_UR20()

robot = RoboDK_getRobot_UR20();
q_robot = robot.Joints();
```

### [`RoboDK_moveRobot_UR20.m`](./RoboDK_moveRobot_UR20.m)

Envía una configuración de seis articulaciones para ejecutar un movimiento articular.

```matlab
function RoboDK_moveRobot_UR20(q)

persistent robot

try
    % Crear conexión solamente una vez
    if isempty(robot)
        robot = RoboDK_getRobot_UR20();
    end

    % Asegurar vector fila de 6 articulaciones
    q = reshape(double(q),1,6);

    %fprintf('Enviando movimiento a RoboDK...\n');
    %disp(q);

    % Ejecutar movimiento
    robot.MoveJ(q);

catch ME
  %  fprintf('Error de comunicacion con RoboDK:\n');
   % disp(ME.message);

    % Reiniciar referencia para intentar reconectar
    robot = [];

    %rethrow(ME);
end

end
```

Para utilizarlos, MATLAB debe tener disponible la API de RoboDK y la estación debe contener un robot llamado `UR20`. La [configuración del UR20](./01-configuracion-ur20.md) describe cómo se integran en el flujo del proyecto.

## Desarrollo local

El proyecto está preparado para publicarse con GitHub Pages y `jekyll-remote-theme`. Para previsualizarlo localmente, instala las dependencias y ejecuta:

```sh
bundle install
bundle exec jekyll serve
```

Consulta la documentación del sitio para completar los parámetros del robot, la configuración de cámara, las trayectorias y la evidencia de RoboDK.
