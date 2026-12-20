---@class SpatialService
local SpatialService = {}

function SpatialService.Init() end

---@param World Environment
---@param AreaRect Rect
function SpatialService:FindObjectsInArea(AreaRect, World)
	local InArea = {}

	---@param Object Drawable3D
	for _, Object in pairs(World.Drawables) do
		assert(Object:IsA("Drawable3D"), "Object was not a Drawable3D, this should not be possible")

		if Object:CheckAABB(AreaRect.Min, AreaRect.Max) then
			table.insert(InArea, Object)
		end
	end

	return InArea
end

--[[
	Returns a filter information object which can be used to control what objects a raycast ignores or doesnt ignore

	FilterTable: List of objects to filter
	FilterType: Enum.SpatialFilterType
		Whitelist - the Raycast will ignore any object NOT listed in FilterTable
		Blacklist - the Raycast will ignore the objects listed in FilterTable
]]
function SpatialService:FilterInformation(FilterTable, FilterType)
	if (not FilterTable) then error("no filtertable specified") end
	local ObjList = {}

	-- Get drawables
	for _, Object in pairs(FilterTable) do
		if Utils.TypeOf(Object) == "Thing" and Object:IsA("Drawable3D") then
			table.insert(ObjList, Object.Drawable)
		end
	end

	return {
		Type = "FilterInformation",
		Whitelist = (FilterType == Enum.SpatialFilterType.Whitelist),
		List = ObjList
	}
end

local DefaultFilter = SpatialService:FilterInformation({}, Enum.SpatialFilterType.Blacklist)

local Raycast = Dream and Dream:getExtension("raytrace")

-- Internal function to clear variables that may be leftover
function SpatialService:ClearCasts()
	if Runtime.Server then return end
	Raycast:clear()
end

--[[
	Shoots a ray from an origin point in a direction

	WorldObject: List of 3DreamEngine meshes to cast
	FilterInformation: what objects the ray ignores or does not ignore, created with SpatialService.FilterInformation
]]
function SpatialService:Raycast(Origin, Direction, WorldObject, FilterInformation)
	if Runtime.Server then return end

	assert(WorldObject, "Internal raycast function requires a WorldObject!")

	local CastResult = Raycast:cast(WorldObject, Origin:ToDream(), Direction:ToDream(), FilterInformation or DefaultFilter)

	if CastResult then
		local Object = CastResult:getObject()
		
		-- Convert barycentric UV to uv coordinate on surface
		-- https://stackoverflow.com/questions/75758776/how-to-get-texture-coordinate-from-ray-cast-hit
		local UV1, UV2, UV3 = CastResult:getTexCoords()
		local U, V = CastResult:getUV()
		local Barycentric = Vector3.new(U, V, 1 - U - V)

		local UV = Vector2.new(
			Barycentric.Z * UV1.x + Barycentric.X * UV2.x + Barycentric.Y * UV3.x,
            Barycentric.Z * UV1.y + Barycentric.X * UV2.y + Barycentric.Y * UV3.y
		)

		---@class CastResult
		local FriendlyCastResult = {
			Thing = Object,
			UUID = Object.UUID,
			Position = CastResult:getPosition(),
			Normal = CastResult:getNormal(),
			Ref = Object.ClassReference,
			UV = UV,
			Type = "CastResult",
		}

		return FriendlyCastResult
	end
end

return SpatialService
