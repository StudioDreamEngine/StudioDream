local Theme = {}

function Theme.Init()
    Theme.CurrentTheme = nil
end

function Theme:GetCurrentTheme()
    return self.CurrentTheme
end

return Theme