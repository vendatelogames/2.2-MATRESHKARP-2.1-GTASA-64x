#include <a_samp>

#define RODNOI_GAMEMODE_NAME "RODNOI RP | Development"

main()
{
    print("==============================================");
    print(" RODNOI RP - server gamemode bootstrap");
    print(" Environment: development");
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

    print("[RODNOI] Core bootstrap initialized.");
    print("[RODNOI] No production systems are enabled yet.");
    return 1;
}

public OnGameModeExit()
{
    print("[RODNOI] Gamemode shutdown.");
    return 1;
}

public OnPlayerConnect(playerid)
{
    SendClientMessage(playerid, 0xDCE6F2FF, "Welcome to RODNOI RP: development server.");
    SendClientMessage(playerid, 0xAAB8C8FF, "Gameplay systems are under construction.");
    return 1;
}
