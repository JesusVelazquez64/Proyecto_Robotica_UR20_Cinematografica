function Mover_Destructores_Step(t)

persistent RDK obj1 obj2 obj3
persistent poseOriginal1 poseOriginal2 poseOriginal3

%% 1. CONEXION Y POSICIONES INICIALES (Solo una vez)
if isempty(RDK)
    RDK = Robolink();

    obj1 = RDK.Item('star_wars_imperial_ii_star_destroyer', 5);
    obj2 = RDK.Item('star_wars_imperial_ii_star_destroyer2', 5);
    obj3 = RDK.Item('venator_class_star_destroyer', 5);

    if ~obj1.Valid() || ~obj2.Valid() || ~obj3.Valid()
        error('No se encontro alguna de las 3 naves en la estacion de RoboDK.');
    end

    poseOriginal1 = obj1.PoseAbs();
    poseOriginal2 = obj2.PoseAbs();
    poseOriginal3 = obj3.PoseAbs();

    disp('Naves conectadas y poses originales guardadas.');
end

%% 2. DISTANCIAS DE DESPLAZAMIENTO (en mm)
desp_max_1 = 1250 * 16;   % Destructor 1 (Y+)
desp_max_3 = 1000;        % Venator (Y+)
desp_max_2 = -1000;       % Destructor 2 (Y-)

%% 3. COREOGRAFIA SINCRONIZADA CON t (Secuencia 1 -> 3 -> 2)
if t < 2
    obj1.setPoseAbs(poseOriginal1);
    obj2.setPoseAbs(poseOriginal2);
    obj3.setPoseAbs(poseOriginal3);

elseif t >= 2 && t < 8
    % SECUENCIA 1: Destructor Imperial 1 avanza en Y+
    u = (t - 2) / (8 - 2);
    obj1.setPoseAbs(transl(0, u * desp_max_1, 0) * poseOriginal1);

elseif t >= 8 && t < 14
    % SECUENCIA 3: Venator avanza en Y+
    u = (t - 8) / (14 - 8);
    obj3.setPoseAbs(transl(0, u * desp_max_3, 0) * poseOriginal3);

elseif t >= 14 && t < 18
    % SECUENCIA 2: Destructor Imperial 2 avanza en Y-
    u = (t - 14) / (18 - 14);
    obj2.setPoseAbs(transl(0, u * desp_max_2, 0) * poseOriginal2);
end

end