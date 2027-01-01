-- Clonable constants for vector2
local Constant = {
    xAxis = {1,0},
    yAxis = {0,1},
    zero = {0,0},
    one = {1,1}
}

---@class Vector2
local Methods = {
    Type = "Vector2"
}

function Methods:Lerp(SecondVector, Alpha)
    return Vector2.new(math.lerp(self.X, SecondVector.X, Alpha),math.lerp(self.Y, SecondVector.Y, Alpha))
end

function Methods:Copy()
    return Vector2.new(self.X,self.Y)
end

function Methods:Dot(SecondVector)
    return (self.X * SecondVector.X) + (self.Y * SecondVector.Y)
end

-- Return the simple version of the vector2, Useful for serialization
function Methods:Simple()
    return {
        X = self.X, 
        Y = self.Y,
        Type = "SimpleVector2",
        Simple = true
    }
end

-- for some reason __eq isnt working
function Methods:Is(SecondVector)
    return (self.X == SecondVector.X) and (self.Y == SecondVector.Y)
end

function Methods:Magnitude()
    return math.sqrt(self.X*self.X + self.Y*self.Y)
end

function Methods:Unit()
    return Vector2.new(self.X/Methods:Magnitude(),self.Y/Methods:Magnitude())
end

function Methods:Opposing()
    return Vector2.one - self
end

-- Return the sum of all axises, useful for getting the value of one axis if all other axises should be zero
function Methods:Axis()
    return (self.X + self.Y)
end

function Methods:Round()
    return Vector2.new(math.round(self.X),math.round(self.Y))
end

function Methods:Abs()
    return Vector2.new(math.abs(self.X),math.abs(self.Y))
end

-- hopefully asserting types each time here isnt too big of a memory or time issue
local Meta = { -- I have no idea how to organize this mess
    __index = function(self, key)
		if key == "X" then
			return self[1]
		elseif key == "Y" then
			return self[2]
		else
			return rawget(Methods, key)
		end
	end,
	
	__newindex = function(self, key, value)
		if key == "X" then
			rawset(self, 1, value)
		elseif key == "Y" then
			rawset(self, 2, value)
		end
	end,

    __unm = function (t)
        return Vector2.new(-t[1],-t[2])
    end,
    -- TODO: Remove?
    __eq = function (t1, t2)
        return (t1[1] == t2[1]) and (t1[2] == t2[2])
    end,
    __add = function (t1, t2)
        assert(Utils.TypeOf(t2) == "Vector2" or Utils.TypeOf(t2) == "number","Tried to add Vector2 with ".. Utils.TypeOf(t2) .." invalid type")
        if type(t1) == "number" then
            return Vector2.new(t1 + t2[1], t1 + t2[2])
        elseif type(t2) == "number" then
            return Vector2.new(t1[1] + t2, t1[2] + t2)
        else
            Utils.AssertTypes({t1,t2}, "Vector2")
            return Vector2.new(t1[1] + t2[1], t1[2] + t2[2])
        end
    end,
    __sub = function (t1, t2)
        assert(Utils.TypeOf(t2) == "Vector2" or Utils.TypeOf(t2) == "number","Tried to subtract Vector2 with ".. Utils.TypeOf(t2) .." invalid type")
        if type(t2) == "number" then
            return Vector2.new(t1[1] - t2, t1[2] - t2)
        elseif type(t1) == "number" then
            return Vector2.new(t1 - t2[1], t1 - t2[2])
        else
            Utils.AssertTypes({t1,t2}, "Vector2")
            return Vector2.new(t1[1] - t2[1], t1[2] - t2[2])
        end
    end,
    __tostring = function (t)
        return math.dotround(t[1])..", "..math.dotround(t[2])
    end,
    __mul = function (t1, t2)
        t2 = t2 or 1
        assert(Utils.TypeOf(t2) == "Vector2" or Utils.TypeOf(t2) == "number","Tried to multiply Vector2 with ".. Utils.TypeOf(t2) .." invalid type")
        if type(t2) == "number" then
            return Vector2.new(t1[1] * t2, t1[2] * t2)
        elseif type(t1) == "number" then
            return Vector2.new(t2[1] * t1, t2[2] * t1)
        else
            Utils.AssertTypes({t1,t2}, "Vector2")
            return Vector2.new(t1[1] * t2[1], t1[2] * t2[2])
        end
    end,
    __div = function (t1, t2)
        assert(Utils.TypeOf(t2) == "Vector2" or Utils.TypeOf(t2) == "number","Tried to divide Vector2 with ".. Utils.TypeOf(t2) .." invalid type")
        if type(t2) == "number" then
            return Vector2.new(t1[1] / t2, t1[2] / t2)
        else
            Utils.AssertTypes({t1,t2}, "Vector2")
            return Vector2.new(t1[1] / t2[1], t1[2] / t2[2])
        end
    end
}

local Vector2 = setmetatable({}, {
    __index = function (t, k)
        local PossibleConstant = Constant[k]

        if PossibleConstant then
            return Vector2.new(PossibleConstant[1], PossibleConstant[2])
        else
            return rawget(t,k)
        end
    end
})

function Vector2.FromSimple(Simple)
    if Simple.Simple then
        return Vector2.new(Simple.X, Simple.Y)
    else
        return Simple
    end
end

function Vector2.FromString(String)
    local ToFilter = string.gsub(String,"%s","") -- Strip Whitespace
    local SplitText = string.split(ToFilter,",") -- Split by ,
    local Result = Vector2.new(tonumber(SplitText[1]) or 0, tonumber(SplitText[2]) or 0)
    return Result
end

-- https://devforum.roblox.com/t/how-would-i-create-a-2d-lookat-function/1693892
function Vector2.LookAt(Pos1,Pos2)
    if not Pos1 then return end
	local dist = Pos2-Pos1
	local vector = Vector2.new(dist.X,dist.Y):Unit()
	return math.deg(math.acos(vector.X))*math.sign(math.asin(vector.Y))
end

---@return Vector2
function Vector2.new(x,y)
    if (not y) then
        Utils.AssertTypes(x, "Vector3")
        local ExistingVector = x

        if ExistingVector.Simple then
            return Vector2.new(ExistingVector.X, ExistingVector.Y)
        else
            return ExistingVector
        end
    end

    Utils.AssertTypes({x,y}, "number")

    local MetaTableWow = setmetatable({ x,y }, Meta)

    return MetaTableWow
end

return Vector2