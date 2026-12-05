#include <sourcemod>
#include <sdktools>
#include <left4dhooks>

#pragma semicolon 1
#pragma newdecls required

// --- Campaign IDs -------------------------------------------------------------
#define CAMPAIGN_DEAD_CENTER    0   // Dead Center
#define CAMPAIGN_THE_PASSING    1   // The Passing
#define CAMPAIGN_DARK_CARNIVAL  2   // Dark Carnival
#define CAMPAIGN_SWAMP_FEVER    3   // Swamp Fever
#define CAMPAIGN_HARD_RAIN      4   // Hard Rain
#define CAMPAIGN_THE_PARISH     5   // The Parish
#define CAMPAIGN_THE_SACRIFICE  6   // The Sacrifice
#define CAMPAIGN_NO_MERCY       7   // No Mercy
#define CAMPAIGN_CRASH_COURSE   8   // Crash Course
#define CAMPAIGN_DEATH_TOLL     9   // Death Toll
#define CAMPAIGN_DEAD_AIR       10  // Dead Air
#define CAMPAIGN_BLOOD_HARVEST  11  // Blood Harvest
#define CAMPAIGN_COLD_STREAM    12  // Cold Stream
#define CAMPAIGN_THE_LAST_STAND 13  // The Last Stand
#define CAMPAIGN_L4D1_NO_MERCY          14  // No Mercy (L4D1 co-op names)
#define CAMPAIGN_L4D1_NO_MERCY_VS       15  // No Mercy (L4D1 Versus names)
#define CAMPAIGN_L4D1_DEATH_TOLL        16  // Death Toll (L4D1 co-op names)
#define CAMPAIGN_L4D1_DEATH_TOLL_VS     17  // Death Toll (L4D1 Versus names)
#define CAMPAIGN_L4D1_DEAD_AIR          18  // Dead Air (L4D1 co-op names)
#define CAMPAIGN_L4D1_DEAD_AIR_VS       19  // Dead Air (L4D1 Versus names)
#define CAMPAIGN_L4D1_BLOOD_HARVEST     20  // Blood Harvest (L4D1 co-op names)
#define CAMPAIGN_L4D1_BLOOD_HARVEST_VS  21  // Blood Harvest (L4D1 Versus names)
#define CAMPAIGN_L4D1_CRASH_COURSE      22  // Crash Course (L4D1 names)
#define CAMPAIGN_L4D1_THE_SACRIFICE     23  // The Sacrifice (L4D1 names)

// ---- Map data (57 L4D2 maps in 14 campaigns + 45 L4D1 filenames in 10 blocks) ----
// Internal map filenames returned by GetCurrentMap(). Campaign and display names
// appear as comments. All four arrays below must stay the same length and order.

static const char g_sMapIds[][32] = {
    // Dead Center
    "c1m1_hotel",           // The Hotel
    "c1m2_streets",         // The Streets
    "c1m3_mall",            // The Mall
    "c1m4_atrium",          // Atrium Finale
    // The Passing
    "c6m1_riverbank",       // The Riverbank
    "c6m2_bedlam",          // The Underground
    "c6m3_port",            // The Port
    // Dark Carnival
    "c2m1_highway",         // The Highway
    "c2m2_fairgrounds",     // The Fairgrounds
    "c2m3_coaster",         // The Coaster
    "c2m4_barns",           // The Barns
    "c2m5_concert",         // The Concert
    // Swamp Fever
    "c3m1_plankcountry",    // Plank Country
    "c3m2_swamp",           // The Swamp
    "c3m3_shantytown",      // Shanty Town
    "c3m4_plantation",      // The Plantation
    // Hard Rain
    "c4m1_milltown_a",      // The Milltown
    "c4m2_sugarmill_a",     // The Sugar Mill
    "c4m3_sugarmill_b",     // Mill Escape
    "c4m4_milltown_b",      // Return to Town
    "c4m5_milltown_escape", // Town Escape
    // The Parish
    "c5m1_waterfront",      // The Waterfront
    "c5m2_park",            // The Park
    "c5m3_cemetery",        // The Cemetery
    "c5m4_quarter",         // The Quarter
    "c5m5_bridge",          // The Bridge
    // The Sacrifice
    "c7m1_docks",           // The Docks
    "c7m2_barge",           // The Barge
    "c7m3_port",            // Port Finale
    // No Mercy
    "c8m1_apartment",       // The Apartments
    "c8m2_subway",          // The Subway
    "c8m3_sewers",          // The Sewer
    "c8m4_interior",        // The Hospital
    "c8m5_rooftop",         // Rooftop Finale
    // Crash Course
    "c9m1_alleys",          // The Alleys
    "c9m2_lots",            // The Truck Depot Finale
    // Death Toll
    "c10m1_caves",          // The Turnpike
    "c10m2_drainage",       // The Drains
    "c10m3_ranchhouse",     // The Church
    "c10m4_mainstreet",     // The Town
    "c10m5_houseboat",      // Boathouse Finale
    // Dead Air
    "c11m1_greenhouse",     // The Greenhouse
    "c11m2_offices",        // The Crane
    "c11m3_garage",         // The Construction Site
    "c11m4_terminal",       // The Terminal
    "c11m5_runway",         // Runway Finale
    // Blood Harvest
    "c12m1_hilltop",        // The Woods
    "c12m2_traintunnel",    // The Tunnel
    "c12m3_bridge",         // The Bridge
    "c12m4_barn",           // The Train Station
    "c12m5_cornfield",      // Farmhouse Finale
    // Cold Stream
    "c13m1_alpinecreek",        // Alpine Creek
    "c13m2_southpinestream",    // South Pine Stream
    "c13m3_memorialbridge",     // Memorial Bridge
    "c13m4_cutthroatcreek",     // Cut-throat Creek
    // The Last Stand
    "c14m1_junkyard",       // The Junkyard
    "c14m2_lighthouse",     // Lighthouse Finale

    // ---- Left 4 Dead 1 filenames ----
    // L4D1 uses its original l4d_ names, with separate l4d_vs_ copies for Versus.
    // Each is its own campaign ID so contiguous-range lookups never merge blocks.
    // No Mercy (L4D1 co-op)
    "l4d_hospital01_apartment",
    "l4d_hospital02_subway",
    "l4d_hospital03_sewers",
    "l4d_hospital04_interior",
    "l4d_hospital05_rooftop",
    // No Mercy (L4D1 Versus)
    "l4d_vs_hospital01_apartment",
    "l4d_vs_hospital02_subway",
    "l4d_vs_hospital03_sewers",
    "l4d_vs_hospital04_interior",
    "l4d_vs_hospital05_rooftop",
    // Death Toll (L4D1 co-op)
    "l4d_smalltown01_caves",
    "l4d_smalltown02_drainage",
    "l4d_smalltown03_ranchhouse",
    "l4d_smalltown04_mainstreet",
    "l4d_smalltown05_houseboat",
    // Death Toll (L4D1 Versus)
    "l4d_vs_smalltown01_caves",
    "l4d_vs_smalltown02_drainage",
    "l4d_vs_smalltown03_ranchhouse",
    "l4d_vs_smalltown04_mainstreet",
    "l4d_vs_smalltown05_houseboat",
    // Dead Air (L4D1 co-op)
    "l4d_airport01_greenhouse",
    "l4d_airport02_offices",
    "l4d_airport03_garage",
    "l4d_airport04_terminal",
    "l4d_airport05_runway",
    // Dead Air (L4D1 Versus)
    "l4d_vs_airport01_greenhouse",
    "l4d_vs_airport02_offices",
    "l4d_vs_airport03_garage",
    "l4d_vs_airport04_terminal",
    "l4d_vs_airport05_runway",
    // Blood Harvest (L4D1 co-op)
    "l4d_farm01_hilltop",
    "l4d_farm02_traintunnel",
    "l4d_farm03_bridge",
    "l4d_farm04_barn",
    "l4d_farm05_cornfield",
    // Blood Harvest (L4D1 Versus)
    "l4d_vs_farm01_hilltop",
    "l4d_vs_farm02_traintunnel",
    "l4d_vs_farm03_bridge",
    "l4d_vs_farm04_barn",
    "l4d_vs_farm05_cornfield",
    // Crash Course (L4D1; same names for co-op and Versus)
    "l4d_garage01_alleys",
    "l4d_garage02_lots",
    // The Sacrifice (L4D1; same names for co-op and Versus)
    "l4d_river01_docks",
    "l4d_river02_barge",
    "l4d_river03_port",
};

static const int g_iMapCampaign[] = {
    0,0,0,0,            // Dead Center (4)
    1,1,1,              // The Passing (3)
    2,2,2,2,2,          // Dark Carnival (5)
    3,3,3,3,            // Swamp Fever (4)
    4,4,4,4,4,          // Hard Rain (5)
    5,5,5,5,5,          // The Parish (5)
    6,6,6,              // The Sacrifice (3)
    7,7,7,7,7,          // No Mercy (5)
    8,8,                // Crash Course (2)
    9,9,9,9,9,          // Death Toll (5)
    10,10,10,10,10,     // Dead Air (5)
    11,11,11,11,11,     // Blood Harvest (5)
    12,12,12,12,        // Cold Stream (4)
    13,13,              // The Last Stand (2)
    14,14,14,14,14,     // L4D1 No Mercy (5)
    15,15,15,15,15,     // L4D1 No Mercy VS (5)
    16,16,16,16,16,     // L4D1 Death Toll (5)
    17,17,17,17,17,     // L4D1 Death Toll VS (5)
    18,18,18,18,18,     // L4D1 Dead Air (5)
    19,19,19,19,19,     // L4D1 Dead Air VS (5)
    20,20,20,20,20,     // L4D1 Blood Harvest (5)
    21,21,21,21,21,     // L4D1 Blood Harvest VS (5)
    22,22,              // L4D1 Crash Course (2)
    23,23,23,           // L4D1 The Sacrifice (3)
};

// Maps where finale_vehicle_leaving fires and the plugin awards its escape bonus.
// The Passing (sacrifice mechanic), The Sacrifice, and Cold Stream have no rescue
// vehicle departure event and are marked false.
static const bool g_bMapIsFinal[] = {
    false,false,false,true,         // Dead Center
    false,false,false,              // The Passing
    false,false,false,false,true,   // Dark Carnival
    false,false,false,true,         // Swamp Fever
    false,false,false,false,true,   // Hard Rain
    false,false,false,false,true,   // The Parish
    false,false,false,              // The Sacrifice
    false,false,false,false,true,   // No Mercy
    false,true,                     // Crash Course
    false,false,false,false,true,   // Death Toll
    false,false,false,false,true,   // Dead Air
    false,false,false,false,true,   // Blood Harvest
    false,false,false,false,        // Cold Stream
    false,true,                     // The Last Stand
    false,false,false,false,true,   // L4D1 No Mercy
    false,false,false,false,true,   // L4D1 No Mercy VS
    false,false,false,false,true,   // L4D1 Death Toll
    false,false,false,false,true,   // L4D1 Death Toll VS
    false,false,false,false,true,   // L4D1 Dead Air
    false,false,false,false,true,   // L4D1 Dead Air VS
    false,false,false,false,true,   // L4D1 Blood Harvest
    false,false,false,false,true,   // L4D1 Blood Harvest VS
    false,true,                     // L4D1 Crash Course
    false,false,false,              // L4D1 The Sacrifice
};

// Theoretical max native Versus distance score for this map (sum across all 4 survivors).
// Populate with: debug_score m_iVersusDistancePerSurvivor after a perfect run, then sum
// the 4 per-survivor values. All zeros until measured in-game.
static const int g_iMapMaxNative[] = {
    500,600,700,800,     // Dead Center    // 2600
    500,600,700,         // The Passing    // 1800
    400,500,600,700,800, // Dark Carnival  // 3000
    500,600,700,800,     // Swamp Fever    // 2600
    400,500,600,700,800, // Hard Rain      // 3000
    400,500,600,700,800, // The Parish     // 3000
    500,600,700,         // The Sacrifice  // 1800
    400,500,600,700,800, // No Mercy       // 3000
    500,600,             // Crash Course   // 1100
    400,500,600,700,800, // Death Toll     // 3000
    400,500,600,700,800, // Dead Air       // 3000
    400,500,600,700,800, // Blood Harvest  // 3000
    500,600,700,800,     // Cold Stream    // 2600
    800,1000,            // The Last Stand // 1800
    // L4D1 entries copy their L4D2 counterparts' values (not measured on L4D1).
    400,500,600,700,800, // L4D1 No Mercy
    400,500,600,700,800, // L4D1 No Mercy VS
    400,500,600,700,800, // L4D1 Death Toll
    400,500,600,700,800, // L4D1 Death Toll VS
    400,500,600,700,800, // L4D1 Dead Air
    400,500,600,700,800, // L4D1 Dead Air VS
    400,500,600,700,800, // L4D1 Blood Harvest
    400,500,600,700,800, // L4D1 Blood Harvest VS
    500,600,             // L4D1 Crash Course
    500,600,700,         // L4D1 The Sacrifice
};

// --- Plugin globals -----------------------------------------------------------
ConVar g_hFinaleEscapeBonus;
ConVar g_hCatchupDisplay;
ConVar g_hLobbyVote;

// Set once a ReturnToLobby vote has been called this map so it isn't spammed every round.
bool g_bLobbyVoteCalled = false;

#define LOBBY_VOTE_DELAY 5.0

// Values for finale_escape_bonus_catchup_display.
#define CATCHUP_DISPLAY_NONE              0 // server console only
#define CATCHUP_DISPLAY_CHAT              1 // all chat
#define CATCHUP_DISPLAY_LOSING_TEAM       2 // chat to the losing team, console to the winning team
#define CATCHUP_DISPLAY_CONSOLE           3 // client consoles only
#define CATCHUP_DISPLAY_CHAT_AND_CONSOLE  4 // all chat + client consoles

// Bonuses are stored per half so both rounds are available when L4D_OnSetCampaignScores fires.
// m_bInSecondHalfOfRound == 0 -> first half  -> logical team A -> scoreA
// m_bInSecondHalfOfRound == 1 -> second half -> logical team B -> scoreB
int g_iBonusFirstHalf  = 0;
int g_iBonusSecondHalf = 0;

StringMap g_hMapLookup;    // map filename -> flat index into the data arrays above
int g_iCurrentMapIdx = -1; // set in OnMapStart; -1 = unrecognized/custom map
bool g_bCampaignIntroShown    = false;
// Incremented in L4D2_OnEndVersusModeRound_Post, which fires once per round (both halves).
// 1 = round 1 (top) just ended, 2 = round 2 (bottom) just ended -- i.e. the current map is
// fully complete. Reset to 0 in OnMapStart.
int g_iRoundsCompletedThisMap = 0;
// Value of g_iRoundsCompletedThisMap when the finale intro was last scheduled, so it shows
// once per half (round_start can fire more than once per round). -1 = not shown this map.
int g_iFinaleIntroShownRound = -1;
// True when the plugin was loaded mid-map (sm plugins reload, or a version update). Consumed
// by the first OnMapStart, which SourceMod calls right after OnPluginStart on a late load.
bool g_bLateLoad = false;

#define FINALE_INTRO_DELAY 10.0

#define CHAT_TAG "\x04[Finale Escape Bonus]\x01"
#define PLUGIN_VERSION "v6.8"

public Plugin myinfo =
{
    name = "L4D2 Finale Escape Bonus",
    author = "Nicholas Solin a.k.a. PatPeter",
    description = "Awards configurable bonus points to the correct Survivor team in Versus Mode.",
    version = PLUGIN_VERSION,
    url = ""
};

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
    g_bLateLoad = late;
    return APLRes_Success;
}

public void OnPluginStart()
{
    g_hFinaleEscapeBonus = CreateConVar("finale_escape_bonus_pct", "0.25", "Escape bonus per survivor as a fraction of the finale map's native score (0.25 = 25%; game adds 25 pts on top).", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    g_hCatchupDisplay = CreateConVar("finale_escape_bonus_catchup_display", "0", "Where to show the catch-up, campaign intro and finale intro messages (always logged to server console). 0 = nowhere, 1 = all chat, 2 = losing team's chat + winning team's consoles, 3 = client consoles only, 4 = all chat + client consoles.", FCVAR_NOTIFY, true, 0.0, true, 4.0);
    g_hLobbyVote = CreateConVar("finale_escape_bonus_lobby_vote", "1", "1 = call a ReturnToLobby vote (as a player on the trailing team) when a comeback is no longer possible. 0 = disabled.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    // Generate (if missing) and execute cfg/sourcemod/l4d2_finale_escape_bonus.cfg.
    // Must come after every CreateConVar so all ConVars are written to the file.
    AutoExecConfig(true, "l4d2_finale_escape_bonus");
    RegConsoleCmd("debug_score", Cmd_DebugScore, "Prints various game rule scores for debugging.");
    HookEvent("round_start", Event_RoundStart, EventHookMode_Post);
    HookEvent("finale_vehicle_leaving", Event_FinaleVehicleLeaving, EventHookMode_Post);
    BuildMapLookup();

    PrintToChatAll("%s Plugin loaded (%s).", CHAT_TAG, PLUGIN_VERSION);
}

public void OnPluginEnd()
{
    PrintToChatAll("%s Plugin unloaded (%s).", CHAT_TAG, PLUGIN_VERSION);
}

public void OnMapStart()
{
    g_iBonusFirstHalf        = 0;
    g_iBonusSecondHalf       = 0;
    g_bCampaignIntroShown    = false;
    g_iRoundsCompletedThisMap = 0;
    g_iFinaleIntroShownRound  = -1;
    g_bLobbyVoteCalled        = false;

    // Loaded mid-map: the round counter would restart at 0 even if the first half has
    // already been played. Recover it from the game's own half flag so the end of the
    // second half is still recognized (catch-up message, winner announcement).
    if (g_bLateLoad)
    {
        g_bLateLoad = false;
        if (GameRules_GetProp("m_bInSecondHalfOfRound"))
        {
            g_iRoundsCompletedThisMap = 1;
            g_iFinaleIntroShownRound  = 1; // this half's intro already ran before the reload
        }
    }

    char mapName[64];
    GetCurrentMap(mapName, sizeof(mapName));
    if (!g_hMapLookup.GetValue(mapName, g_iCurrentMapIdx))
        g_iCurrentMapIdx = -1;
}

void BuildMapLookup()
{
    g_hMapLookup = new StringMap();
    int total = sizeof(g_sMapIds);
    for (int i = 0; i < total; i++)
        g_hMapLookup.SetValue(g_sMapIds[i], i);
}

// Returns the maximum score either team can still earn on maps at or after fromMapIdx
// within campaign. Adds native distance score plus the plugin's finale bonus
// (4 survivors x ConVar value) for each finale map in range.
int GetMaxRemainingScore(int fromMapIdx, int campaign)
{
    int total = sizeof(g_sMapIds);
    int maxScore = 0;
    for (int i = fromMapIdx; i < total && g_iMapCampaign[i] == campaign; i++)
    {
        maxScore += g_iMapMaxNative[i];
        if (g_bMapIsFinal[i])
            maxScore += 4 * RoundToFloor(float(g_iMapMaxNative[i]) * g_hFinaleEscapeBonus.FloatValue);
    }
    return maxScore;
}

// Returns the 1-based position of the current map within its campaign (1 = first map).
int GetMapOrdinalInCampaign()
{
    int campaign = g_iMapCampaign[g_iCurrentMapIdx];
    int ordinal = 1;
    for (int i = g_iCurrentMapIdx - 1; i >= 0 && g_iMapCampaign[i] == campaign; i--)
        ordinal++;
    return ordinal;
}

// Writes the English ordinal suffix ("st"/"nd"/"rd"/"th") for n into buffer.
void GetOrdinalSuffix(int n, char[] buffer, int maxlen)
{
    int mod100 = n % 100;
    if (mod100 >= 11 && mod100 <= 13)
    {
        strcopy(buffer, maxlen, "th");
        return;
    }

    switch (n % 10)
    {
        case 1: strcopy(buffer, maxlen, "st");
        case 2: strcopy(buffer, maxlen, "nd");
        case 3: strcopy(buffer, maxlen, "rd");
        default: strcopy(buffer, maxlen, "th");
    }
}

// Prints whether the trailing team can still mathematically catch up given the
// maximum score available on all remaining maps in this campaign.
void CheckUnderdogCatchup(int scoreA, int scoreB, bool teamBDoneWithCurrentMap, bool isTopHalf)
{
    if (g_iCurrentMapIdx < 0)
        return;

    int deficit = scoreA > scoreB ? scoreA - scoreB : scoreB - scoreA;
    int campaign = g_iMapCampaign[g_iCurrentMapIdx];
    // Include the current map in remaining score until team B has actually finished it.
    int fromIdx = teamBDoneWithCurrentMap ? g_iCurrentMapIdx + 1 : g_iCurrentMapIdx;
    int maxRemaining = GetMaxRemainingScore(fromIdx, campaign);

    int ordinal = GetMapOrdinalInCampaign();
    char suffix[3];
    GetOrdinalSuffix(ordinal, suffix, sizeof(suffix));

    bool canCatchUp = deficit <= maxRemaining;
    char message[254];
    if (deficit == 0)
        Format(message, sizeof(message), "%s %s of the %d%s map. Teams are tied. Max remaining: \x04%d\x01.", CHAT_TAG,
            isTopHalf ? "Top" : "Bottom", ordinal, suffix, maxRemaining);
    else
        Format(message, sizeof(message), "%s %s of the %d%s map. %s Deficit: \x03%d\x01, Max remaining: \x04%d\x01.", CHAT_TAG,
            isTopHalf ? "Top" : "Bottom", ordinal, suffix,
            canCatchUp ? "Trailing team can still catch up." : "Comeback is no longer possible.",
            deficit, maxRemaining);

    // Always log to the server console, regardless of the display mode.
    char plain[254];
    strcopy(plain, sizeof(plain), message);
    StripChatColors(plain, sizeof(plain));
    PrintToServer("%s", plain);

    // Comeback impossible -> offer to end the campaign early. Skipped once the campaign is
    // already over (last map, both halves played) since there's nothing left to cut short.
    bool campaignOver = teamBDoneWithCurrentMap && IsLastMapOfCampaign();
    if (!canCatchUp && !campaignOver && g_hLobbyVote.BoolValue && !g_bLobbyVoteCalled)
    {
        g_bLobbyVoteCalled = true;
        CreateTimer(LOBBY_VOTE_DELAY, Timer_LobbyVote, GetPhysicalTeam(scoreA < scoreB ? 0 : 1), TIMER_FLAG_NO_MAPCHANGE);
    }

    // Players only see the catch-up message at the end of a full round (after the bottom
    // half). Between the halves the second team hasn't played the map yet, so the deficit is
    // misleading; it is only logged to the server console above.
    if (isTopHalf)
        return;

    switch (g_hCatchupDisplay.IntValue)
    {
        case CATCHUP_DISPLAY_CHAT:
            PrintToChatAll("%s", message);

        case CATCHUP_DISPLAY_LOSING_TEAM:
        {
            if (deficit == 0)
            {
                // Tie -- no losing team, so nobody gets it in chat; consoles only.
                PrintToConsoleAll("%s", plain);
                return;
            }

            // Losing team gets the "your team" message in chat, prefixed like say_team
            // with the team it was sent to; winning team gets the generic message in
            // their client console only.
            int losingPhysTeam = GetPhysicalTeam(scoreA < scoreB ? 0 : 1);
            int winningPhysTeam = GetPhysicalTeam(scoreA < scoreB ? 1 : 0);

            char teamMessage[254];
            Format(teamMessage, sizeof(teamMessage), "\x01%s %s %s of the %d%s map. %s Deficit: \x03%d\x01, Max remaining: \x04%d\x01.",
                losingPhysTeam == 2 ? "(Survivors)" : "(Infected)", CHAT_TAG,
                isTopHalf ? "Top" : "Bottom", ordinal, suffix,
                canCatchUp ? "Your team can still catch up!" : "Your team can no longer catch up.",
                deficit, maxRemaining);
            for (int i = 1; i <= MaxClients; i++)
            {
                if (!IsClientInGame(i) || IsFakeClient(i))
                    continue;

                int team = GetClientTeam(i);
                if (team == losingPhysTeam)
                    PrintToChat(i, "%s", teamMessage);
                else if (team == winningPhysTeam)
                    PrintToConsole(i, "%s", plain);
            }
        }

        case CATCHUP_DISPLAY_CONSOLE:
            PrintToConsoleAll("%s", plain);

        case CATCHUP_DISPLAY_CHAT_AND_CONSOLE:
        {
            PrintToChatAll("%s", message);
            PrintToConsoleAll("%s", plain);
        }
    }
}

// callvote is a client command, so the vote is issued as a human on the trailing team
// (falling back to any human if that team is empty). The caller auto-votes yes.
public Action Timer_LobbyVote(Handle timer, int losingPhysTeam)
{
    int caller = 0;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || IsFakeClient(i))
            continue;
        if (GetClientTeam(i) == losingPhysTeam)
        {
            caller = i;
            break;
        }
        if (caller == 0)
            caller = i;
    }

    if (caller == 0)
    {
        PrintToServer("[Finale Escape Bonus] Comeback impossible, but no human player to call a ReturnToLobby vote.");
        return Plugin_Stop;
    }

    PrintToServer("[Finale Escape Bonus] Comeback impossible -- calling ReturnToLobby vote as %N.", caller);
    PrintToChatAll("%s Comeback is no longer possible. Calling a vote to return to lobby.", CHAT_TAG);
    FakeClientCommand(caller, "callvote ReturnToLobby");
    return Plugin_Stop;
}

// Maps a logical team (0 = team A, 1 = team B) to its physical team index
// (2 = Survivors, 3 = Infected) based on m_bAreTeamsFlipped.
int GetPhysicalTeam(int logicalTeam)
{
    bool areTeamsFlipped = view_as<bool>(GameRules_GetProp("m_bAreTeamsFlipped"));
    if (logicalTeam == 0)
        return areTeamsFlipped ? 3 : 2;
    return areTeamsFlipped ? 2 : 3;
}

// Removes L4D2 chat color codes so a message reads cleanly in a console.
void StripChatColors(char[] buffer, int maxlen)
{
    ReplaceString(buffer, maxlen, "\x01", "");
    ReplaceString(buffer, maxlen, "\x03", "");
    ReplaceString(buffer, maxlen, "\x04", "");
    ReplaceString(buffer, maxlen, "\x05", "");
}

bool IsFirstMapOfCampaign()
{
    if (g_iCurrentMapIdx < 0) return false;
    return (g_iCurrentMapIdx == 0 || g_iMapCampaign[g_iCurrentMapIdx - 1] != g_iMapCampaign[g_iCurrentMapIdx]);
}

bool IsLastMapOfCampaign()
{
    if (g_iCurrentMapIdx < 0) return false;
    int next = g_iCurrentMapIdx + 1;
    int total = sizeof(g_sMapIds);
    return (next >= total || g_iMapCampaign[next] != g_iMapCampaign[g_iCurrentMapIdx]);
}

public void Event_RoundStart(Event event, const char[] name, bool dontBroadcast)
{
    if (g_iCurrentMapIdx < 0)
        return;

    // Finale intro: once per half, delayed so loading players see it.
    if (g_bMapIsFinal[g_iCurrentMapIdx] && g_iFinaleIntroShownRound != g_iRoundsCompletedThisMap)
    {
        g_iFinaleIntroShownRound = g_iRoundsCompletedThisMap;
        CreateTimer(FINALE_INTRO_DELAY, Timer_FinaleIntro, _, TIMER_FLAG_NO_MAPCHANGE);
    }

    if (g_bCampaignIntroShown || !IsFirstMapOfCampaign())
        return;

    g_bCampaignIntroShown = true;

    int campaign = g_iMapCampaign[g_iCurrentMapIdx];
    int total = sizeof(g_sMapIds);
    int firstIdx = g_iCurrentMapIdx;
    while (firstIdx > 0 && g_iMapCampaign[firstIdx - 1] == campaign)
        firstIdx--;

    int nativeTotal = 0;
    int bonusTotal  = 0;
    for (int i = firstIdx; i < total && g_iMapCampaign[i] == campaign; i++)
    {
        nativeTotal += g_iMapMaxNative[i];
        if (g_bMapIsFinal[i])
            bonusTotal += 4 * RoundToFloor(float(g_iMapMaxNative[i]) * g_hFinaleEscapeBonus.FloatValue);
    }

    char message[254];
    Format(message, sizeof(message), "%s Max campaign score: \x04%d\x01 pts (%d map + %d escape bonus)", CHAT_TAG,
        nativeTotal + bonusTotal, nativeTotal, bonusTotal);
    ShowMessage(message);
}

// Shows a message according to finale_escape_bonus_catchup_display and always logs it to the
// server console. There is no losing team for a message like this, so the losing-team mode
// sends it to client consoles only: in that mode chat is reserved for the losing team's
// end-of-round message.
void ShowMessage(const char[] message)
{
    char plain[254];
    strcopy(plain, sizeof(plain), message);
    StripChatColors(plain, sizeof(plain));
    PrintToServer("%s", plain);

    switch (g_hCatchupDisplay.IntValue)
    {
        case CATCHUP_DISPLAY_CHAT:
            PrintToChatAll("%s", message);

        case CATCHUP_DISPLAY_LOSING_TEAM, CATCHUP_DISPLAY_CONSOLE:
            PrintToConsoleAll("%s", plain);

        case CATCHUP_DISPLAY_CHAT_AND_CONSOLE:
        {
            PrintToChatAll("%s", message);
            PrintToConsoleAll("%s", plain);
        }
    }
}

// Explains the finale escape bonus at the start of each half of a finale map.
public Action Timer_FinaleIntro(Handle timer)
{
    if (g_iCurrentMapIdx < 0 || !g_bMapIsFinal[g_iCurrentMapIdx])
        return Plugin_Stop;

    int bonusPerSurvivor = RoundToFloor(float(g_iMapMaxNative[g_iCurrentMapIdx]) * g_hFinaleEscapeBonus.FloatValue);
    if (bonusPerSurvivor <= 0)
        return Plugin_Stop;

    char message[254];
    Format(message, sizeof(message), "%s Finale! Each survivor who escapes in the rescue vehicle earns \x04%d\x01 bonus points (\x04%d\x01 if all 4 escape).", CHAT_TAG,
        bonusPerSurvivor, 4 * bonusPerSurvivor);
    ShowMessage(message);
    return Plugin_Stop;
}

// Always printed to all chat, ignoring finale_escape_bonus_catchup_display: on the last map the
// escape bonus is applied in the same SetCampaignScores call that ends the campaign, so players
// get no chance to see the adjusted totals on the scoreboard. This is the only reliable
// announcement of who actually won.
void AnnounceWinner(int scoreA, int scoreB)
{
    if (scoreA == scoreB)
    {
        PrintToChatAll("%s Campaign over - tie! Final score: %d - %d", CHAT_TAG, scoreA, scoreB);
        return;
    }

    bool teamAWins = scoreA > scoreB;
    int winningPhysTeam = GetPhysicalTeam(teamAWins ? 0 : 1);

    int winScore  = teamAWins ? scoreA : scoreB;
    int loseScore = teamAWins ? scoreB : scoreA;

    PrintToChatAll("%s Campaign over! Final score: %d - %d", CHAT_TAG,  winScore, loseScore);

    char playerList[512];
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || IsFakeClient(i)) continue;
        if (GetClientTeam(i) != winningPhysTeam) continue;

        char playerName[MAX_NAME_LENGTH];
        GetClientName(i, playerName, sizeof(playerName));
        if (playerList[0] != '\0')
            StrCat(playerList, sizeof(playerList), ", ");
        StrCat(playerList, sizeof(playerList), playerName);
    }

    if (playerList[0] != '\0')
        PrintToChatAll("%s Winners (%d pts): %s", CHAT_TAG, winScore, playerList);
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
        PrintToServer("[Finale Escape Bonus] No survivors escaped.");
        return;
    }

    int bonusPerSurvivor = RoundToFloor(float(g_iMapMaxNative[g_iCurrentMapIdx]) * g_hFinaleEscapeBonus.FloatValue);
    int bonus = survivorCount * bonusPerSurvivor;
    int isSecondHalf = GameRules_GetProp("m_bInSecondHalfOfRound");

    if (isSecondHalf == 0)
        g_iBonusFirstHalf = bonus;
    else
        g_iBonusSecondHalf = bonus;

    PrintToChatAll("%s Survivors escaped: %d. Finale bonus stored: %d (half: %d)", CHAT_TAG,
        survivorCount, bonus, isSecondHalf);
}

// Fired by left4dhooks when CTerrorGameRules::SetCampaignScores is called (after the 2nd half).
// scoreA/scoreB are passed by reference -- returning Plugin_Changed commits our modifications.
// This fires inside CDirectorVersusMode::EndVersusModeRound, before scores are committed and
// before the scoreboard is displayed, so both the winner determination and display are correct.
public Action L4D_OnSetCampaignScores(int &scoreA, int &scoreB)
{
    Action result = Plugin_Continue;

    if (g_iBonusFirstHalf != 0 || g_iBonusSecondHalf != 0)
    {
        scoreA += g_iBonusFirstHalf;
        scoreB += g_iBonusSecondHalf;

        PrintToChatAll("%s Applied finale bonus - Team A: +%d, Team B: +%d", CHAT_TAG,
            g_iBonusFirstHalf, g_iBonusSecondHalf);

        g_iBonusFirstHalf  = 0;
        g_iBonusSecondHalf = 0;
        result = Plugin_Changed;
    }

    return result;
}

// Fired by left4dhooks once per round (both halves), after all score calculations for that
// round are complete -- including our L4D_OnSetCampaignScores bonus application above, since
// SetCampaignScores runs as part of EndVersusModeRound's score calculations. This is the
// reliable "a round just ended" signal that L4D_OnSetCampaignScores itself cannot provide (it
// only fires once, at the true end of round 2).
public void L4D2_OnEndVersusModeRound_Post()
{
    if (g_iCurrentMapIdx < 0)
        return;

    g_iRoundsCompletedThisMap++;
    bool teamBDoneWithCurrentMap = g_iRoundsCompletedThisMap >= 2;
    bool isTopHalf = g_iRoundsCompletedThisMap == 1;

    int scores[2];
    L4D2_GetVersusCampaignScores(scores);

    CheckUnderdogCatchup(scores[0], scores[1], teamBDoneWithCurrentMap, isTopHalf);

    if (teamBDoneWithCurrentMap && IsLastMapOfCampaign())
        AnnounceWinner(scores[0], scores[1]);
}

public Action Cmd_DebugScore(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, "[Finale Escape Bonus] Usage: sm_debug_score m_iSurvivorScore/m_iCampaignScore/m_iChapterScore/m_iChapterDamage/m_iScavengeTeamScore/m_iScavengeMatchScore/m_flTeamRoundTime/m_iVersusDistancePerSurvivor/m_iVersusSurvivorDeathDistance/m_iVersusSurvivalMultiplier/m_iVersusDefibsUsed/m_bInIntro/m_flRoundStartTime/m_flRoundEndTime/m_flAccumulatedTime/m_nRoundNumber/m_nRoundLimit/m_iWinningTeamNumber/m_flTeamBestRoundTime/m_flRoundDuration/m_nScavengeItemsRemaining/m_nScavengeItemsGoal/m_bAreTeamsFlipped/m_bInSecondHalfOfRound/m_bIsTransitioningToNextMap/m_bIsVersusVoteRestarting/m_iSacrificeEscapees");
        return Plugin_Handled;
    }

    char propName[64];
    GetCmdArg(1, propName, sizeof(propName));

    PrintToServer("[Finale Escape Bonus] Fetching GameRules property: %s", propName);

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

    PrintToServer("[Finale Escape Bonus] Debugging of %s complete.", propName);
    return Plugin_Handled;
}

void DebugPrintProp(const char[] propName, int count)
{
    for (int i = 0; i < count; i++)
    {
        int value = GameRules_GetProp(propName, 4, i);
        PrintToServer("[Finale Escape Bonus] %s[%d] = %d", propName, i, value);
    }
}

void DebugPrintPropFloat(const char[] propName, int count)
{
    for (int i = 0; i < count; i++)
    {
        float value = GameRules_GetPropFloat(propName, i);
        PrintToServer("[Finale Escape Bonus] %s[%d] = %f", propName, i, value);
    }
}
