local Theme = {}
local Data = Studio.Data

Theme.Fallback = {
    Name = "Fallback",
    Description = "Fallback theme",
    Palette = {
        Outline = "#35335C",
        Text = "#FFFFFF",
        Background = "#FF00FF",
        Primary = "#000000",
        Secondary = "#000000",
        Warning = "#FFE75D",
        Error = "#FF3094",
        SelectionColor = "#2E3AC0",
        UseStudioFont = true
    }
}

function Theme.Init()
    Theme.CurrentTheme = "Default"
    Theme.Config = nil

    Theme.Changed = Signal:New("ThemeChanged")
    
    local Themed = Data.Configuration.Get("Theme")
    Theme:SetCurrentTheme(Themed)
end

function Theme:GetThemeProperties()
    return {
        "BackgroundColor",
        "ForegroundColor",
        "OutlineColor",
        "Gradient"
    }
end

function Theme:GetCurrentTheme()
    return self.CurrentTheme
end

function Theme:SetupThemeConfig()
    local Palette = self.Config.Palette

    -- Convert raw palette data into readable strings
    for i,v in pairs(Palette) do
        -- TODO: This is dumb, as should have a lookup table for conversions like everything else here
        if type(v) == "string" and string.sub(v,1,1) == "#" then
            Palette[i] = Color.FromHex(v)
        end
    end

    -- Create gradient palette
    Palette.BackGradient = GradientSequence.NewSequence({ GradientSequence.NewKey(1,Palette.Background), GradientSequence.NewKey(0.4,Palette.Background), GradientSequence.NewKey(0,Palette.Secondary) },math.rad(90))
end

function Theme:SetCurrentTheme(NewTheme)
    self.CurrentTheme = NewTheme

    print(self.CurrentTheme)

    self.Config = table.clone(Data.Manager.Get("Themes", self.CurrentTheme) or self.Fallback)

    self:SetupThemeConfig()
    self.Changed:Invoke()
end

function Theme:GetPaletteIndex()
    return {
        "Outline",
        
        "Primary",
        "Secondary",
        "Background",
        "BackGradient",

        "Selecting",
        "Warning",
        "Error",
        "SelectionColor",
    }
end

function Theme:GetPalette()
    return Theme.Config.Palette
end

return Theme