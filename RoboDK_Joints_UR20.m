function q_robot = RoboDK_Joints_UR20()

robot = RoboDK_getRobot_UR20();
q_robot = robot.Joints();
