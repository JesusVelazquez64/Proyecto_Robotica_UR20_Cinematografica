---
layout: default
title: Configuración del UR20
nav_order: 3
---

# Configuración del UR20

## Configuración del robot

El modelo cinemático corresponde a un **UR20** de seis ejes. MATLAB y Simulink se utilizan para generar las posiciones deseadas, resolver la cinemática inversa y calcular las configuraciones articulares.

La preparación de la estación virtual —incluidos la descarga del gemelo digital, la cámara y los modelos de la escena— se describe en [Setup de RoboDK]({{ '/02-setup-robodk/' | relative_url }}).

## Conexión MATLAB–RoboDK

La comunicación utiliza la API de RoboDK para MATLAB. MATLAB debe tener disponible esa API y la estación debe contener un robot llamado `UR20`.

`RoboDK_getRobot_UR20` establece la conexión en modo simulación y obtiene la referencia al robot:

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

`RoboDK_Joints_UR20` consulta y devuelve la configuración articular actual:

```matlab
function q_robot = RoboDK_Joints_UR20()

robot = RoboDK_getRobot_UR20();
q_robot = robot.Joints();
```

`RoboDK_moveRobot_UR20` recibe seis articulaciones y envía el movimiento articular a RoboDK:

```matlab
function RoboDK_moveRobot_UR20(q)

persistent robot

try
    if isempty(robot)
        robot = RoboDK_getRobot_UR20();
    end

    q = reshape(double(q),1,6);

    robot.MoveJ(q);

catch ME
    robot = [];

end

end
```

## Prueba de control cinemático para un punto

El modelo `Cntr_Cin_UR20_RoboDk.slx` incluye el control cinemático de posición del UR20 para probar el seguimiento de un punto. Se puede abrir en Simulink desde el siguiente enlace:

[Descargar modelo Simulink de control cinemático del UR20]({{ '/Cntr_Cin_UR20_RoboDk.slx' | relative_url }})

## Comprobaciones

- [x] La conexión entre MATLAB y RoboDK se estableció correctamente.
- [x] Se pudo conectar con el robot UR20 de la estación.
- [x] Se enviaron al robot posiciones articulares específicas y el UR20 adoptó las configuraciones indicadas.
