#include <open.mp>
#include <rodnoi/core>
#include <rodnoi/player>

#define RODNOI_GAMEMODE_NAME "RODNOI RP | Development"

main()
{
    print("==============================================");
    print(" RODNOI RP - server gamemode");
    print(" Modular Pawn foundation");
    print("==============================================");
}

public OnGameModeInit()
{
    SetGameModeText(RODNOI_GAMEMODE_NAME);
    ShowNameTags(true);
    ShowPlayerMarkers(PLAYER_MARKERS_MODE_GLOBAL);
    SetWorldTime(12);
    SetWeather(10);
    EnableStuntBonusForAll(false);

    RodnoiCore_Init();
    print("[RODNOI] Development gamemode loaded.");
    return 1;
}

public OnGameModeExit()
{
    RodnoiCore_Shutdown();
    print("[RODNOI] Gamemode shutdown.");
    return 1;
}

public OnPlayerConnect(playerid)
{
    RodnoiPlayer_OnConnect(playerid);
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    RodnoiPlayer_OnDisconnect(playerid, reason);
    return 1;
}
