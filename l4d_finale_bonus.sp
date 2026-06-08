#include <sourcemod>
#include <sdktools>
#include <left4dhooks>

#pragma semicolon 1
#pragma newdecls required

ConVar g_hFinaleEscapeBonus;

// Bonuses are stored per half so both rounds are available when L4D_OnSetCampaignScores fires.
// m_bInSecondHalfOfRound == 0 → first half  → logical team A → scoreA
// m_bInSecondHalfOfRound == 1 → second half → logical team B → scoreB
int g_iBonusFirstHalf  = 0;
int g_iBonusSecondHalf = 0;

public Plugin myinfo =
{
    name = "L4D/2 Finale Escape Bonus",
    author = "Nicholas Solin a.k.a. PatPeter",
    description = "Awards configurable bonus points to the correct Survivor team in Versus Mode.",
    version = "1745731716",
    url = ""
};

public void OnPluginStart()
{
    g_hFinaleEscapeBonus = CreateConVar("versus_finale_escape_bonus", "200", "Bonus points for each survivor that escapes in Versus Mode.", FCVAR_NOTIFY, true, 0.0, true, 1000.0);
    RegConsoleCmd("debug_score", Cmd_DebugScore, "Prints various game rule scores for debugging.");
    HookEvent("finale_vehicle_leaving", Event_FinaleVehicleLeaving, EventHookMode_Post);
}

public void OnMapStart()
{
    g_iBonusFirstHalf  = 0;
    g_iBonusSecondHalf = 0;
}

// DID NOT WORK: adding bonus directly to m_iVersusDistancePerSurvivor on vehicle_leaving
// because EndVersusModeRound recalculates distances from game state, overwriting any edits.
//public void Event_FinaleVehicleLeaving(Event event, const char[] name, bool dontBroadcast)
//{
//    int bonusPerSurvivor = GetConVarInt(FindConVar("versus_finale_escape_bonus"));
//    for (int i = 0; i < 8; i++)
//    {
//        int distance = GameRules_GetProp("m_iVersusDistancePerSurvivor", 4, i);
//        if (distance == 200)
//        {
//            GameRules_SetProp("m_iVersusDistancePerSurvivor", distance + bonusPerSurvivor, 4, i);
//        }
//    }
//}

public void Event_FinaleVehicleLeaving(Event event, const char[] name, bool dontBroadcast)
{
    int survivorCount = event.GetInt("survivorcount");
    if (survivorCount <= 0)
    {
        PrintToServer("[L4D2 Debug] No survivors escaped.");
        return;
    }

    int bonus = survivorCount * g_hFinaleEscapeBonus.IntValue;
    int isSecondHalf = GameRules_GetProp("m_bInSecondHalfOfRound");

    if (isSecondHalf == 0)
        g_iBonusFirstHalf = bonus;
    else
        g_iBonusSecondHalf = bonus;

    PrintToChatAll("[L4D2 Debug] Survivors escaped: %d. Finale bonus stored: %d (half: %d)",
        survivorCount, bonus, isSecondHalf);
}

// Fired by left4dhooks when CTerrorGameRules::SetCampaignScores is called (after the 2nd half).
// scoreA/scoreB are passed by reference — returning Plugin_Changed commits our modifications.
// This fires inside CDirectorVersusMode::EndVersusModeRound, before scores are committed and
// before the scoreboard is displayed, so both the winner determination and display are correct.
public Action L4D_OnSetCampaignScores(int &scoreA, int &scoreB)
{
    if (g_iBonusFirstHalf == 0 && g_iBonusSecondHalf == 0)
        return Plugin_Continue;

    scoreA += g_iBonusFirstHalf;
    scoreB += g_iBonusSecondHalf;

    PrintToChatAll("[L4D2 Debug] Applied finale bonus — Team A: +%d, Team B: +%d",
        g_iBonusFirstHalf, g_iBonusSecondHalf);

    g_iBonusFirstHalf  = 0;
    g_iBonusSecondHalf = 0;
    return Plugin_Changed;
}

public Action Cmd_DebugScore(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, "[L4D2 Debug] Usage: sm_debug_score m_iSurvivorScore/m_iCampaignScore/m_iChapterScore/m_iChapterDamage/m_iScavengeTeamScore/m_iScavengeMatchScore/m_flTeamRoundTime/m_iVersusDistancePerSurvivor/m_iVersusSurvivorDeathDistance/m_iVersusSurvivalMultiplier/m_iVersusDefibsUsed/m_bInIntro/m_flRoundStartTime/m_flRoundEndTime/m_flAccumulatedTime/m_nRoundNumber/m_nRoundLimit/m_iWinningTeamNumber/m_flTeamBestRoundTime/m_flRoundDuration/m_nScavengeItemsRemaining/m_nScavengeItemsGoal/m_bAreTeamsFlipped/m_bInSecondHalfOfRound/m_bIsTransitioningToNextMap/m_bIsVersusVoteRestarting/m_iSacrificeEscapees");
        return Plugin_Handled;
    }

    char propName[64];
    GetCmdArg(1, propName, sizeof(propName));

    PrintToServer("[L4D2 Debug] Fetching GameRules property: %s", propName);

    if (StrEqual(propName, "m_flTeamRoundTime") || StrEqual(propName, "m_flRoundStartTime") ||
        StrEqual(propName, "m_flRoundEndTime") || StrEqual(propName, "m_flAccumulatedTime") ||
        StrEqual(propName, "m_flTeamBestRoundTime") || StrEqual(propName, "m_flRoundDuration"))
    {
        DebugPrintPropFloat(propName, 2);
    }
    else
    {
        int count = 2;

        if (StrEqual(propName, "m_iScavengeTeamScore")) count = 10;
        else if (StrEqual(propName, "m_iVersusDistancePerSurvivor")) count = 8;
        else if (StrEqual(propName, "m_iVersusSurvivorDeathDistance")) count = 8;
        else if (StrEqual(propName, "m_bInIntro") || StrEqual(propName, "m_nRoundNumber") ||
                 StrEqual(propName, "m_nRoundLimit") || StrEqual(propName, "m_nScavengeItemsRemaining") ||
                 StrEqual(propName, "m_nScavengeItemsGoal") || StrEqual(propName, "m_bAreTeamsFlipped") ||
                 StrEqual(propName, "m_bInSecondHalfOfRound") || StrEqual(propName, "m_bIsTransitioningToNextMap") ||
                 StrEqual(propName, "m_bIsVersusVoteRestarting") || StrEqual(propName, "m_iSacrificeEscapees")) count = 1;
        else if (StrEqual(propName, "m_iWinningTeamNumber")) count = 5;

        DebugPrintProp(propName, count);
    }

    PrintToServer("[L4D2 Debug] Debugging of %s complete.", propName);
    return Plugin_Handled;
}

void DebugPrintProp(const char[] propName, int count)
{
    for (int i = 0; i < count; i++)
    {
        int value = GameRules_GetProp(propName, 4, i);
        PrintToServer("[L4D2 Debug] %s[%d] = %d", propName, i, value);
    }
}

void DebugPrintPropFloat(const char[] propName, int count)
{
    for (int i = 0; i < count; i++)
    {
        float value = GameRules_GetPropFloat(propName, i);
        PrintToServer("[L4D2 Debug] %s[%d] = %f", propName, i, value);
    }
}
