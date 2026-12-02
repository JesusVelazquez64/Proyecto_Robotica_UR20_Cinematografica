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