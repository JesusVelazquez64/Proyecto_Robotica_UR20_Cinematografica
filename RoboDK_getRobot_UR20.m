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

