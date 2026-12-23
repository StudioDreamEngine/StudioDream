local Things = Runtime.Things

-- using @module here gives the lua language server a base type to use!
---@class TextInput: Text
local TextInput = Things.Extend("Text")
local InputService = Runtime.Services.Service("InputService") ---@class InputService

function TextInput:new()
    TextInput.super.new(self)

    self.Hovering = false

    self.InputActive = false

    self.Text = ""
    self.Placeholder = "Placeholder" -- TODO
    self.PlaceholderActive = false

    self.Multiline = false

    self.ClearWhenFocus = false
    self.SinkHovering = true

    self.FocusEnd = Signal:New("TextInputFocus_End")
    self.FocusStart = Signal:New("TextInputFocus_Start")
    self.Typed = Signal:New("TextInput_Typed")
    
    self.KeyEvent = InputService.KeyEvent:Connect(function(IsDown, Key)
        if (IsDown) then
            if (not self.InputActive) then return end

            if (Key == Enum.InputCode.Enter) then
                if InputService:KeyDown(Enum.InputCode.LeftShift) and self.Multiline then
                    self.RenderClass:HandleKey(Enum.ControlCode.LineBreak)
                else
                    self:StopFocus(true)
                end
            elseif (Key == Enum.InputCode.Backspace) then
                self.RenderClass:HandleKey(Enum.ControlCode.Backspace)
            elseif (Key == Enum.InputCode.LeftArrow) or (Key == Enum.InputCode.RightArrow) then
                self.RenderClass:HandleKey(Enum.ControlCode.Horizontal, (Key == Enum.InputCode.LeftArrow) and -1 or 1)
            elseif (Key == Enum.InputCode.UpArrow) or (Key == Enum.InputCode.DownArrow) then
                self.RenderClass:HandleKey(Enum.ControlCode.Vertical, (Key == Enum.InputCode.DownArrow) and 1 or -1)
            end
        else
            self.RenderClass:HandleKey(Enum.ControlCode.End)
        end
    end)

    self.FocusStart:Connect(function()
        if self.ClearWhenFocus then
            self:SetText("")
        end
    end)

    self.InputEvent = LoveEvents.TextInput:Connect(function(Key)
        if (not self.InputActive or not self:IsVisible()) then return end

        self.RenderClass:_HandleKey(Enum.ControlCode.Key, Key)
    end)

    self.StopFocusEvent = InputService.MouseEvent:Connect(function(IsDown)
        if not IsDown then return end
        if not self.Active then return end

        if not self.Hovering and self.RenderClass.Focused then
            self:StopFocus()
        end
    end, Enum.MouseButton.LeftClick)

    self.StartFocusEvent = Runtime.InterfaceManager.ClickProcess:Connect(function()
        if not self.Active then return end
        
        if self.Hovering then
            self:StartFocus()
        end
    end)
end

function TextInput:OnReady()
    self.RenderClass = Runtime.Nodes.Create("Input", self) ---@class InputRender
end

function TextInput:Draw()
    self.TextColorMultiplier = self.RenderClass.PlaceholderActive and 0.5 or 1

    TextInput.super.Draw(self)
end

function TextInput:StartFocus()
    if not self.Active then return end

    Runtime.InterfaceManager.AddToProcessment(self.UUID)

    self.FocusStart:Invoke()
    self.InputActive = true

    self.RenderClass:ToggleFocus(self.InputActive, self.DisplayUI.MousePosition - self.AbsolutePosition)
end

function TextInput:StopFocus(IsEnter)
    if not self.Active then return end

    Runtime.InterfaceManager.RemoveToProcessment(self.UUID)

    if self.InputActive then self.FocusEnd:Invoke(IsEnter) end -- sorta hack
    
    self.InputActive = false

    self.RenderClass:ToggleFocus(self.InputActive)
end

function TextInput:DefineAPI()
    TextInput.super.DefineAPI(self)

    self.Proxy.Icon("TextInput")
    self.Proxy.Property("string Placeholder","boolean Multiline")
    self.Proxy.Group("Input","Multiline")
    self.Proxy.Group("Text", "Placeholder")
    self.Proxy.MakeCreatable()
end

function TextInput:SetPlaceholder(NewPlaceholder)
    self.Placeholder = NewPlaceholder
    self.RenderClass.Placeholder = NewPlaceholder

    self.RenderClass:UpdateText(self.Text)
end

function TextInput:SetText(Text)
    TextInput.super.SetText(self, Text)

    self.Typed:Invoke(self.Text)
end

function TextInput:ProcessInvalidations()
    TextInput.super.ProcessInvalidations(self)
end

function TextInput:OnInitalParent(NewParent)
    TextInput.super.OnInitalParent(self, NewParent)
    Runtime.InterfaceManager.RegisterButton(self.UUID)
end

function TextInput:OnRemove()
    if self.InputActive then
        self:StopFocus()
    end
    

    self.KeyEvent:Disconnect()
    self.FocusEnd:DisconnectAll()
    self.FocusStart:DisconnectAll()
    self.Typed:DisconnectAll()
    self.StartFocusEvent:Disconnect()
    self.StopFocusEvent:Disconnect()
    
    Runtime.InterfaceManager.UnregisterButton(self.UUID)
    TextInput.super.OnRemove(self)
end

function TextInput:Update(dt)
    TextInput.super.Update(self, dt)

    self.RenderClass:HandleHold()
end

return TextInput