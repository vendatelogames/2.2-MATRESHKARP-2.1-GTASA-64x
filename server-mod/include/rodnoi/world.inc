#if defined _RODNOI_WORLD_INCLUDED
    #endinput
#endif
#define _RODNOI_WORLD_INCLUDED

/*
 * RODNOI starter world.
 * Coordinates are a temporary Los Santos city-hall spawn for the first
 * development build. They are not yet read from character storage.
 */

#define RODNOI_SPAWN_X (1481.0)
#define RODNOI_SPAWN_Y (-1771.0)
#define RODNOI_SPAWN_Z (18.8)
#define RODNOI_SPAWN_ANGLE (0.0)

stock RodnoiWorld_Init()
{
    AddPlayerClass(
        0,
        RODNOI_SPAWN_X, RODNOI_SPAWN_Y, RODNOI_SPAWN_Z,
        RODNOI_SPAWN_ANGLE,
        t_WEAPON:0, 0,
        t_WEAPON:0, 0,
        t_WEAPON:0, 0
    );

    AddPlayerClass(
        7,
        RODNOI_SPAWN_X, RODNOI_SPAWN_Y, RODNOI_SPAWN_Z,
        RODNOI_SPAWN_ANGLE,
        t_WEAPON:0, 0,
        t_WEAPON:0, 0,
        t_WEAPON:0, 0
    );

    print("[RODNOI][WORLD] Starter spawn and two default skins registered.");
    return 1;
}

stock RodnoiWorld_OnPlayerSpawn(playerid)
{
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerPos(playerid, RODNOI_SPAWN_X, RODNOI_SPAWN_Y, RODNOI_SPAWN_Z);
    SetPlayerFacingAngle(playerid, RODNOI_SPAWN_ANGLE);
    SetPlayerHealth(playerid, 100.0);
    SetPlayerArmour(playerid, 0.0);
    SetCameraBehindPlayer(playerid);
    SendClientMessage(playerid, 0xA7E3B3FF, "RODNOI RP: starter world loaded.");
    return 1;
}
