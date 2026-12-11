#if defined _RODNOI_PLAYER_INCLUDED
    #endinput
#endif
#define _RODNOI_PLAYER_INCLUDED

/*
 * Temporary player lifecycle boundary.
 * Account and character data will be connected after the server/API
 * authentication contract is selected and tested.
 */

stock RodnoiPlayer_OnConnect(playerid)
{
    SendClientMessage(playerid, 0xDCE6F2FF, "Welcome to RODNOI RP.");
    SendClientMessage(playerid, 0xAAB8C8FF, "Account services are being prepared.");
    return 1;
}

stock RodnoiPlayer_OnDisconnect(playerid, reason)
{
    #pragma unused playerid
    #pragma unused reason
    return 1;
}
