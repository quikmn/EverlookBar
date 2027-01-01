-- EverlookDB Bar: profession cooldowns. Every character's long crafting cooldowns in one place: Mooncloth, Transmute:
-- Arcanite (and Legionite), the Salt Shaker, WoW Forever's Dedicated Study and Essence of Innovation, and if you like
-- the elemental transmutes. Each character saves its own
-- when it logs in, crafts one or opens its profession; the tooltip lists them all, with the exact time each one is
-- ready. When one comes ready (on this character or an alt) a chat line and a sound say so, once; on login a line
-- lists what is ready.
-- The bar: "2 ready" in green, else the next one ("Mooncloth 1d 4h"). Click: open the profession of a cooldown that
-- is ready on this character.
local _, ns = ...
local U = ns.Util

local M = ns:NewModule({
	id = "cooldowns", title = "Profession cooldowns", ldbName = ns.PREFIX .. "_Cooldowns",
	desc = "Mooncloth, transmutes, the Salt Shaker and Dedicated Study on all your characters: when each one is ready, with a reminder.",
	defaults = { alert = true, sound = true, elemental = false, hideWhenNone = false },
	place = { group = "right", order = 3 },
})

-- What is tracked. kind "spell": a recipe (its spell's cooldown); kind "item": an item's cooldown (in your bags).
-- prof: the skill line (opens it on a click). hours: the cooldown when the game doesn't say (WoW Forever's own).
-- skill: the profession skill the recipe needs (below it the character can't craft it: not listed).
-- elemental: only with the setting "elemental transmutes".
-- own: the cooldown belongs to this recipe alone (no shared category), so a running one proves it was crafted.
-- spell (items): the spell the item casts when used, to catch the use the moment it happens.
-- Skills and lengths are WoW Forever's (everlookdb.com spell data: skillrank, cooldown_ms): Mooncloth is learned at
-- 230 there, not 250.
local I = "Interface\\Icons\\"
M.LIST = {
	{ kind = "spell", id = 18560, name = "Mooncloth", prof = 197, skill = 230, hours = 95, own = true, icon = I .. "INV_Fabric_Moonrag_01" },
	{ kind = "spell", id = 17187, name = "Transmute: Arcanite", prof = 171, skill = 275, hours = 47, icon = I .. "INV_Misc_StoneTablet_05" },
	{ kind = "spell", id = 1317279, name = "Transmute: Legionite", prof = 171, skill = 275, hours = 47, icon = I .. "INV_Misc_StoneTablet_05" },
	{ kind = "item", id = 15846, spell = 19566, name = "Salt Shaker", prof = 165, hours = 71, icon = I .. "INV_Egg_05" },
	-- WoW Forever's own daily tradeskill spells (any profession)
	{ kind = "spell", id = 1225469, name = "Dedicated Study", hours = 23, own = true, icon = 133740 },
	{ kind = "spell", id = 1225470, name = "Essence of Innovation", hours = 23, own = true, icon = 321487 },
	{ kind = "spell", id = 17559, name = "Transmute: Air to Fire", prof = 171, skill = 275, hours = 23, elemental = true },
	{ kind = "spell", id = 17560, name = "Transmute: Fire to Earth", prof = 171, skill = 275, hours = 23, elemental = true },
	{ kind = "spell", id = 17561, name = "Transmute: Earth to Water", prof = 171, skill = 275, hours = 23, elemental = true },
	{ kind = "spell", id = 17562, name = "Transmute: Water to Air", prof = 171, skill = 275, hours = 23, elemental = true },
	{ kind = "spell", id = 17563, name = "Transmute: Undeath to Water", prof = 171, skill = 275, hours = 23, elemental = true },
	{ kind = "spell", id = 17564, name = "Transmute: Water to Undeath", prof = 171, skill = 275, hours = 23, elemental = true },
	{ kind = "spell", id = 17565, name = "Transmute: Life to Earth", prof = 171, skill = 275, hours = 23, elemental = true },
	{ kind = "spell", id = 17566, name = "Transmute: Earth to Life", prof = 171, skill = 275, hours = 23, elemental = true },
}
local BY_SPELL, BY_KEY = {}, {}
for _, c in ipairs(M.LIST) do
	c.key = c.kind .. c.id
	BY_KEY[c.key] = c
	if c.kind == "spell" then BY_SPELL[c.id] = c elseif c.spell then BY_SPELL[c.spell] = c end
end
M.BY_SPELL = BY_SPELL
M.BY_KEY = BY_KEY

local obj

---------------------------------------------------------------------------------------------------------------------
-- Saved: EverlookBarDB.cooldowns[character] = { class = "MAGE", name = "Name", seen = time,
--   cds = { [key] = { ready = epoch seconds (0: ready), told = the ready time already announced,
--     ok = true once the character is known to have it: unconfirmed ones (saved by v0.10.0's first build) aren't listed } } }

local function store()
	ns.db.cooldowns = type(ns.db.cooldowns) == "table" and ns.db.cooldowns or {}
	return ns.db.cooldowns
end

function M.CharKey()
	local name = ns.Str(UnitName and UnitName("player")) or "?"
	local realm = ns.Str(GetRealmName and GetRealmName()) or ""
	return name .. "-" .. realm, name
end

local function me()
	local key, name = M.CharKey()
	local all = store()
	local c = all[key]
	if type(c) ~= "table" then c = { cds = {} }; all[key] = c end
	c.cds = type(c.cds) == "table" and c.cds or {}
	c.name = name
	local _, class = UnitClass and UnitClass("player")
	c.class = ns.Str(class) or c.class
	c.seen = time()
	return c
end
M.Me = me

local function shown(c)
	if not c then return false end
	return not c.elemental or ns:ModuleDB("cooldowns").elemental == true
end
M.Shown = shown

---------------------------------------------------------------------------------------------------------------------
-- Reading this character's cooldowns

-- Seconds left on a cooldown from a start and duration (GetTime() based), or nil when the game hides them.
-- A duration of 1.5 s or less is the global cooldown: no cooldown of its own.
-- A cooldown that started before this game session can come with a start in the future: the client's millisecond
-- clock wrapped (2^32 ms, about 49.7 days). Taking the wrap off gives the real start (a Salt Shaker with 2 days 6
-- hours left otherwise reads as 52 days).
M.WRAP = 2 ^ 32 / 1000
function M.Left(start, dur)
	start, dur = ns.Num(start), ns.Num(dur)
	if not start or not dur then return nil end
	if dur <= 1.5 or start <= 0 then return 0 end
	local now = GetTime()
	if start > now then start = start - M.WRAP end
	local left = start + dur - now
	return left > 0 and left or 0
end

local function spellCd(id)
	if C_Spell and C_Spell.GetSpellCooldown then
		local info = C_Spell.GetSpellCooldown(id)
		if type(info) == "table" then return M.Left(info.startTime, info.duration) end
	end
	if GetSpellCooldown then return M.Left(GetSpellCooldown(id)) end
	return nil
end

local function itemCd(id)
	if C_Container and C_Container.GetItemCooldown then return M.Left(C_Container.GetItemCooldown(id)) end
	if GetItemCooldown then return M.Left(GetItemCooldown(id)) end
	return nil
end

local function knowsSpell(id)
	if IsPlayerSpell and IsPlayerSpell(id) then return true end
	if IsSpellKnown and IsSpellKnown(id) then return true end
	return false
end

local function hasItem(id)
	local n
	if C_Item and C_Item.GetItemCount then n = C_Item.GetItemCount(id) elseif GetItemCount then n = GetItemCount(id) end
	n = ns.Num(n)
	return n ~= nil and n > 0
end

-- The character's skill in a profession, from the skill list (EverlookBar's Professions module reads it):
-- a number, 0 when the character doesn't have the profession, nil when the list can't be read.
function M.Skill(prof)
	local P = ns.modules and ns.modules.professions
	if not (P and P.Read and P.Row) then return nil end
	local ok, rows = pcall(P.Read)
	if not ok or type(rows) ~= "table" or #rows == 0 then return nil end
	local r = P.Row(prof)
	return r and ns.Num(r.rank) or 0
end

-- Too low a skill for the recipe (or not the profession at all): false. Enough: true. nil: can't tell.
local function skillAllows(cd)
	if not cd.skill then return nil end
	local rank = M.Skill(cd.prof)
	if rank == nil then return nil end
	return rank >= cd.skill
end
M.SkillAllows = skillAllows

-- One cooldown's time left in, as this character has it. known: true (yes), false (no) or nil (can't tell: keep).
function M.Set(c, cd, known, left)
	local e = c.cds[cd.key]
	if known == false then c.cds[cd.key] = nil return end
	if not e then
		if not known then return end
		e = {}
		c.cds[cd.key] = e
	end
	-- ok: this character really has it (learned, the skill for it, crafted it or carries it). Only those are listed.
	if known then e.ok = true end
	if left == nil then return end
	local ready = left > 0 and math.floor(time() + left + 0.5) or 0
	-- run out since it was saved: it keeps its end time (so it isn't announced again)
	if ready == 0 and e.ready and e.ready <= time() then return end
	-- a cooldown that ended and started again: announce its next end too
	if e.ready ~= ready then
		if ready > 0 then e.told = nil end
		e.ready = ready
	end
end

-- Everything this character can tell now. Recipes not in the spell book (most of them on this client) stay as
-- they were learned from a craft or the profession window.
function M.Scan()
	local c = me()
	for _, cd in ipairs(M.LIST) do
		if cd.kind == "item" then
			local has = hasItem(cd.id)
			if has then M.Set(c, cd, true, itemCd(cd.id)) end
		else
			-- (a cooldown alone says nothing: Arcanite and Legionite share one, known or not)
			local known = knowsSpell(cd.id) or nil
			local allows = skillAllows(cd)
			local e = c.cds[cd.key]
			local left = spellCd(cd.id)
			-- confirmed (crafted, or in the profession window): a skill number never takes it off
			if allows == false and not (e and e.ok) then known = false
			-- saved before and the skill for it: still known (most recipes aren't in the spell book here)
			elseif allows == true and e then known = true
			-- its own cooldown running: crafted, so known
			elseif cd.own and allows ~= false and left and left > 0 then known = true end
			if known ~= nil or e then M.Set(c, cd, known, left) end
		end
	end
end

-- The profession window: which tracked recipes it has, and their cooldowns (Blizzard's list of the open profession).
function M.ScanWindow()
	local c = me()
	local T = C_TradeSkillUI
	if T and T.GetAllRecipeIDs then
		local ok, ids = pcall(T.GetAllRecipeIDs)
		if ok and type(ids) == "table" then
			-- the open profession's tracked recipes it doesn't list: not known (taken off)
			local prof
			if T.GetBaseProfessionInfo then
				local info = T.GetBaseProfessionInfo()
				prof = type(info) == "table" and ns.Num(info.professionID) or nil
			end
			-- a recipe is learned unless its info says not (the list can hold the profession's unlearned recipes)
			local function learned(id)
				if not T.GetRecipeInfo then return true end
				local ok2, info = pcall(T.GetRecipeInfo, id)
				if ok2 and type(info) == "table" and info.learned == false then return false end
				return true
			end
			if prof and #ids > 0 then
				local has = {}
				for _, id in ipairs(ids) do if learned(id) then has[ns.Num(id) or -1] = true end end
				for _, cd in ipairs(M.LIST) do
					if cd.kind == "spell" and cd.prof == prof and not has[cd.id] then c.cds[cd.key] = nil end
				end
			end
			for _, id in ipairs(ids) do
				local cd = BY_SPELL[ns.Num(id) or -1]
				-- learned in the window is the game's own word: no skill number overrides it
				if cd and not learned(id) then
					c.cds[cd.key] = nil
				elseif cd then
					local left
					if T.GetRecipeCooldown then left = ns.Num((T.GetRecipeCooldown(id))) end
					if left == nil then left = spellCd(cd.id) end
					M.Set(c, cd, true, left)
				end
			end
			return
		end
	end
	-- the older list: GetTradeSkillInfo by index, the recipe's spell in its link
	if GetNumTradeSkills and GetTradeSkillRecipeLink then
		for i = 1, (ns.Num(GetNumTradeSkills()) or 0) do
			local link = ns.Str(GetTradeSkillRecipeLink(i))
			local id = link and tonumber(link:match("enchant:(%d+)") or link:match("spell:(%d+)"))
			local cd = id and BY_SPELL[id]
			if cd then
				local left = GetTradeSkillCooldown and ns.Num(GetTradeSkillCooldown(i)) or 0
				M.Set(c, cd, true, left or 0)
			end
		end
	end
end

-- A craft of a tracked recipe, or the Salt Shaker used: its cooldown starts now (the game's own length on the next
-- read; WoW Forever's known length until then).
function M.Cast(spellID)
	local id = ns.Num(spellID)
	local cd = id and BY_SPELL[id]
	if not cd then return false end
	local c = me()
	M.Set(c, cd, true, cd.hours * 3600)
	return true
end

---------------------------------------------------------------------------------------------------------------------
-- Words

-- 1d 4h / 4h 12m / 12m / under a minute
function M.LeftText(s)
	s = math.max(0, math.floor(s))
	local d, h, m = math.floor(s / 86400), math.floor(s / 3600) % 24, math.floor(s / 60) % 60
	if d > 0 then return d .. "d " .. h .. "h" end
	if h > 0 then return h .. "h " .. m .. "m" end
	if m > 0 then return m .. "m" end
	return "<1m"
end

-- The time it is ready, on this computer's clock: "21:30" today, "Tue 21:30" this week, "26 Dec 21:30" after.
function M.AtText(at, now)
	now = now or time()
	local h24 = true
	local clock = ns.db and ns.db.modules and ns.db.modules.clock
	if clock and clock.h24 == false then h24 = false end
	local hm = h24 and date("%H:%M", at) or (date("%I:%M %p", at):gsub("^0", ""))
	if date("%Y%m%d", at) == date("%Y%m%d", now) then return "Today " .. hm end
	if at - now < 6 * 86400 then return date("%a", at) .. " " .. hm end
	return date("%d %b", at):gsub("^0", "") .. " " .. hm
end

local CLASS_FALLBACK = { 1, 1, 1 }
local function classColor(class)
	local t = (CUSTOM_CLASS_COLORS or RAID_CLASS_COLORS or {})[class or ""]
	if t then return t.r, t.g, t.b end
	return CLASS_FALLBACK[1], CLASS_FALLBACK[2], CLASS_FALLBACK[3]
end
local function colorName(c)
	local r, g, b = classColor(c.class)
	return string.format("|cff%02x%02x%02x%s|r", r * 255, g * 255, b * 255, U.Escape and U.Escape(c.name or "?") or (c.name or "?"))
end

-- Saved by v0.10.0's first build: an end time past the cooldown's own length from when it was saved is the
-- 2^32 ms clock wrap (about 49.7 days too late): taken off once.
function M.Repair(c)
	if type(c) ~= "table" or type(c.cds) ~= "table" then return end
	local seen = tonumber(c.seen) or time()
	for k, e in pairs(c.cds) do
		local cd = BY_KEY[k]
		if cd and type(e) == "table" and type(e.ready) == "number" and e.ready > seen + cd.hours * 3600 + 3600 then
			local fixed = e.ready - math.floor(M.WRAP)
			e.ready = fixed > 0 and fixed or 0
		end
	end
end

-- Characters with saved cooldowns not confirmed yet (not listed until that character logs in): their names.
function M.Unchecked()
	local mine, out = M.CharKey(), {}
	for key, c in pairs(store()) do
		if key ~= mine and type(c) == "table" and type(c.cds) == "table" then
			local n, ok = 0, 0
			for k, e in pairs(c.cds) do
				local cd = BY_KEY[k]
				if cd and shown(cd) and type(e) == "table" then
					n = n + 1
					if e.ok then ok = ok + 1 end
				end
			end
			if n > 0 and ok == 0 then out[#out + 1] = c end
		end
	end
	table.sort(out, function(a, b) return tostring(a.name) < tostring(b.name) end)
	return out
end

-- Every cooldown of every character, as rows { char, charKey, cd, ready, mine }, ready ones first then soonest.
function M.Rows(now)
	now = now or time()
	local mine = M.CharKey()
	local out = {}
	for key, c in pairs(store()) do
		if type(c) == "table" and type(c.cds) == "table" then
			if not c.repaired then M.Repair(c); c.repaired = true end
			for k, e in pairs(c.cds) do
				local cd = BY_KEY[k]
				if cd and shown(cd) and type(e) == "table" and e.ready and e.ok then
					out[#out + 1] = { char = c, charKey = key, cd = cd, e = e, ready = e.ready, mine = key == mine,
						isReady = e.ready <= now }
				end
			end
		end
	end
	table.sort(out, function(a, b)
		if a.isReady ~= b.isReady then return a.isReady end
		if a.ready ~= b.ready then return a.ready < b.ready end
		if a.charKey ~= b.charKey then return a.charKey < b.charKey end
		return a.cd.name < b.cd.name
	end)
	return out
end

function M.Text(rows, now)
	now = now or time()
	if #rows == 0 then return "|cff8d94a3No cooldowns|r" end
	local n = 0
	for _, r in ipairs(rows) do if r.isReady then n = n + 1 end end
	if n > 0 then return "|cff62cf88" .. n .. " ready|r" end
	local r = rows[1]
	return r.cd.name:gsub("^Transmute: ", "") .. " " .. M.LeftText(r.ready - now)
end

-- The tooltip, by character: the name in its class colour, then each of its cooldowns with an icon,
-- "Ready" in green or the time it is ready ("Thu 17:11") and how long until then.
local GREY, GREEN = "|cff8d94a3", "|cff62cf88"
local function icon(cd)
	return "|T" .. (cd.icon or (I .. "Trade_Alchemy")) .. ":14:14:0:0:64:64:5:59:5:59|t "
end

function M.Tooltip(tip)
	local now = time()
	ns.TipHeader(tip, "Profession cooldowns")
	local rows = M.Rows(now)
	local unchecked = M.Unchecked()
	local function waiting()
		if #unchecked == 0 then return end
		local names = {}
		for _, c in ipairs(unchecked) do names[#names + 1] = colorName(c) end
		tip:AddLine(" ")
		ns.TipHint(tip, "Not checked yet: " .. table.concat(names, ", ") .. ". Log in on " ..
			(#unchecked == 1 and "it" or "each") .. " once (and open the profession) to list its cooldowns here.")
	end
	if #rows == 0 then
		ns.TipHint(tip, "None known yet. Each character adds its own when it logs in, crafts Mooncloth or a transmute, " ..
			"opens its profession or carries a Salt Shaker.")
		waiting()
		return
	end
	-- characters in the rows' order: the ones with something ready first
	local order, by = {}, {}
	for _, r in ipairs(rows) do
		local g = by[r.charKey]
		if not g then
			g = { char = r.char, mine = r.mine, rows = {}, ready = 0 }
			by[r.charKey] = g
			order[#order + 1] = g
		end
		g.rows[#g.rows + 1] = r
		if r.isReady then g.ready = g.ready + 1 end
	end
	for _, g in ipairs(order) do
		tip:AddLine(" ")
		local right = g.ready > 0 and (GREEN .. g.ready .. " ready|r") or ""
		tip:AddDoubleLine(colorName(g.char) .. (g.mine and (GREY .. "  (this character)|r") or ""), right)
		for _, r in ipairs(g.rows) do
			local name = "    " .. icon(r.cd) .. r.cd.name
			if r.isReady then
				tip:AddDoubleLine(name, GREEN .. "Ready now|r", 1, 1, 1)
			else
				tip:AddDoubleLine(name, M.AtText(r.ready, now) .. GREY .. "  (in " .. M.LeftText(r.ready - now) .. ")|r",
					0.9, 0.9, 0.9, 1, 1, 1)
			end
		end
	end
	waiting()
	tip:AddLine(" ")
	ns.TipHint(tip, "Click: open the profession of one that is ready on this character.")
end

---------------------------------------------------------------------------------------------------------------------
-- Reminders: once per cooldown each time it comes ready, on whichever character is online.

local function say(msg)
	ns:Print(msg)
	if ns:ModuleDB("cooldowns").sound and PlaySound then
		pcall(PlaySound, (SOUNDKIT and SOUNDKIT.RAID_WARNING) or 8959, "Master")
	end
end

-- Announce what came ready since last told, one line. login: everything that is ready, told before or not.
function M.Remind(login, now)
	now = now or time()
	if not ns:ModuleDB("cooldowns").alert then return 0 end
	local fresh = {}
	for _, r in ipairs(M.Rows(now)) do
		if r.isReady and (login or r.e.told ~= r.ready) then
			r.e.told = r.ready
			fresh[#fresh + 1] = r
		end
	end
	if #fresh == 0 then return 0 end
	if login or #fresh > 1 then
		local parts = {}
		for _, r in ipairs(fresh) do parts[#parts + 1] = r.cd.name .. " (" .. colorName(r.char) .. ")" end
		say("ready to craft: " .. table.concat(parts, ", ") .. ".")
	else
		local r = fresh[1]
		say(r.cd.name .. " is ready on " .. colorName(r.char) .. ".")
	end
	return #fresh
end

---------------------------------------------------------------------------------------------------------------------

function M:Update()
	local rows = M.Rows()
	obj.text = M.Text(rows)
	ns.API.SetHidden(self.ldbName, ns:ModuleDB("cooldowns").hideWhenNone and #rows == 0)
end

-- A click: the profession of the first cooldown ready on this character.
function M.Click()
	for _, r in ipairs(M.Rows()) do
		if r.mine and r.isReady and r.cd.kind == "spell" and r.cd.prof then
			local T = C_TradeSkillUI
			if T and T.OpenTradeSkill then
				T.OpenTradeSkill(r.cd.prof)
				return true
			end
		end
	end
	return false
end

function M:Enable()
	obj = ns.Plugin(self, {
		type = "data source", label = "Cooldowns", text = "", icon = I .. "INV_Fabric_Moonrag_01",
		OnTooltipShow = function(tip) M.Tooltip(tip) end,
		OnClick = function(_, mouse) if mouse == "LeftButton" then M.Click() end end,
	})
	local function scan() M.Scan(); M:Update() end
	ns.On("PLAYER_ENTERING_WORLD", self, function()
		scan()
		if not M.loginDone then
			M.loginDone = true
			-- after the login chat spam
			if C_Timer and C_Timer.After then C_Timer.After(8, function() M.Remind(true); M:Update() end) else M.Remind(true) end
		end
	end)
	ns.On("BAG_UPDATE_COOLDOWN", self, function() ns.Soon(scan) end)
	ns.On("SPELL_UPDATE_COOLDOWN", self, function() ns.Soon(scan) end)
	local function window() M.ScanWindow(); M:Update() end
	ns.On("TRADE_SKILL_SHOW", self, window)
	ns.On("TRADE_SKILL_LIST_UPDATE", self, function() ns.Soon(window) end)
	ns.On("TRADE_SKILL_UPDATE", self, function() ns.Soon(window) end)
	ns.On("UNIT_SPELLCAST_SUCCEEDED", self, function(_, _, unit, _, spellID)
		if unit ~= "player" then return end
		if M.Cast(spellID) then
			M:Update()
			if C_Timer and C_Timer.After then C_Timer.After(1, scan) end
		end
	end)
	-- once a minute: the bar's countdown, and a reminder for anything that came ready
	self.task = self.task or ns.Every(self, 30, function()
		if not M.loginDone then return end
		M.Remind(false)
		M:Update()
	end)
	self.task:SetActive(true)
	self:Update()
end

function M:Redraw() if self.running then self:Update() end end
function M:Disable() if self.task then self.task:SetActive(false) end end
