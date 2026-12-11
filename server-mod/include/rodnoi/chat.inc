#if defined _RODNOI_CHAT_INCLUDED
    #endinput
#endif
#define _RODNOI_CHAT_INCLUDED

#define RODNOI_CHAT_RANGE (25.0)

stock RodnoiChat_BroadcastNear(playerid, const message[], color)
{
    new Float:playerX, Float:playerY, Float:playerZ;

    if (!RodnoiPlayer_IsConnected(playerid))
    {
        return 0;
    }

    GetPlayerPos(playerid, playerX, playerY, playerZ);

    for (new targetid = 0; targetid < MAX_PLAYERS; targetid++)
    {
        if (!IsPlayerConnected(targetid) || !RodnoiPlayer_IsConnected(targetid))
        {
            continue;
        }

        if (GetPlayerDistanceFromPoint(targetid, playerX, playerY, playerZ) <= RODNOI_CHAT_RANGE)
        {
            SendClientMessage(targetid, color, message);
        }
    }

    return 1;
}

stock RodnoiChat_OnPlayerText(playerid, const text[])
{
    new playerName[MAX_PLAYER_NAME];
    new message[192];

    GetPlayerName(playerid, playerName, sizeof(playerName));
    format(message, sizeof(message), "%s says: %s", playerName, text);

    RodnoiChat_BroadcastNear(playerid, message, 0xE8E8E8FF);
    return 0;
}

stock RodnoiChat_HandleCommand(playerid, const cmdtext[])
{
    new playerName[MAX_PLAYER_NAME];
    new actionText[128];
    new message[192];

    if (strfind(cmdtext, "/me ", true) == 0)
    {
        strmid(actionText, cmdtext, 4, strlen(cmdtext), sizeof(actionText));
        if (!strlen(actionText))
        {
            SendClientMessage(playerid, 0xE6B8B8FF, "Usage: /me [action]");
            return 1;
        }

        GetPlayerName(playerid, playerName, sizeof(playerName));
        format(message, sizeof(message), "* %s %s", playerName, actionText);
        RodnoiChat_BroadcastNear(playerid, message, 0xC8A7E8FF);
        return 1;
    }

    if (strfind(cmdtext, "/do ", true) == 0)
    {
        strmid(actionText, cmdtext, 4, strlen(cmdtext), sizeof(actionText));
        if (!strlen(actionText))
        {
            SendClientMessage(playerid, 0xE6B8B8FF, "Usage: /do [description]");
            return 1;
        }

        GetPlayerName(playerid, playerName, sizeof(playerName));
        format(message, sizeof(message), "%s ((%s))", actionText, playerName);
        RodnoiChat_BroadcastNear(playerid, message, 0xA7C8E8FF);
        return 1;
    }

    if (strfind(cmdtext, "/b ", true) == 0)
    {
        strmid(actionText, cmdtext, 3, strlen(cmdtext), sizeof(actionText));
        if (!strlen(actionText))
        {
            SendClientMessage(playerid, 0xE6B8B8FF, "Usage: /b [local OOC message]");
            return 1;
        }

        GetPlayerName(playerid, playerName, sizeof(playerName));
        format(message, sizeof(message), "(( %s: %s ))", playerName, actionText);
        RodnoiChat_BroadcastNear(playerid, message, 0xB8C8D8FF);
        return 1;
    }

    return 0;
}
