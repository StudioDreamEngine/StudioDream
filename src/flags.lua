return {
    Target = "StudioOld", -- What this build's functionality should be, disables studio component if "ClientRuntime", enables studio if "Editor"
    Verbose = false,
    DebugDraw = false,
    ExternalOutput = true,
    Independent = false, -- Simply means that we should treat StudioDream as if it is running a built project, When true, the only project that can be loaded is the project packaged with the build.
    TargetProject = nil,
    ProfileCapture = false,
    AlwaysCrash = false,
    SecondRun = false,
    ShowDeprecations = false
}