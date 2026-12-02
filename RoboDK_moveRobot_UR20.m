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

    %fprintf('Movimiento enviado correctamente.\n');

catch ME
  %  fprintf('Error de comunicacion con RoboDK:\n');
   % disp(ME.message);

    % Reiniciar referencia para intentar reconectar
    robot = [];

    %rethrow(ME);
end

end