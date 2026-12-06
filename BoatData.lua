-- EverlookDB Bar: the timetables of the boats and zeppelins (generated; see tools in the repo history). Each ship runs
-- a fixed loop: period (seconds) and, per dock, when in the loop it arrives and departs. Where on the loop a ship is
-- right now is learned from a ride (Modules/Boats.lua). wy, wx: the dock in world coordinates (UnitPosition order);
-- x, y: on the zone map (map). sure = false: a Forever route whose times are less certain.
local _, ns = ...
ns.BoatData = {
	{ key = "20808", kind = "boat", ship = "The Maiden's Fancy", period = 350.823, sure = true, stops = {
			{ dock = "Ratchet", map = 1413, x = 0.638, y = 0.388, inst = 1, wy = -1005.6, wx = -3841.6, arrive = 66.858, depart = 126.858 },
			{ dock = "Booty Bay", map = 1434, x = 0.257, y = 0.731, inst = 0, wy = -14277.7, wx = 582.9, arrive = 233.731, depart = 293.731 },
		} },
	{ key = "164871", kind = "zeppelin", ship = "The Thundercaller", period = 356.288, sure = true, stops = {
			{ dock = "Orgrimmar", map = 1411, x = 0.510, y = 0.139, inst = 1, wy = 1318.1, wx = -4658.0, arrive = 49.775, depart = 109.775 },
			{ dock = "Undercity", map = 1420, x = 0.606, y = 0.589, inst = 0, wy = 2062.4, wx = 293.0, arrive = 240.696, depart = 300.696 },
		} },
	{ key = "175080", kind = "zeppelin", ship = "The Iron Eagle", period = 303.467, sure = true, stops = {
			{ dock = "Grom'gol", map = 1434, x = 0.312, y = 0.304, inst = 0, wy = -12464.0, wx = 231.6, arrive = 38.560, depart = 98.560 },
			{ dock = "Orgrimmar", map = 1411, x = 0.505, y = 0.127, inst = 1, wy = 1360.9, wx = -4631.3, arrive = 203.580, depart = 263.580 },
		} },
	{ key = "176231", kind = "boat", ship = "The Lady Mehley", period = 329.316, sure = true, stops = {
			{ dock = "Menethil", map = 1437, x = 0.047, y = 0.638, inst = 0, wy = -3905.2, wx = -585.8, arrive = 54.308, depart = 114.308 },
			{ dock = "Theramore", map = 1445, x = 0.717, y = 0.567, inst = 1, wy = -4016.4, wx = -4740.6, arrive = 217.992, depart = 277.992 },
		} },
	{ key = "176244", kind = "boat", ship = "The Moonspray", period = 316.254, sure = true, stops = {
			{ dock = "Rut'theran", map = 1438, x = 0.548, y = 0.972, inst = 1, wy = 8533.7, wx = 1025.1, arrive = 42.033, depart = 102.033 },
			{ dock = "Auberdine", map = 1439, x = 0.333, y = 0.398, inst = 1, wy = 6594.4, wx = 759.8, arrive = 206.287, depart = 266.287 },
		} },
	{ key = "176310", kind = "boat", ship = "The Bravery", period = 295.581, sure = true, stops = {
			{ dock = "Menethil", map = 1437, x = 0.045, y = 0.567, inst = 0, wy = -3709.5, wx = -575.1, arrive = 43.526, depart = 103.526 },
			{ dock = "Auberdine", map = 1439, x = 0.323, y = 0.441, inst = 1, wy = 6406.2, wx = 823.1, arrive = 199.645, depart = 259.645 },
		} },
	{ key = "176495", kind = "zeppelin", ship = "The Purple Princess", period = 335.298, sure = true, stops = {
			{ dock = "Grom'gol", map = 1434, x = 0.315, y = 0.291, inst = 0, wy = -12406.9, wx = 211.8, arrive = 53.877, depart = 113.877 },
			{ dock = "Undercity", map = 1420, x = 0.619, y = 0.589, inst = 0, wy = 2062.6, wx = 235.3, arrive = 233.159, depart = 293.159 },
		} },
	{ key = "177233", kind = "boat", ship = "Feathermoon Ferry", period = 317.045, sure = true, stops = {
			{ dock = "Forgotten Coast", map = 1444, x = 0.431, y = 0.428, inst = 1, wy = -4347.8, wx = 2444.4, arrive = 90.108, depart = 150.108 },
			{ dock = "Feathermoon", map = 1444, x = 0.310, y = 0.395, inst = 1, wy = -4197.3, wx = 3286.6, arrive = 287.040, depart = 30.000 },
		} },
	{ key = "p11391", kind = "boat", ship = "", period = 271.412, sure = false, stops = {
			{ dock = "Steamwheedle Port", map = 1446, x = 0.686, y = 0.230, inst = 1, wy = -6932.6, wx = -4950.8, arrive = 37.910, depart = 97.910 },
			{ dock = "Powderfuse Port", map = 2548, x = 0.806, y = 0.546, inst = 0, wy = -8232.3, wx = -5800.8, arrive = 174.383, depart = 234.383 },
		} },
	{ key = "p11398", kind = "zeppelin", ship = "", period = 353.000, sure = false, stops = {
			{ dock = "Dalaran", map = 1416, x = 0.128, y = 0.512, inst = 0, wy = 544.8, wx = 424.2, arrive = 85.155, depart = 145.155 },
			{ dock = "Zephras Isle", map = 2665, x = 0.658, y = 0.838, inst = 2991, wy = 1848.3, wx = 569.1, arrive = 252.769, depart = 312.769 },
		} },
	{ key = "p11457", kind = "zeppelin", ship = "", period = 347.000, sure = false, stops = {
			{ dock = "Mulgore", map = 1412, x = 0.343, y = 0.261, inst = 1, wy = -802.0, wx = 366.5, arrive = 78.519, depart = 138.519 },
			{ dock = "Zephras Isle", map = 2665, x = 0.578, y = 0.810, inst = 2991, wy = 1952.1, wx = 1017.1, arrive = 221.344, depart = 281.344 },
		} },
	{ key = "p11616", kind = "boat", ship = "", period = 246.500, sure = false, stops = {
			{ dock = "Auberdine", map = 1439, x = 0.305, y = 0.409, inst = 1, wy = 6548.3, wx = 942.2, arrive = 34.395, depart = 94.395 },
			{ dock = "Stormwind", map = 1453, x = 0.218, y = 0.569, inst = 0, wy = -8654.5, wx = 1344.4, arrive = 161.663, depart = 221.663 },
		} },
}
