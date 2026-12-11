#include <open.mp>

#define DIALOG_RODNOI_CLIENT_TEST (32001)

main()
{
    print("RODNOI RP client compatibility smoke test");
}

public OnGameModeInit()
{
    SetGameModeText("RODNOI RP | Client Test");

    AddPlayerClass(
        0,
        1481.0, -1771.0, 18.8,
        0.0,
        t_WEAPON:0, 0,
        t_WEAPON:0, 0,
        t_WEAPON:0, 0
    );

    print("[RODNOI TEST] Waiting for Android SA-MP 0.3.7 client.");
    return 1;
}

public OnPlayerConnect(playerid)
{
    SendClientMessage(playerid, 0xDCE6F2FF, "[RODNOI TEST] Connection callback received.");
    ShowPlayerDialog(
        playerid,
        DIALOG_RODNOI_CLIENT_TEST,
        DIALOG_STYLE_INPUT,
        "RODNOI RP | Client test",
        "Enter READY to verify the server dialog response path.",
        "Check",
        "Exit"
    );
    return 1;
}

public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    #pragma unused listitem

    if (dialogid != DIALOG_RODNOI_CLIENT_TEST)
    {
        return 0;
    }

    if (!response)
    {
        SendClientMessage(playerid, 0xE6B8B8FF, "[RODNOI TEST] Dialog cancel button works.");
        Kick(playerid);
        return 1;
    }

    if (!strcmp(inputtext, "READY", true))
    {
        SendClientMessage(playerid, 0xA7E3B3FF, "[RODNOI TEST] Dialog response verified.");
    }
    else
    {
        SendClientMessage(playerid, 0xF0D59AFF, "[RODNOI TEST] Input reached OnDialogResponse; enter READY for a full pass.");
    }

    return 1;
}

public OnPlayerSpawn(playerid)
{
    SendClientMessage(playerid, 0xDCE6F2FF, "[RODNOI TEST] Player spawn callback received.");
    return 1;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    if (!strcmp(cmdtext, "/rodnoi_test", true))
    {
        SendClientMessage(playerid, 0xA7E3B3FF, "[RODNOI TEST] Chat command path verified.");
        return 1;
    }

    return 0;
}
