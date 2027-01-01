// Dedicated servers have nothing to draw
if (isDedicated) exitWith {};
// Only one storm, even if several modules are placed
if (!isNil "SandStorm_running") exitWith {};
SandStorm_running = true;

// "low", "medium", "high" or "extreme". Can also be changed while the storm runs.
if (isNil "SandStorm_preset") then { SandStorm_preset = "high" };

private ["_layers","_sources","_s","_i","_gust","_dir","_intensity","_next","_veh","_pos","_vel","_lead","_p","_all","_current","_settings","_density","_distance","_windMin","_windVar","_wind","_rand","_spread"];

// [lifetime, height, upward speed, rotation, rubbing, size, colours, random, radius, drop interval]
_layers = [
    // Sand: ground, body, upper
    [10,  2, 0,    1, 0.1,   [0.15,0.3,0.5],   [[0.72,0.55,0.34,0.9],[0.72,0.55,0.34,0.75],[0.72,0.55,0.34,0]],    [5,[35,35,3],[12,12,3],0,0.3,[0,0,0,0],0,0],     35, 0.004],
    [13, 10, 0,    1, 0.1,   [0.25,0.45,0.7],  [[0.82,0.66,0.44,0.85],[0.82,0.66,0.44,0.7],[0.82,0.66,0.44,0]],    [6,[45,45,15],[16,16,5],0,0.4,[0,0,0,0],0,0],    45, 0.006],
    [16, 20, 0,    1, 0.1,   [0.2,0.4,0.65],   [[0.88,0.76,0.59,0.65],[0.88,0.76,0.59,0.5],[0.88,0.76,0.59,0]],    [8,[55,55,20],[18,18,6],0,0.4,[0,0,0,0],0,0],    55, 0.008],
    // Debris: fast, large
    [8,   3, 0,    1, 0.1,   [0.12,0.25,0.4],  [[0.38,0.28,0.16,0.85],[0.48,0.34,0.20,0.65],[0.38,0.28,0.16,0]],   [8,[30,30,8],[18,18,10],360,1,[0,0,0,0],0,0],    30, 0.035],
    [12,  8, 0,    1, 0.1,   [0.25,0.45,0.7],  [[0.30,0.22,0.13,0.9],[0.42,0.30,0.17,0.75],[0.30,0.22,0.13,0]],    [12,[40,40,12],[22,22,14],360,1,[0,0,0,0],0,0],  40, 0.06],
    // Fog: ground, body, upper
    [18, 0.3, 0.05, 0, 0.066, [7,11,15],       [[0.85,0.85,0.85,0.18],[0.85,0.85,0.85,0.12],[0.85,0.85,0.85,0]],   [5,[15,15,1],[0.2,0.2,0.1],0,0.3,[0,0,0,0],0,0], 15, 0.025],
    [20,  2, 0.1,  0, 0.066, [9,13,17],        [[0.85,0.85,0.85,0.16],[0.85,0.85,0.85,0.10],[0.85,0.85,0.85,0]],   [5,[18,18,3],[0.2,0.2,0.1],0,0.3,[0,0,0,0],0,0], 18, 0.03],
    [22,  5, 0.05, 0, 0.066, [12,16,20],       [[0.85,0.85,0.85,0.10],[0.85,0.85,0.85,0.06],[0.85,0.85,0.85,0]],   [6,[20,20,4],[0.2,0.2,0.1],0,0.3,[0,0,0,0],0,0], 20, 0.04]
];

// Outer loop restarts the storm after respawn or a preset change
while {true} do {
    waitUntil {sleep 0.5; !isNull player && {alive player}};

    // [particle amount, particle distance, min wind, extra random wind]
    _current = SandStorm_preset;
    _settings = switch (toLower _current) do {
        case "low":     { [0.3, 0.6,   6, 8] };
        case "medium":  { [0.6, 0.8,  10, 12] };
        case "extreme": { [1.6, 1.15, 28, 22] };
        default         { [1.0, 1.0,  15, 20] };
    };
    _density  = _settings select 0;
    _distance = _settings select 1;
    _windMin  = _settings select 2;
    _windVar  = _settings select 3;

    // Particles are tied to the player or their vehicle
    _veh = vehicle player;
    _sources = [];
    _all = [];
    {
        _s = "#particlesource" createVehicleLocal (getPos player);
        _p = [
            ["\Ca\Ca_E\Data\ParticleEffects\Universal\Universal",16,12,8,0],
            "", "Billboard", 1, _x select 0,
            [0,0,_x select 1], [0,0,_x select 2],
            _x select 3, 1.275, 1, _x select 4,
            _x select 5, _x select 6,
            [0], 1, 0, "", "", _veh
        ];
        _s setParticleParams _p;

        // Scale the horizontal spread by the preset distance (on a copy)
        _rand = +(_x select 7);
        _spread = _rand select 1;
        _rand set [1, [(_spread select 0) * _distance, (_spread select 1) * _distance, _spread select 2]];
        _s setParticleRandom _rand;
        _s setParticleCircle [(_x select 8) * _distance, [0,0,0]];

        _s setDropInterval ((_x select 9) / _density);
        _sources set [count _sources, _s];
        _all set [count _all, _p];
    } forEach _layers;
    // The game's own wind, heard only on this client
    _wind = createSoundSource ["SandStorm_WindSource", getPos player, [], 0];

    hint format ["Sandstorm: %1", _current];

    _next = 0;
    // Leaving this loop rebuilds the storm (vehicle change, death or new preset)
    while {alive player && {vehicle player == _veh} && {SandStorm_preset == _current}} do {
        // Keep the wind sound with the player
        _wind setPos (getPos _veh);

        if (time >= _next) then {
            _next = time + 2 + random 3;
            _dir = random 360;
            _gust = _windMin + random _windVar;
            setWind [(sin _dir) * _gust, (cos _dir) * _gust, true];
            _intensity = 0.7 + random 0.3;
        };

        // Spawn 1.5 seconds of travel ahead
        _vel = velocity _veh;
        _lead = [0,0,0];
        if ((abs (_vel select 0)) + (abs (_vel select 1)) > 3) then {
            _pos = _veh modelToWorld [0,0,0];
            _lead = _veh worldToModel [
                (_pos select 0) + (_vel select 0) * 1.5,
                (_pos select 1) + (_vel select 1) * 1.5,
                _pos select 2
            ];
        };

        for "_i" from 0 to ((count _sources) - 1) do {
            _s = _sources select _i;
            _p = _all select _i;
            _p set [5, [_lead select 0, _lead select 1, (_layers select _i) select 1]];
            _s setParticleParams _p;
            // Debris (3 and 4) ignores the gust intensity
            if (_i != 3 && _i != 4) then {
                _s setDropInterval (((_layers select _i) select 9) / (_density * _intensity));
            } else {
                _s setDropInterval (((_layers select _i) select 9) / _density);
            };
        };
        sleep 0.5;
    };

    { deleteVehicle _x } forEach _sources;
    deleteVehicle _wind;
    setWind [0,0,true];
};
