using System.Collections.Generic;
using System.Linq;
using System.Reflection;
using Game;
using HarmonyLib;

namespace SilentDungeon.Patches;

// Barks: short voiced one-liners
[HarmonyPatch]
internal static class BarkPatches
{
    private static IEnumerable<MethodBase> TargetMethods() =>
        AccessTools.GetDeclaredMethods(typeof(TalkSystem))
            .Where(m => m.Name == nameof(TalkSystem.TriggerBark));

    private static bool Prefix()
    {
        if (!Plugin.NoBarks.Value)
            return true;
        Plugin.Trace("Blocked bark.");
        return false;
    }
}

// Automatic talks: conversations that open on their own
[HarmonyPatch]
internal static class AutomaticTalkPatches
{
    private static IEnumerable<MethodBase> TargetMethods() =>
        AccessTools.GetDeclaredMethods(typeof(TalkSystem))
            .Where(m => m.Name == nameof(TalkSystem.ShowAutomaticTalk));

    private static bool Prefix()
    {
        if (!Plugin.NoAutomaticTalks.Value)
            return true;
        Plugin.Trace("Blocked automatic talk.");
        return false;
    }
}

// Assigned talks: conversations started by interacting with a character
[HarmonyPatch(typeof(TalkSystem), nameof(TalkSystem.AssignTalk))]
internal static class AssignedTalkPatches
{
    private static bool Prefix()
    {
        if (!Plugin.NoAssignedTalks.Value)
            return true;
        Plugin.Trace("Blocked talk assignment.");
        return false;
    }
}
