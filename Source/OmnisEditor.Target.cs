using UnrealBuildTool;

public class OmnisEditorTarget : TargetRules
{
    public OmnisEditorTarget(TargetInfo Target) : base(Target)
    {
        Type = TargetType.Editor;
        DefaultBuildSettings = BuildSettingsVersion.V5;
        ExtraModuleNames.Add("Omnis");
    }
}
