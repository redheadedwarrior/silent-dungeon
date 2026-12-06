using BepInEx;
using BepInEx.Configuration;
using BepInEx.Logging;
using BepInEx.Unity.IL2CPP;
using HarmonyLib;

namespace SilentDungeon;

[BepInPlugin(Guid, Name, Version)]
public class Plugin : BasePlugin
{
    public const string Guid = "silentdungeon";
    public const string Name = "Silent Dungeon";
    public const string Version = "0.1.0";

    internal static ManualLogSource Logger;

    internal static ConfigEntry<bool> SkipCinematics;
    internal static ConfigEntry<bool> NoBarks;
    internal static ConfigEntry<bool> NoAutomaticTalks;
    internal static ConfigEntry<bool> NoAssignedTalks;
    internal static ConfigEntry<bool> NoHeroQuests;
    internal static ConfigEntry<bool> VerboseLogging;

    public override void Load()
    {
        Logger = Log;

        SkipCinematics = Config.Bind("Silence", "SkipCinematics", true,
            "Skip every cinematic the game allows to be skipped (intro, station arrivals, boss intros, story videos).");
        NoBarks = Config.Bind("Silence", "NoBarks", true,
            "Heroes and NPCs no longer make one liners (text and voice) during runs or in the Saloon.");
        NoAutomaticTalks = Config.Bind("Silence", "NoAutomaticTalks", true,
            "Block conversations that open on their own (the dialogue panel with portraits).");
        NoAssignedTalks = Config.Bind("Silence", "NoAssignedTalks", true,
            "Characters no longer get a conversation to start when you interact with them (the talk markers in the Saloon). " +
            "Conversations tied to meta progression will not happen, so their rewards will not unlock.");
        NoHeroQuests = Config.Bind("Silence", "NoHeroQuests", false,
            "Disable the per hero story quests. Off by default: those quests unlock rewards.");
        VerboseLogging = Config.Bind("Debug", "VerboseLogging", false,
            "Log every blocked bark, talk and skipped cinematic to the BepInEx console.");

        new Harmony(Guid).PatchAll(typeof(Plugin).Assembly);
        Log.LogInfo($"{Name} {Version} loaded.");
    }

    internal static void Trace(string message)
    {
        if (VerboseLogging.Value)
            Logger.LogInfo(message);
    }
}
