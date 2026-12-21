---@class InputRender: TextRender
local Input = Runtime.Nodes.Get("Text"):extend()

--[[
    My idea is that:
        The InputRender object handles the rendering and other general stuff for the text input,
        while TextInput handles the maintaining of the state and input events
]]

-- TODO: Make placeholder text a part of this class
function Input:new(TextInput)
    Input.super.new(self)

    self.Cursor = {
        Line = 1,
        PixelPosition = 0,
        CharPosition = 0
    }

    self.TextInput = TextInput ---@class TextInput

    self.BlinkTick, self.BlinkOn = 0, false
    self.Held = {
        Key = nil,
        Time = 0,
        Repeat = 0
    }

    self.Focused = false
end

function Input:GetPosition()
    return self.Cursor.CharPosition
end

-- Find a the nearest cursor point in the current line
function Input:CharacterAtPixelPos(PixelPosition, Line)
    local AllWidths = {}

    for CharacterIndex = 1, #Line do
        local Character = string.sub(Line, 0, CharacterIndex)
        local Width = self:GetWidth(Character)

        table.insert(AllWidths, {
            Index = CharacterIndex,
            Width = Width
        })

        if PixelPosition <= Width then
            break
        end
    end

    --[[
        Once we have every width, we then need to compare
        
        Last width: end of closest character to right
        Second-Last width: end of closest character to left
    ]]

    local SecondLast = AllWidths[#AllWidths - 1]
    local Last = AllWidths[#AllWidths]

    if (not SecondLast) then
        return Last.Index, Last.Width
    end

    local HalfWay = (SecondLast.Width + Last.Width) / 2

    if PixelPosition > HalfWay then
        return Last.Index, Last.Width
    else
        return SecondLast.Index, SecondLast.Width
    end
end

function Input:CharacterAtRenderPos(Position)
    local CurrentLine, Line = 0, ""
    local CurrentPosition = 0

    for LineIndex, LineString in pairs(self.Lines.Lines) do
        local LineY = (LineIndex-1)*self.Lines.Height

        if LineY+self.Lines.Height > Position.Y then
            CurrentLine, Line = LineIndex, LineString
            self.Cursor.Line = CurrentLine
            self.Cursor.PixelPosition = self:GetWidth(LineString)
            self.Cursor.CharPosition = #LineString

            break
        end

        CurrentPosition = CurrentPosition + #LineString
    end

    local Length, PixelPosition = self:CharacterAtPixelPos(Position.X, Line)

    if Length then
        CurrentPosition = CurrentPosition + Length
        self.Cursor.PixelPosition = PixelPosition
        self.Cursor.CharPosition = CurrentPosition
    end
    
    self:RefreshBlinkCursor(true)
end

-- Returns the new text and cursor position depending on the character
function Input:GetNew(Backspace, Character)
    local CurrentPos = self:GetPosition()

    local PostText = string.sub(self.Text, CurrentPos+1, -1)

    if Backspace then
        if CurrentPos < 1 then CurrentPos = 1 end

        return string.sub(self.Text, 0, CurrentPos-1)..PostText, CurrentPos - 1
    else
        return string.sub(self.Text, 0, CurrentPos)..Character..PostText, CurrentPos + 1
    end
end

function Input:ChangePositionBy(By)
    self:ChangePosition(self.Cursor.CharPosition + By)
end

function Input:ChangePosition(To)
    self.Cursor.QueuedPosition = To
end

function Input:ToggleFocus(Focus, MousePosition)
    self.Focused = Focus

    if Focus then
        local Offset = MousePosition * self.Lines.Scale - self.OffsetPosition
        self:ChangePosition(self:CharacterAtRenderPos(Offset))
    end
end

function Input:HandleKey(Control, Key)
    assert(Control ~= Enum.ControlCode.Key, "Use the internal _HandleKey function for any typing keys")

    if Control == Enum.ControlCode.End then
        self.Held.Key = nil
        return
    else
        self.Held.Time = GlobalTick
        self.Held.Control = Control
        self.Held.Key = Key
    end

    self:_HandleKey(Control, Key)
end

function Input:_HandleKey(Control, Key)
    if Control == Enum.ControlCode.Horizontal then
        self:ChangePositionBy(Key)
        return
    elseif Control == Enum.ControlCode.Vertical then
        local TargetLine = math.clamp(self.Cursor.Line + Key, 1, #self.Lines.Lines)

        -- Get where the cursor should be on the line
        local LineString = self.Lines.Lines[TargetLine]

        local Length, PixelPosition = self:CharacterAtPixelPos(self.Cursor.PixelPosition, LineString)
        print(Length, PixelPosition)

        local CurrentPosition = 0

        for LineIndex, LineString in pairs(self.Lines.Lines) do
            if LineIndex == TargetLine then
                break
            end

            CurrentPosition = CurrentPosition + #LineString
        end

        self.Cursor.Line = TargetLine
        self.Cursor.CharPosition = CurrentPosition + Length
        self.Cursor.PixelPosition = PixelPosition

        self:RefreshBlinkCursor(true)
        return
    end

    local Text, Pos = self:GetNew(Control == Enum.ControlCode.Backspace, Key)

    self.TextInput:SetText(Text)
    self:ChangePosition(Pos)
end

function Input:HandleHold()
    if (not self.Held.Key) or (GlobalTick - self.Held.Time < 0.5) then return end

    if (GlobalTick - self.Held.Repeat) > 0.04 then
        self.Held.Repeat = GlobalTick

        self:_HandleKey(self.Held.Control, self.Held.Key)
    end
end

-- Get the current line based off a position in the text
function Input:GetLineFromPosition(Position)
    if (Position == 0) then return 1, "" end -- dumb hack

    local Total = 0
    local Line, Character = 0, ""

    local GotLine = false

    -- idk if this is optimized
    for LineI, SingleLine in pairs(self.Lines.Lines) do
        for CharacterI = 1, #SingleLine do
            Total = Total + 1
            
            if Total >= Position then
                Line = LineI
                Character = string.sub(SingleLine, 0, CharacterI)
                GotLine = true

                break
            end
        end

        if GotLine then break end
    end

    return Line, Character
end

function Input:UpdateCursor()
    if (not self.Focused) then return end

    local CursorBench = Profiler.Benchmark("Update Cursor")

    self.Cursor.CharPosition = math.clamp(self.Cursor.CharPosition, 0, #self.ContentText)

    local Line, Character = self:GetLineFromPosition(self.Cursor.CharPosition)

    self.Cursor.Line = Line
    self.Cursor.PixelPosition = self:GetWidth(Character)

    CursorBench.End()
end

function Input:GetWidth(Text, Sub)
    return self.RenderFont:getWidth(Sub and string.sub(Text, 1, Sub) or Text)
end

function Input:RefreshBlinkCursor(Toggle)
    self.BlinkTick = GlobalTick
    self.BlinkOn = Toggle
end

function Input:Render()
    if self.Cursor.QueuedPosition then
        self.Cursor.CharPosition = self.Cursor.QueuedPosition
        self.Cursor.QueuedPosition = nil

        self:UpdateCursor()
        self:RefreshBlinkCursor(true)
    end

    if self.Focused then
        --print(self.Cursor)
    end

    Input.super.Render(self)

    if (GlobalTick - self.BlinkTick) > 0.5 then
        self:RefreshBlinkCursor(not self.BlinkOn)
    end
end

function Input:RenderLine(Index, Line)
    Input.super.RenderLine(self, Index, Line)

    if (Index+1 == self.Cursor.Line) and self.Focused and self.BlinkOn then
        love.graphics.pushAll()

        local r,g,b = love.graphics.getColor()
        love.graphics.setColor(r,g,b,0.5)

        love.graphics.rectangle("fill", self.Cursor.PixelPosition, 0, 2, self.Lines.Height)

        love.graphics.pop()
    end
end

return Input