-- EverlookDB Bar: boats and zeppelins. Near a dock the bar shows when the next ship leaves ("Theramore 0:45"), and
-- its tooltip every ship from there: at the dock and leaving in..., or arriving in... Hidden away from docks.
-- Each ship runs a fixed loop (BoatData.lua), so one sighting times it for good: where on its loop it is comes from
-- a ride. Standing still on a ship, your position moves while you don't: the moment it starts moving is its
-- departure, the moment it stops its arrival. Sightings are shared with your guild and group (and taken from theirs),
-- so a ship someone else rode is timed too. Ships may start their loop over after a server restart: a newer sighting
-- always wins, and an old one shows "~".
local _, ns = ...

local M = ns:NewModule({
	id = "boats", title = "Boats and zeppelins", ldbName = ns.PREFIX .. "_Boats",
	desc = "Near a dock: when the next boat or zeppelin leaves. Hidden elsewhere.",
	keywords = { "boat", "ship", "zeppelin", "ferry", "dock", "harbor", "transport", "timer", "schedule", "leaves", "departure" },
	defaults = { share = true, seen = {} },
	place = { group = "left", order = 3 },
})

M.NEAR = 1200       -- yards from a dock to show its ships
M.WATCH = 400       -- yards from a dock to watch for a ride
M.AT_DOCK = 150     -- yards from a dock for a ride to start or end there
M.OLD = 24 * 3600   -- a sighting older than this shows "~"
M.MAX_AGE = 14 * 86400 -- older than this: forgotten
M.PREFIX = "EBarBoat"

local obj
local floor, sqrt, abs, max = math.floor, math.sqrt, math.abs, math.max
local function call(fn, ...)
	if type(fn) ~= "function" then return nil end
	local ok, a, b, c, d = pcall(fn, ...)
	if ok then return a, b, c, d end
end
local function seen() return ns:ModuleDB("boats").seen end

local byKey = {}
for _, t in ipairs(ns.BoatData or {}) do byKey[t.key] = t end
M.byKey = byKey

------------------------------------------------------------------------
-- Clock: the server's time in seconds, to the fraction (GetServerTime counts whole seconds; GetTime runs smoothly).
-- The best offset is the largest GetServerTime() - GetTime() seen: the whole second only ever rounds down.
------------------------------------------------------------------------
local offset, offsetAt
function M.Now()
	local gt = GetTime()
	local st = ns.Num(call(GetServerTime))
	if not st then return (ns.Num(call(time)) or 0) end
	local o = st - gt
	if not offset or o > offset or gt - offsetAt > 3600 then offset, offsetAt = o, gt end
	return gt + offset
end

------------------------------------------------------------------------
-- Timetable maths (tests drive these)
------------------------------------------------------------------------
function M.Format(s)
	s = max(0, floor(s + 0.5))
	if s >= 3600 then return string.format("%d:%02d:%02d", floor(s / 3600), floor(s / 60) % 60, s % 60) end
	return string.format("%d:%02d", floor(s / 60), s % 60)
end

-- Where ship t is on its loop at server time now (seconds since the loop started), or nil when it isn't timed.
function M.Phase(t, now, rec)
	rec = rec or seen()[t.key]
	if type(rec) ~= "table" or not tonumber(rec.t0) then return nil end
	return (now - rec.t0) % t.period
end

-- The stop after stop i of ship t.
function M.NextStop(t, i) return t.stops[i % #t.stops + 1] end

-- At dock stop s of ship t at loop time p: true when the ship is there, then the seconds until it leaves;
-- else false and the seconds until it arrives.
function M.State(t, s, p)
	local wait = (s.depart - s.arrive) % t.period
	local since = (p - s.arrive) % t.period
	if since < wait then return true, wait - since end
	return false, (s.arrive - p) % t.period
end

-- Seconds until it next leaves stop s (now, if it's at the dock; else after it arrives and waits).
function M.LeavesIn(t, s, p)
	local here, secs = M.State(t, s, p)
	if here then return secs end
	return secs + (s.depart - s.arrive) % t.period
end

-- Record that ship t was at stop s's departure (what = "depart") or arrival ("arrive") at server time at.
function M.Learn(t, s, what, at, from)
	local inLoop = what == "depart" and s.depart or s.arrive
	local rec = { t0 = at - inLoop, seen = at, from = from }
	seen()[t.key] = rec
	return rec
end

function M.Forget(now)
	local all = seen()
	for k, r in pairs(all) do
		if type(r) ~= "table" or not byKey[k] or not tonumber(r.seen) or now - r.seen > M.MAX_AGE then all[k] = nil end
	end
end

------------------------------------------------------------------------
-- Where you are
------------------------------------------------------------------------
-- world y, x, instance (plain numbers), or nil
function M.Pos()
	local y, x, _, inst = call(UnitPosition, "player")
	y, x, inst = ns.Num(y), ns.Num(x), ns.Num(inst)
	if not y or not x or not inst then return nil end
	return y, x, inst
end

local function byDist(a, b) return a.d < b.d end
local function dist(s, y, x) return sqrt((s.wy - y) ^ 2 + (s.wx - x) ^ 2) end

-- Every dock stop within range yards of the position: list of { t, s, i, d }, nearest first.
function M.Near(y, x, inst, range, out)
	out = out or {}
	for k in pairs(out) do out[k] = nil end
	if not y then return out end
	for _, t in ipairs(ns.BoatData or {}) do
		for i, s in ipairs(t.stops) do
			if s.inst == inst then
				local d = dist(s, y, x)
				if d <= range then out[#out + 1] = { t = t, s = s, i = i, d = d } end
			end
		end
	end
	if #out > 1 then table.sort(out, byDist) end
	return out
end

-- The one stop a ride started or ended at: the nearest within AT_DOCK, clearly nearer than the next one (two
-- zeppelin towers stand side by side at Orgrimmar). With `only`, just that ship's stops count.
function M.DockAt(y, x, inst, only)
	local best, second
	for _, c in ipairs(M.Near(y, x, inst, M.AT_DOCK)) do
		if not only or only[c.t.key] then
			if not best then best = c elseif not second then second = c end
		end
	end
	if not best then return nil end
	if second and second.d < best.d * 1.6 then return nil, best, second end
	return best
end

------------------------------------------------------------------------
-- Riding: watch for the position moving while you stand still
------------------------------------------------------------------------
local ride -- { y, x, inst (where you stood still), at, from = candidate stops, moving = true, movedAt, aboardFor }
local last -- { y, x, inst, at }

local function still() return (ns.Num(call(GetUnitSpeed, "player")) or 0) == 0 and not call(IsFalling) and not call(UnitOnTaxi, "player") end

-- One sample. Returns the sighting made, if any (for tests).
function M:Watch(now, y, x, inst)
	local gt = GetTime()
	if not y then last = nil return end
	local had = last ~= nil
	local py, px, pinst, pat
	if had then py, px, pinst, pat = last.y, last.x, last.inst, last.at else last = {} end
	last.y, last.x, last.inst, last.at = y, x, inst, gt
	if not had or pinst ~= inst then
		-- a loading screen on the way: you're still aboard
		if ride and ride.moving then ride.y, ride.x, ride.inst = y, x, inst end
		return
	end
	local moved = sqrt((y - py) ^ 2 + (x - px) ^ 2)
	local dt = gt - pat
	if not still() then
		-- walking: the ship's motion can't be told from yours; a ride not under way yet starts over
		if ride and not ride.moving then ride = nil end
		return
	end
	if moved > 60 then ride = nil return end -- a teleport
	if moved < 0.05 * max(dt, 0.1) then
		-- standing still, and so is the ground under you
		if ride and ride.moving then
			local sight
			if gt - ride.movedAt > 30 then
				local stop = M.DockAt(y, x, inst)
				if stop then
					sight = M.Learn(stop.t, stop.s, "arrive", now - 0.25)
					self:Share(stop.t.key)
				end
			end
			ride = nil
			return sight
		end
		ride = ride or {}
		ride.y, ride.x, ride.inst, ride.moving = y, x, inst, nil
		return
	end
	-- moving while you stand still: aboard a ship that's under way
	if ride and not ride.moving then
		ride.moving, ride.movedAt = true, gt
		local d = sqrt((y - ride.y) ^ 2 + (x - ride.x) ^ 2)
		local stop = M.DockAt(ride.y, ride.x, ride.inst)
		if stop then
			-- it speeds up at 1 yard/s/s: d yards on, it left sqrt(2d) seconds ago
			local sight = M.Learn(stop.t, stop.s, "depart", now - math.min(3, sqrt(2 * d)))
			self:Share(stop.t.key)
			return sight
		end
	elseif not ride then
		ride = { moving = true, movedAt = gt }
	end
end

function M.Riding() return ride and ride.moving or false end
function M.ResetRide() ride, last = nil, nil end

------------------------------------------------------------------------
-- Sharing with guild and group
------------------------------------------------------------------------
local registered
local function canSend()
	local C = C_ChatInfo
	if not (C and C.SendAddonMessage) or not ns:ModuleDB("boats").share then return nil end
	if call(C.InChatMessagingLockdown) == true then return nil end
	return C
end
local function send(msg)
	local C = canSend()
	if not C then return end
	if call(IsInGuild) then call(C.SendAddonMessage, M.PREFIX, msg, "GUILD") end
	if call(IsInRaid) then call(C.SendAddonMessage, M.PREFIX, msg, "RAID")
	elseif call(IsInGroup) then call(C.SendAddonMessage, M.PREFIX, msg, "PARTY") end
end

function M.Encode(key, rec) return string.format("S:%s:%.2f:%d", key, rec.t0, floor(rec.seen)) end

function M:Share(key)
	local rec = seen()[key]
	if type(rec) == "table" then send(M.Encode(key, rec)) end
end

local answerAt, heard = nil, {}
function M:OnMessage(prefix, text, sender, now)
	prefix, text, sender = ns.Str(prefix), ns.Str(text), ns.Str(sender)
	if prefix ~= M.PREFIX or not text or not ns:ModuleDB("boats").share then return end
	local me = ns.Str(call(UnitName, "player"))
	local short = sender and (ns.Str(call(Ambiguate, sender, "short")) or sender)
	if short and me and short == me then return end
	if text == "Q" then
		-- someone just logged in: answer in a few seconds, leaving out what others answer first
		answerAt = answerAt or (GetTime() + 2 + math.random() * 6)
		for k in pairs(heard) do heard[k] = nil end
		return
	end
	local key, t0, s = text:match("^S:([%w]+):([%d%.%-]+):(%d+)$")
	if key then
		heard[key] = max(heard[key] or 0, tonumber(s) or 0)
		M.TakeShared(key, t0, s, short, now)
	end
end
-- A shared sighting: taken when newer than ours (by more than a minute) and believable.
function M.TakeShared(key, t0, seenAt, from, now)
	local t = byKey[key]
	t0, seenAt = tonumber(t0), tonumber(seenAt)
	if not t or not t0 or not seenAt then return false end
	if seenAt > now + 120 or now - seenAt > M.MAX_AGE then return false end
	local mine = seen()[key]
	if type(mine) == "table" and tonumber(mine.seen) and mine.seen >= seenAt - 60 then return false end
	seen()[key] = { t0 = t0, seen = seenAt, from = from }
	return true
end

function M:Answer(now)
	answerAt = nil
	for key, rec in pairs(seen()) do
		if type(rec) == "table" and tonumber(rec.seen) and now - rec.seen < 3 * 86400 and (heard[key] or 0) < rec.seen - 60 then
			send(M.Encode(key, rec))
		end
	end
end

------------------------------------------------------------------------
-- Bar and tooltip
------------------------------------------------------------------------
local nearList, shownKey, shownHidden = {}, nil, nil

-- "Theramore 0:45": each ship leaving from the docks nearby, soonest first (three at most).
function M.Text(list, now)
	if #list == 0 then return "" end
	local parts = {}
	for _, c in ipairs(list) do
		local p = M.Phase(c.t, now)
		local to = M.NextStop(c.t, c.i).dock
		if p then
			local here = M.State(c.t, c.s, p)
			local rec = seen()[c.t.key]
			local old = now - rec.seen > M.OLD and "~" or ""
			local secs = M.LeavesIn(c.t, c.s, p)
			parts[#parts + 1] = { secs = secs, text = (here and "|cff7be08a" or "") .. to .. " " .. old .. M.Format(secs) .. (here and "|r" or "") }
		end
	end
	if #parts == 0 then
		return "Boats: not timed yet"
	end
	table.sort(parts, function(a, b) return a.secs < b.secs end)
	local out = {}
	for i = 1, math.min(3, #parts) do out[i] = parts[i].text end
	return table.concat(out, "  ")
end

local function ago(s)
	s = max(0, s)
	if s < 3600 then return floor(s / 60) .. " min ago" end
	if s < 86400 then return floor(s / 3600) .. " h ago" end
	return floor(s / 86400) .. " d ago"
end

function M.Tooltip(tip)
	ns.TipHeader(tip, "Boats and zeppelins")
	local now = M.Now()
	local W, V, G = 0.9, 1, 0.6
	if M.Riding() then tip:AddLine("Aboard: timing this ship.", 0.48, 0.88, 0.54) end
	if #nearList == 0 then
		ns.TipHint(tip, "No dock nearby. Near a boat or zeppelin dock, this shows when the next one leaves.")
		return
	end
	for _, c in ipairs(nearList) do
		local to = M.NextStop(c.t, c.i)
		local kind = c.t.kind == "zeppelin" and "Zeppelin" or "Boat"
		tip:AddLine(" ")
		tip:AddDoubleLine(kind .. ": " .. c.s.dock .. " » " .. to.dock, c.t.ship ~= "" and c.t.ship or "", 1, 0.82, 0.29, G, G, G)
		local p = M.Phase(c.t, now)
		if p then
			local here, secs = M.State(c.t, c.s, p)
			if here then
				tip:AddDoubleLine("At the dock", "leaves in " .. M.Format(secs), W, W, W, 0.48, 0.88, 0.54)
			else
				tip:AddDoubleLine("On its way", "here in " .. M.Format(secs) .. ", leaves in " .. M.Format(M.LeavesIn(c.t, c.s, p)), W, W, W, V, V, V)
			end
			tip:AddDoubleLine("Trip to " .. to.dock, M.Format((to.arrive - c.s.depart) % c.t.period), W, W, W, V, V, V)
			local rec = seen()[c.t.key]
			local who = rec.from and rec.from ~= "" and rec.from or "you"
			local note = "timed " .. ago(now - rec.seen) .. " by " .. who
			if now - rec.seen > M.OLD then note = note .. " (may be off after a server restart)" end
			if not c.t.sure then note = note .. ", rough" end
			tip:AddLine(note, G, G, G, true)
		else
			ns.TipHint(tip, "Not timed yet. Ride it once (stand still on board as it leaves or docks), or a guildmate with EverlookDB Bar can.")
		end
	end
	tip:AddLine(" ")
	ns.TipHint(tip, "Ships keep a fixed timetable: one ride times it. Your sightings are shared with your guild and group.")
end

function M:Render(now)
	local text = M.Text(nearList, now)
	if text == shownKey then return end
	if shownHidden ~= (text == "") then
		shownHidden = text == ""
		ns.API.SetHidden(self.ldbName, shownHidden)
	end
	shownKey = text
	obj.text = text
end

local watchTask
function M.Watching() return watchTask and watchTask.active or false end
function M:Check()
	local now = M.Now()
	if answerAt and GetTime() >= answerAt then self:Answer(now) end
	local y, x, inst = M.Pos()
	M.Near(y, x, inst, M.NEAR, nearList)
	local close = nearList[1] and nearList[1].d <= M.WATCH
	if watchTask then watchTask:SetActive(close or M.Riding()) end
	if not (close or M.Riding()) then M.ResetRide() end
	self:Render(now)
end

function M:Enable()
	obj = ns.Plugin(self, {
		type = "data source", label = "Boats", text = "", icon = "Interface\\Icons\\Spell_Frost_SummonWaterElemental",
		OnTooltipShow = function(tip) M.Tooltip(tip) end,
	})
	local mdb = ns:ModuleDB("boats")
	if type(mdb.seen) ~= "table" then mdb.seen = {} end
	M.Forget(M.Now())
	if not registered and C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
		call(C_ChatInfo.RegisterAddonMessagePrefix, M.PREFIX)
		registered = true
	end
	self.task = self.task or ns.Every(self, 1, function() M:Check() end)
	self.task:SetActive(true)
	watchTask = watchTask or ns.Every(self, 0.25, function() M:Watch(M.Now(), M.Pos()) end, false)
	ns.On("CHAT_MSG_ADDON", self, function(_, prefix, text, _, sender) M:OnMessage(prefix, text, sender, M.Now()) end)
	ns.On("PLAYER_ENTERING_WORLD", self, function(_, login)
		if login and not M.asked then
			M.asked = true
			C_Timer.After(10, function() send("Q") end)
		end
		M:Check()
	end)
	shownKey, shownHidden = nil, nil
	self:Check()
end

function M:Disable()
	if self.task then self.task:SetActive(false) end
	if watchTask then watchTask:SetActive(false) end
	M.ResetRide()
	shownKey, shownHidden = nil, true
	ns.API.SetHidden(self.ldbName, true)
end
