#if defined _RODNOI_COMMANDS_INCLUDED
    #endinput
#endif
#define _RODNOI_COMMANDS_INCLUDED

#include <rodnoi/chat>

#define DIALOG_RODNOI_HELP (32100)
#define DIALOG_RODNOI_STATS (32101)

stock RodnoiCommands_ShowHelp(playerid)
{
    ShowPlayerDialog(
        playerid,
        DIALOG_RODNOI_HELP,
        DIALOG_STYLE_MSGBOX,
        "RODNOI RP | Commands",
        "/help - show this window\n/stats - show your test profile\n/id - show your player ID\n/spawn - return to the starter spawn\n/me [action] - local roleplay action\n/do [description] - local scene description\n/b [message] - local OOC message",
        "Close",
        ""
    );
    return 1;
}

stock RodnoiCommands_ShowStats(playerid)
{
    new playerName[MAX_PLAYER_NAME];
    new dialogText[256];

    GetPlayerName(playerid, playerName, sizeof(playerName));
    format(
        dialogText,
        sizeof(dialogText),
        "Nickname: %s\nLevel: %d\nExperience: %d\nCash: $%d\nBank: $%d\n\nThese are temporary development values. They are not saved.",
        playerName,
        gRodnoiPlayerData[playerid][rodnoiLevel],
        gRodnoiPlayerData[playerid][rodnoiExperience],
        gRodnoiPlayerData[playerid][rodnoiCash],
        gRodnoiPlayerData[playerid][rodnoiBank]
    );

    ShowPlayerDialog(
        playerid,
        DIALOG_RODNOI_STATS,
        DIALOG_STYLE_MSGBOX,
        "RODNOI RP | Player profile",
        dialogText,
        "Close",
        ""
    );
    return 1;
}

stock RodnoiCommands_OnPlayerCommandText(playerid, const cmdtext[])
{
    if (!RodnoiPlayer_IsConnected(playerid))
    {
        return 0;
    }

    if (RodnoiChat_HandleCommand(playerid, cmdtext))
    {
        return 1;
    }

    if (!strcmp(cmdtext, "/help", true))
    {
        return RodnoiCommands_ShowHelp(playerid);
    }

    if (!strcmp(cmdtext, "/stats", true))
    {
        return RodnoiCommands_ShowStats(playerid);
    }

    if (!strcmp(cmdtext, "/id", true))
    {
        new playerName[MAX_PLAYER_NAME];
        new message[96];
        GetPlayerName(playerid, playerName, sizeof(playerName));
        format(message, sizeof(message), "Your ID: %d | Nickname: %s", playerid, playerName);
        SendClientMessage(playerid, 0xDCE6F2FF, message);
        return 1;
    }

    if (!strcmp(cmdtext, "/spawn", true))
    {
        SpawnPlayer(playerid);
        return 1;
    }

    return 0;
}
