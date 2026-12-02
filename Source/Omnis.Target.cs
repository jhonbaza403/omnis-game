using UnrealBuildTool;

public class OmnisTarget : TargetRules
{
    public OmnisTarget(TargetInfo Target) : base(Target)
    {
        Type = TargetType.Game;
        DefaultBuildSettings = BuildSettingsVersion.V5;
        ExtraModuleNames.Add("Omnis");
    }
}
