#if defined _RODNOI_PLAYER_INCLUDED
    #endinput
#endif
#define _RODNOI_PLAYER_INCLUDED

/*
 * Player runtime data.
 * This is intentionally session-only until the database adapter is selected.
 * Never treat these values as persistent account or character records.
 */

enum E_RODNOI_PLAYER_DATA
{
    bool:rodnoiConnected,
    rodnoiLevel,
    rodnoiExperience,
    rodnoiCash,
    rodnoiBank,
    rodnoiSkin
};

new gRodnoiPlayerData[MAX_PLAYERS][E_RODNOI_PLAYER_DATA];

stock RodnoiPlayer_Reset(playerid)
{
    gRodnoiPlayerData[playerid][rodnoiConnected] = false;
    gRodnoiPlayerData[playerid][rodnoiLevel] = 1;
    gRodnoiPlayerData[playerid][rodnoiExperience] = 0;
    gRodnoiPlayerData[playerid][rodnoiCash] = 0;
    gRodnoiPlayerData[playerid][rodnoiBank] = 0;
    gRodnoiPlayerData[playerid][rodnoiSkin] = 0;
    return 1;
}

stock RodnoiPlayer_OnConnect(playerid)
{
    RodnoiPlayer_Reset(playerid);

    gRodnoiPlayerData[playerid][rodnoiConnected] = true;

    SendClientMessage(playerid, 0xDCE6F2FF, "Welcome to RODNOI RP.");
    SendClientMessage(playerid, 0xAAB8C8FF, "Development build: your test profile is temporary.");
    SendClientMessage(playerid, 0xAAB8C8FF, "Account registration and database saving are not enabled yet.");
    return 1;
}

stock RodnoiPlayer_OnDisconnect(playerid, reason)
{
    #pragma unused reason
    RodnoiPlayer_Reset(playerid);
    return 1;
}

stock RodnoiPlayer_IsConnected(playerid)
{
    return gRodnoiPlayerData[playerid][rodnoiConnected];
}
