#include <sourcemod>
#include <sdktools>

#pragma semicolon 1

ConVar g_hFinaleEscapeBonus;

int g_FinalEscapeBonus = 0;
int g_SurvivorTeamIndex = -1;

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
    // Create a ConVar for bonus points
    g_hFinaleEscapeBonus = CreateConVar("versus_finale_escape_bonus", "200", "Bonus points for each survivor that escapes in Versus Mode.", FCVAR_NOTIFY, true, 0.0, true, 1000.0);
    RegConsoleCmd("debug_score", Cmd_DebugScore, "Prints various game rule scores for debugging.");
    HookEvent("finale_vehicle_leaving", Event_FinaleVehicleLeaving, EventHookMode_Post);
    // https://wiki.alliedmods.net/Left_4_dead_2_events#round_end
    HookEvent("round_end", Event_RoundEnd);
}

// DID NOT WORK ADDING 200 TO EACH SURVIVOR
//public void Event_FinaleVehicleLeaving(Event event, const char[] name, bool dontBroadcast)
//{
//    int bonusPerSurvivor = GetConVarInt(FindConVar("versus_finale_escape_bonus"));
//    int totalBonus = 0;
//
//    for (int i = 0; i < 8; i++)
//    {
//        int distance = GameRules_GetProp("m_iVersusDistancePerSurvivor", 4, i);
//
//        if (distance == 200)
//        {
//            int newDistance = distance + bonusPerSurvivor;
//            GameRules_SetProp("m_iVersusDistancePerSurvivor", newDistance, 4, i);
//            PrintToChatAll("[L4D2 Debug] Survivor at index %d escaped (distance: %d), adding %d bonus points.", i, distance, bonusPerSurvivor);
//        }
//        else
//        {
//            PrintToChatAll("[L4D2 Debug] Survivor at index %d did not escape (distance: %d).", i, distance);
//        }
//    }
//
//    PrintToChatAll("[L4D2 Debug] Total finale bonus points to award: %d", totalBonus);
//}

// Event triggered when the finale vehicle leaves
public void Event_FinaleVehicleLeaving(Event event, const char[] name, bool dontBroadcast)
{
    int survivorCount = event.GetInt("survivorcount");

    if (survivorCount <= 0)
    {
        PrintToServer("[L4D2 Debug] No survivors escaped.");
        return;
    }

    // Get the active survivor team index dynamically
    g_SurvivorTeamIndex = GetCurrentSurvivorTeamIndex();
    if (g_SurvivorTeamIndex == -1)
    {
        PrintToServer("[L4D2 Debug] Could not determine the active Survivor team!");
        return;
    }

    int bonusPerSurvivor = g_hFinaleEscapeBonus.IntValue; // GetConVarInt(FindConVar("versus_finale_escape_bonus"));
    g_FinalEscapeBonus = survivorCount * bonusPerSurvivor;

    PrintToChatAll("[L4D2 Debug] Survivors escaped: %d", survivorCount);
    PrintToChatAll("[L4D2 Debug] Storing bonus points: %d ( %d x %d )", g_FinalEscapeBonus, survivorCount, bonusPerSurvivor);
}

public void Event_RoundEnd(Event event, const char[] name, bool dontBroadcast)
{
    if (g_FinalEscapeBonus <= 0 || g_SurvivorTeamIndex == -1)
    {
        PrintToServer("[L4D2 Debug] Skipping bonus: already applied or no bonus to apply.");
        return;
    }

    // Delay the score application to make sure it's the *second* round_end
    CreateTimer(5.0, ApplyFinaleBonusScore, _, TIMER_FLAG_NO_MAPCHANGE);
}

public Action ApplyFinaleBonusScore(Handle timer)
{
    if (g_FinalEscapeBonus <= 0 || g_SurvivorTeamIndex == -1)
    {
        return Plugin_Stop;
    }
    
    int teamIndex = (g_SurvivorTeamIndex == 0) ? 1 : 0
    int currentScore = GameRules_GetProp("m_iChapterScore", 4, teamIndex);
    int newScore = currentScore + g_FinalEscapeBonus;

    GameRules_SetProp("m_iChapterScore", newScore, 4, teamIndex, true);
    PrintToChatAll("[L4D2 Debug] Applied +%d finale escape bonus to Team %d", g_FinalEscapeBonus, g_SurvivorTeamIndex);
    PrintToChatAll("[L4D2 Debug] Updated Campaign Score: %d", newScore);

    g_FinalEscapeBonus = 0;
    g_SurvivorTeamIndex = -1;

    return Plugin_Stop;
}

/* Event triggered at the end of the round
public void Event_RoundEnd(Event event, const char[] name, bool dontBroadcast)
{
    if (g_SurvivorTeamIndex == -1)
    {
        PrintToServer("[L4D2 Debug] Survivor team index is invalid. Cannot apply score.");
        return;
    }

    // Retrieve the current score for the survivor team
    int currentScore = GameRules_GetProp("m_iCampaignScore", 4, g_SurvivorTeamIndex);

    PrintToServer("[L4D2 Debug] Previous Campaign Score: %d", currentScore);
    PrintToServer("[L4D2 Debug] Applying Finale Escape Bonus: +%d", g_FinalEscapeBonus);

    int newScore = currentScore + g_FinalEscapeBonus;
    GameRules_SetProp("m_iCampaignScore", newScore, 4, g_SurvivorTeamIndex, true);

    PrintToServer("[L4D2] Updated Campaign Score: %d", newScore);

    // Reset bonus for the next round
    g_FinalEscapeBonus = 0;
    g_SurvivorTeamIndex = -1;
}*/

// Returns the active Survivor team's index in m_iSurvivorScore
int GetCurrentSurvivorTeamIndex()
{
    //int roundTeam = GameRules_GetProp("m_iRoundTeam"); // 2 = Survivors, 3 = Infected
    //if (roundTeam != 2) return -1; // Only proceed if Survivors are playing

    int isSecondHalf = GameRules_GetProp("m_bInSecondHalfOfRound"); // 0 = First team, 1 = Second team
    return isSecondHalf; // 0 = First team (index 0), 1 = Second team (index 1)
}

public Action Cmd_DebugScore(int client, int args)
{
    if (args < 1)
    {
        //ReplyToCommand(client, "[L4D2 Debug] Usage: sm_debug_score m_iSurvivorScore");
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
        // Default to 2 elements for most props unless overridden explicitly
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
        float value = GameRules_GetPropFloat(propName, i);  // Corrected function call
        PrintToServer("[L4D2 Debug] %s[%d] = %f", propName, i, value);
    }
}
