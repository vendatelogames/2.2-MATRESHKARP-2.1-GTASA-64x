#include <open.mp>
#include <rodnoi/core>
#include <rodnoi/player>
#include <rodnoi/world>
#include <rodnoi/commands>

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
    RodnoiWorld_Init();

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

public OnPlayerSpawn(playerid)
{
    RodnoiWorld_OnPlayerSpawn(playerid);
    return 1;
}

public OnPlayerText(playerid, text[])
{
    RodnoiChat_OnPlayerText(playerid, text);
    return 0;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    if (RodnoiCommands_OnPlayerCommandText(playerid, cmdtext))
    {
        return 1;
    }

    SendClientMessage(playerid, 0xE6B8B8FF, "Unknown command. Use /help.");
    return 1;
}
