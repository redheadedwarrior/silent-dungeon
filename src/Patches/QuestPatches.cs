using Game;
using HarmonyLib;

namespace SilentDungeon.Patches;

[HarmonyPatch(typeof(QuestManager), nameof(QuestManager.ActivateQuests))]
internal static class QuestPatches
{
    private static bool Prefix()
    {
        if (!Plugin.NoHeroQuests.Value)
            return true;
        Plugin.Trace("Blocked hero quest activation.");
        return false;
    }
}
