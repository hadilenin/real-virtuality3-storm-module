class CfgPatches
{
    class SandStorm
    {
        units[] = {"SandStorm_Low","SandStorm_Medium","SandStorm_High","SandStorm_Extreme"};
        weapons[] = {};
        requiredVersion = 1.0;
        requiredAddons[] = {"CA_Modules"};
    };
};

class CfgVehicles
{
    class Logic;
    class Sound;
    class SandStorm_WindSource: Sound
    {
        scope = 1;
        sound = "Wind3_EP1";
    };
    class SandStorm_Low: Logic
    {
        scope = 2;
        displayName = "Sandstorm (Low)";
        vehicleClass = "Modules";
        class EventHandlers
        {
            init = "SandStorm_preset = 'low'; _this execVM '\SandStorm\sandstorm.sqf';";
        };
    };
    class SandStorm_Medium: Logic
    {
        scope = 2;
        displayName = "Sandstorm (Medium)";
        vehicleClass = "Modules";
        class EventHandlers
        {
            init = "SandStorm_preset = 'medium'; _this execVM '\SandStorm\sandstorm.sqf';";
        };
    };
    class SandStorm_High: Logic
    {
        scope = 2;
        displayName = "Sandstorm (High)";
        vehicleClass = "Modules";
        class EventHandlers
        {
            init = "SandStorm_preset = 'high'; _this execVM '\SandStorm\sandstorm.sqf';";
        };
    };
    class SandStorm_Extreme: Logic
    {
        scope = 2;
        displayName = "Sandstorm (Extreme)";
        vehicleClass = "Modules";
        class EventHandlers
        {
            init = "SandStorm_preset = 'extreme'; _this execVM '\SandStorm\sandstorm.sqf';";
        };
    };
};
