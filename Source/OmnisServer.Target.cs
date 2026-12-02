using UnrealBuildTool;

public class OmnisServerTarget : TargetRules
{
    public OmnisServerTarget(TargetInfo Target) : base(Target)
    {
        Type = TargetType.Server;
        DefaultBuildSettings = BuildSettingsVersion.V5;
        ExtraModuleNames.Add("Omnis");
    }
}
