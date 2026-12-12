-- EverlookDB Bar: the big minimap. Inside a dungeon the game gives addons no positions at all (not yours, not your
-- group's), but the minimap draws you and your group itself. So the map for a dungeon is the minimap, made big:
-- in the middle of the screen, zoomed out, with a title and a Close button. M (the world map) opens it in a place
-- the world map has no map for; a key binding and "/ebar bigmap" open it anywhere. Closing puts the minimap back
-- exactly as it was.
local ADDON, ns = ...

local B = {}
ns.BigMap = B

local SIZE = 700 -- the big map's side, in UI units (fits a 1080p screen with room to spare)
local saved -- how the minimap was before: parent, points, scale, zoom, strata, level

local function setting() return ns:ModuleDB("minimap").bigMapOnM ~= false end

local function say(msg) ns:Print(msg) end

-- A place the world map has nothing to show: a dungeon or raid without a map of its own.
function B.NoWorldMap()
	local inside = IsInInstance and IsInInstance()
	if not inside then return false end
	local ok, m = pcall(C_Map.GetBestMapForUnit, "player")
	return not (ok and m)
end

local frame
local function makeFrame()
	if frame then return frame end
	frame = CreateFrame("Frame", ns.PREFIX .. "BigMap", UIParent, "BackdropTemplate")
	frame:SetSize(SIZE + 20, SIZE + 52)
	frame:SetPoint("CENTER", 0, 20)
	frame:SetFrameStrata("DIALOG")
	frame:SetMovable(true)
	frame:EnableMouse(true)
	frame:RegisterForDrag("LeftButton")
	frame:SetScript("OnDragStart", frame.StartMoving)
	frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
	frame:SetClampedToScreen(true)
	frame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
	frame:SetBackdropColor(0.07, 0.08, 0.1, 0.94)
	frame:SetBackdropBorderColor(0.2, 0.23, 0.28, 1)
	frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	frame.title:SetPoint("TOPLEFT", 12, -10)
	frame.title:SetText("Map: you and your group")
	frame.close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
	frame.close:SetPoint("TOPRIGHT", 0, 0)
	frame.close:SetScript("OnClick", function() B.Close() end)
	frame.hint = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	frame.hint:SetPoint("BOTTOM", 0, 8)
	frame.hint:SetText("Mouse wheel zooms  \194\183  Escape or M closes")
	frame.area = CreateFrame("Frame", nil, frame)
	frame.area:SetSize(SIZE, SIZE)
	frame.area:SetPoint("TOP", 0, -30)
	frame:SetScript("OnHide", function() B.Close() end)
	if ns.UI.CloseOnEscape then ns.UI.CloseOnEscape(frame) end
	frame:Hide()
	return frame
end

function B.IsOpen() return saved ~= nil end

function B.Open()
	if saved or not Minimap then return end
	if InCombatLockdown() and Minimap.IsProtected and Minimap:IsProtected() then
		say("the big map can't open in combat (the game locks the minimap). Try again when combat ends.")
		return
	end
	local f = makeFrame()
	local points = {}
	for i = 1, Minimap:GetNumPoints() do points[i] = { Minimap:GetPoint(i) } end
	saved = { parent = Minimap:GetParent(), points = points, scale = Minimap:GetScale(), zoom = Minimap:GetZoom(),
		strata = Minimap:GetFrameStrata(), level = Minimap:GetFrameLevel(), w = Minimap:GetWidth(), h = Minimap:GetHeight() }
	ns.bigMapOpen = true -- the clean minimap leaves it alone meanwhile
	f:Show()
	Minimap:SetParent(f.area)
	Minimap:SetFrameStrata("DIALOG")
	Minimap:SetFrameLevel(f:GetFrameLevel() + 2)
	Minimap:ClearAllPoints()
	Minimap:SetPoint("CENTER", f.area, "CENTER", 0, 0)
	-- bigger, not scaled up: the map grows, the arrow and the group's dots keep their normal size
	Minimap:SetScale(1)
	Minimap:SetSize(SIZE, SIZE)
	-- the widest view; a zoom step makes the game redraw the map at its new size
	pcall(Minimap.SetZoom, Minimap, 1)
	pcall(Minimap.SetZoom, Minimap, 0)
end

function B.Close()
	if not saved then return end
	local s = saved
	saved = nil
	if frame and frame:IsShown() then frame:Hide() end
	local function back()
		Minimap:SetParent(s.parent)
		Minimap:SetScale(s.scale or 1)
		if s.w and s.h then Minimap:SetSize(s.w, s.h) end
		Minimap:SetFrameStrata(s.strata or "LOW")
		Minimap:SetFrameLevel(s.level or 2)
		Minimap:ClearAllPoints()
		for _, p in ipairs(s.points) do Minimap:SetPoint(unpack(p)) end
		pcall(Minimap.SetZoom, Minimap, s.zoom or 0)
		ns.bigMapOpen = nil
		local mm = ns.modules and ns.modules.minimap
		if mm and mm.running and mm.ApplyFrame then ns.SafeCall(mm, mm.ApplyFrame, mm) end
	end
	if InCombatLockdown() and Minimap.IsProtected and Minimap:IsProtected() then
		ns.AfterCombat("bigmap-close", back)
	else
		back()
	end
end

function B.Toggle()
	if saved then B.Close() else B.Open() end
end

-- M in a place the world map has no map for: the big minimap instead of an empty world map
local function hookWorldMap()
	if B.hooked or not WorldMapFrame then return end
	B.hooked = true
	WorldMapFrame:HookScript("OnShow", function()
		if not setting() or not B.NoWorldMap() then return end
		C_Timer.After(0, function()
			if InCombatLockdown() then return end -- the world map can't be closed by an addon in combat; leave it
			if HideUIPanel then HideUIPanel(WorldMapFrame) else WorldMapFrame:Hide() end
			B.Toggle()
		end)
	end)
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:RegisterEvent("ADDON_LOADED")
ev:SetScript("OnEvent", function() hookWorldMap() end)

-- key binding (Esc > Options > Keybindings > EverlookDB Bar)
_G.BINDING_HEADER_EVERLOOKBAR = "EverlookDB Bar"
_G["BINDING_NAME_EVERLOOKBAR_BIGMAP"] = "Big map (you and your group)"
_G.EverlookBar_BigMapToggle = function() B.Toggle() end
