using Game;
using HarmonyLib;

namespace SilentDungeon.Patches;

[HarmonyPatch(typeof(CinematicSystem))]
internal static class CinematicPatches
{
    [HarmonyPostfix]
    [HarmonyPatch(nameof(CinematicSystem.UpdateSystem))]
    private static void AfterUpdate(CinematicSystem __instance)
    {
        if (!Plugin.SkipCinematics.Value)
            return;

        __instance.DebugSkipAllCinematics = true;

        if (__instance.CanBeSkipped())
        {
            Plugin.Trace("Skipping cinematic.");
            __instance.SkipCurrentCinematic(true);
        }
    }
}
