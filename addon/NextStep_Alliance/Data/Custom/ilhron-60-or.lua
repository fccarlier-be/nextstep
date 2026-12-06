-- Généré par Tools/custom/compose.lua depuis la recette Tools/custom/recipes/ilhron-60-or.lua. Ne pas modifier :
-- relancer l'outil. Guide composé de tranches des guides de Polestar (3 guides).
-- Copyright (c) 2026 The Polestar authors. Données sous licence GPL-3.0-only ; sources tierces :
-- LICENSE-DATA.txt dans ce dossier, et CREDITS.md. Format : docs/DATA_FORMAT.md.

if not NextStep.Factions:Wants("Alliance") then return end

local DB = NextStep.DB

DB.AddGuide(function() return {
	id = "custom/alliance/ilhron-60-or",
	title = "Ilhron: gold at 60, solo",
	category = "Leveling",
	folder = "Custom",
	faction = "Alliance",
	classes = { "HUNTER" },
	minLevel = 60,
	maxLevel = 60,
	zone = 1451,
	pitch = "Quests left in {zone:1451}, {zone:1449} and {zone:1452}, then {zone:1422} and {zone:1423}.",
	why = "At level 60 quest experience is paid in gold: easy solo quests, none waiting on a drop below 100 %.",
	textsFrom = { "forever/alliance/50-60/06-silithus", "forever/alliance/50-60/03-winterspring", "forever/alliance/50-60/04-western-plaguelands" },
	names = { ["area:202"] = "Writhing Haunt", ["area:2260"] = "Marris Stead", ["area:2261"] = "Undercroft", ["area:2623"] = "Infectis Scar", ["zone:1453"] = "Stormwind" },
	pool = {
		{ f = "e", faction = "AH", map = 1451, npc = 15176, x = 51.23, y = 38.86, z = 42.6 },
		{ faction = "AH", map = 1449, npc = 3000, x = 43.99, y = 7.24, z = -202.8 },
		{ f = "e", faction = "A", map = 1441, npc = 1695, x = 7.6, y = 17.9, z = -36.6 },
		{ faction = "A", map = 1444, npc = 10293, x = 30.73, y = 43.19, z = 13.6 },
		{ f = "e", faction = "AH", map = 1444, npc = 222687, x = 48.4, y = 12.4 },
		{ faction = "AH", map = 1446, npc = 8131, x = 50.75, y = 27.6, z = 8.6 },
		{ faction = "AH", map = 1441, npc = 3053, x = 80.34, y = 76.92, z = -58.7 },
		{ faction = "A", map = 1445, npc = 4886, x = 64.61, y = 50.4, z = 16.9 },
		{ faction = "AH", map = 1413, npc = 3683, x = 41.78, y = 38.73, z = 91.9 },
		{ faction = "A", map = 1413, npc = 263569, x = 63.42, y = 58.76, z = 1.2 },
		{ faction = "A", map = 1443, npc = 1322, x = 67.87, y = 8.42, z = 168.1 },
		{ faction = "AH", map = 1413, npc = 3658, x = 56.54, y = 36.94 },
		{ faction = "AH", map = 1413, npc = 3492, x = 62.16, y = 38.41, z = 9.6 },
		{ faction = "AH", map = 1442, npc = 4086, x = 58.17, y = 51.69, z = 65.5 },
		{ faction = "AH", map = 1442, npc = 4085, x = 62.72, y = 40.25, z = 104.6 },
		{ f = "e", faction = "A", map = 1440, npc = 14753, x = 61.49, y = 83.86, z = 126.3 },
		{ faction = "A", map = 1440, npc = 3951, x = 50.2, y = 67.2, z = 101.8 },
		{ faction = "A", map = 1442, npc = 4188, x = 35.38, y = 6.9, z = 234.9 },
		{ faction = "A", map = 1440, npc = 11137, x = 35.73, y = 51.99, z = 110.8 },
		{ faction = "AH", map = 1454, npc = 14581, x = 36.68, y = 66.9, z = 56.2 },
		{ faction = "A", map = 1447, npc = 14301, x = 11.92, y = 78.34, z = 109.2 },
		{ f = "e", faction = "AH", map = 1440, npc = 222685, x = 89.4, y = 40.4 },
		{ faction = "A", map = 2482, npc = 265866, x = 15.6, y = 50.66 },
		{ faction = "AH", map = 2482, npc = 264797, x = 70.97, y = 51.19 },
		{ faction = "A", map = 1448, npc = 15315, x = 62.37, y = 25.74, z = 574.7 },
		{ faction = "A", map = 1439, npc = 4187, x = 37.02, y = 41.3, z = 9.1 },
		{ faction = "AH", map = 1452, npc = 11184, x = 61.66, y = 38, z = 721.5 },
		{ faction = "AH", map = 1450, npc = 12024, x = 51.15, y = 42.54, z = 489.4 },
		{ f = "e", faction = "A", map = 1457, npc = 4234, x = 56.13, y = 88.91, z = 1330.1 },
		{ f = "e", faction = "A", map = 1457, npc = 4236, x = 52.9, y = 80.5, z = 1337.4 },
		{ f = "e", faction = "A", map = 1457, npc = 4175, x = 60.67, y = 72.48, z = 1333.1 },
		{ faction = "A", map = 1438, npc = 3612, x = 56.23, y = 59.53, z = 1308.9 },
		{ faction = "A", map = 1457, npc = 4233, x = 65.1, y = 60.51, z = 1333.1 },
		{ faction = "A", map = 1457, npc = 4164, x = 59.11, y = 46.34, z = 1330.9 },
		{ faction = "A", map = 1438, npc = 3589, x = 59.31, y = 41, z = 1322.8 },
		{ f = "e", faction = "AH", map = 1416, npc = 3537, x = 53.6, y = 98.7 },
		{ faction = "A", map = 1416, npc = 13217, x = 39.42, y = 81.55, z = 131.2 },
		{ faction = "A", map = 1416, npc = 28989, x = 17.31, y = 71.37, z = 99.4 },
		{ f = "e", faction = "AH", map = 1416, npc = 275596, x = 12.69, y = 70.99 },
		{ faction = "A", map = 1417, npc = 1471, x = 45.89, y = 47.63, z = 21.5 },
		{ faction = "AH", map = 1418, npc = 9179, x = 42.29, y = 52.58, z = 241.2 },
		{ f = "e", faction = "AH", map = 1418, npc = 9544, x = 4.9, y = 94.7, z = 165.4 },
		{ faction = "A", map = 1419, npc = 5508, x = 66, y = 17.31, z = 66.8 },
		{ f = "e", faction = "A", map = 1421, npc = 3528, x = 46.4, y = 71.88, z = 19 },
		{ faction = "AH", map = 1421, npc = 3534, x = 43.83, y = 84.52, z = 29.4 },
		{ f = "e", faction = "AH", map = 1422, npc = 10856, x = 26.6, y = 55.2, z = 59.5 },
		{ faction = "AH", map = 1422, npc = 10857, x = 42.79, y = 83.81, z = 65.3 },
		{ f = "e", faction = "AH", map = 1422, npc = 11278, x = 68.12, y = 77.57, z = 62.1 },
		{ faction = "A", map = 1422, npc = 12942, x = 42.97, y = 84.32, z = 62.7 },
		{ faction = "AH", map = 1423, npc = 16376, x = 71.24, y = 49.9, z = 81.9 },
		{ f = "e", faction = "A", map = 1424, npc = 2404, x = 32.11, y = 44.42, z = 49.4 },
		{ faction = "AH", map = 1424, npc = 3536, x = 80.04, y = 38.76, z = 88.3 },
		{ faction = "A", map = 1424, npc = 3543, x = 51.15, y = 56.78, z = 15.3 },
		{ f = "e", faction = "A", map = 1424, npc = 8161, x = 98.7, y = 3.1, z = 131.6 },
		{ f = "e", faction = "AH", map = 1425, npc = 222686, x = 61.4, y = 34.4 },
		{ faction = "A", map = 1426, npc = 836, x = 28.69, y = 66.45, z = 392.8 },
		{ faction = "A", map = 1426, npc = 1238, x = 45.19, y = 51.85, z = 397.4 },
		{ faction = "A", map = 1426, npc = 1698, x = 68.77, y = 55.89, z = 383.2 },
		{ faction = "A", map = 1426, npc = 3162, x = 30.14, y = 45.3, z = 394.2 },
		{ faction = "A", map = 1426, npc = 3177, x = 62.89, y = 49.8, z = 406.2 },
		{ faction = "A", map = 1427, npc = 11703, x = 41.34, y = 74.81, z = 254.8 },
		{ faction = "AH", map = 1427, npc = 14624, x = 38.58, y = 28.26, z = 309.3 },
		{ faction = "A", map = 1428, npc = 1296, x = 85.05, y = 68.28, z = 187.6 },
		{ faction = "A", map = 1429, npc = 54, x = 41.43, y = 65.91, z = 58.5 },
		{ faction = "A", map = 1429, npc = 78, x = 47.27, y = 41.99, z = 82 },
		{ f = "e", faction = "A", map = 1429, npc = 896, x = 25.18, y = 73.89, z = 38.7 },
		{ faction = "A", map = 1429, npc = 959, x = 64.65, y = 69.55, z = 90.5 },
		{ faction = "A", map = 1429, npc = 1198, x = 83.16, y = 66.03, z = 47.4 },
		{ f = "e", faction = "AH", map = 1430, npc = 240568, x = 48.4, y = 78 },
		{ faction = "A", map = 1431, npc = 225, x = 73.64, y = 49.61, z = 27.1 },
		{ f = "e", faction = "AH", map = 1431, npc = 222684, x = 45.6, y = 51.2 },
		{ faction = "A", map = 1432, npc = 167, x = 33.88, y = 46.63, z = 324.4 },
		{ faction = "A", map = 1432, npc = 222, x = 42.72, y = 10.04, z = 310.4 },
		{ faction = "A", map = 1432, npc = 954, x = 82.84, y = 64.15, z = 407.8 },
		{ faction = "A", map = 1432, npc = 1214, x = 64.8, y = 66.25, z = 322.9 },
		{ faction = "A", map = 1432, npc = 1362, x = 24, y = 18.07, z = 327.2 },
		{ faction = "A", map = 1433, npc = 789, x = 21.81, y = 45.31, z = 64.4 },
		{ faction = "A", map = 1433, npc = 3097, x = 83.33, y = 70.95, z = 122.1 },
		{ faction = "A", map = 1433, npc = 256730, x = 10.28, y = 74.67, z = 56.6 },
		{ faction = "AH", map = 1434, npc = 2482, x = 28.34, y = 75.46, z = 6.8 },
		{ faction = "AH", map = 1434, npc = 2483, x = 35.67, y = 10.66, z = 11 },
		{ f = "e", faction = "AH", map = 1434, npc = 14921, x = 15.07, y = 16, z = 6.9 },
		{ faction = "A", map = 1436, npc = 1668, x = 57.55, y = 53.96, z = 33 },
		{ faction = "AH", map = 1436, npc = 1669, x = 43.43, y = 66.83, z = 50.6 },
		{ faction = "A", map = 1437, npc = 1441, x = 11.36, y = 59.55, z = 11.6 },
		{ faction = "A", map = 1437, npc = 2679, x = 25.64, y = 25.88, z = 8.7 },
		{ faction = "A", map = 1453, npc = 1287, x = 63.84, y = 68.51, z = 96.9 },
		{ faction = "A", map = 1453, npc = 1297, x = 58.59, y = 68.94, z = 102.4 },
		{ faction = "A", map = 1453, npc = 1309, x = 52.07, y = 83.54, z = 109.4 },
		{ faction = "A", map = 1453, npc = 1312, x = 52.78, y = 75.13, z = 97.5 },
		{ faction = "A", map = 1453, npc = 1319, x = 69.19, y = 57.64, z = 101.5 },
		{ faction = "A", map = 1453, npc = 1320, x = 71.81, y = 62.27, z = 98.8 },
		{ faction = "A", map = 1453, npc = 1323, x = 76.97, y = 61.23, z = 103.9 },
		{ faction = "A", map = 1453, npc = 1333, x = 73.18, y = 57.3, z = 104.4 },
		{ faction = "A", map = 1453, npc = 1348, x = 48.09, y = 55.03, z = 103.3 },
		{ faction = "A", map = 1453, npc = 1349, x = 53.52, y = 57.91, z = 101.9 },
		{ faction = "A", map = 1453, npc = 5509, x = 59.39, y = 33.66, z = 95.4 },
		{ faction = "A", map = 1453, npc = 5512, x = 63.14, y = 37.52, z = 95.4 },
		{ faction = "AH", map = 1453, npc = 12777, x = 75.89, y = 66.91, z = 109.8 },
		{ faction = "A", map = 1455, npc = 4259, x = 51.49, y = 42.64, z = 498.9 },
		{ faction = "A", map = 1455, npc = 5102, x = 36.21, y = 66.11, z = 502.1 },
		{ faction = "A", map = 1455, npc = 5119, x = 61.81, y = 88.93, z = 502.3 },
		{ faction = "A", map = 1455, npc = 5122, x = 71.95, y = 66.51, z = 512 },
		{ f = "e", faction = "A", map = 1455, npc = 5125, x = 53.85, y = 87.89, z = 505.4 },
		{ f = "e", faction = "A", map = 1455, npc = 5133, x = 23.13, y = 15.94, z = 502.3 },
		{ f = "e", faction = "A", map = 1455, npc = 5155, x = 38.25, y = 5.15, z = 512 },
		{ f = "e", faction = "A", map = 1459, npc = 4257, x = 43.41, y = 15.64 },
		{ faction = "AH", map = 2521, npc = 251364, x = 43.36, y = 23.49, z = 978.8 },
		{ faction = "AH", map = 2521, npc = 251913, x = 44.81, y = 44.36, z = 823.2 },
		{ faction = "AH", map = 2521, npc = 252479, x = 65.33, y = 79.99, z = 648.2 },
		{ faction = "AH", map = 2521, npc = 257422, x = 58.91, y = 75.44, z = 666.8 },
		{ faction = "AH", map = 2521, npc = 265756, x = 53.75, y = 81.29, z = 624.8 },
		{ faction = "AH", map = 2548, npc = 259766, x = 77.72, y = 51.92, z = 3.6 },
		{ faction = "A", map = 2548, npc = 259861, x = 64.29, y = 82.04, z = 40.1 },
		{ classes = { "HUNTER" }, faction = "A", map = 1455, npc = 5117, x = 69.86, y = 83.51, z = 507.8 },
		{ classes = { "HUNTER" }, faction = "A", map = 1426, npc = 1231, x = 45.77, y = 53.01, z = 407.8 },
		{ classes = { "HUNTER" }, faction = "A", map = 1426, npc = 895, x = 29.11, y = 67.44, z = 395.6 },
		{ classes = { "HUNTER" }, faction = "A", map = 1432, npc = 10930, x = 82.27, y = 62.27, z = 407.9 },
		{ classes = { "HUNTER" }, faction = "A", map = 1453, npc = 5517, x = 67.94, y = 35.72, z = 102.6 },
		{ classes = { "HUNTER" }, faction = "A", map = 1429, npc = 248415, x = 51.12, y = 40.65, z = 81 },
		{ classes = { "HUNTER" }, faction = "A", map = 1429, npc = 251507, x = 41.03, y = 66.25, z = 57.4 },
		{ classes = { "HUNTER" }, faction = "A", map = 1438, npc = 3596, x = 58.58, y = 40.53, z = 1381 },
		{ classes = { "HUNTER" }, faction = "A", map = 1438, npc = 3601, x = 56.62, y = 59.4, z = 1308.2 },
		{ classes = { "HUNTER" }, faction = "A", map = 1440, npc = 3963, x = 50.13, y = 67.86, z = 101.1 },
		{ classes = { "HUNTER" }, f = "e", faction = "A", map = 1442, npc = 8308, x = 52.9, y = 16.7, z = 153.3 },
		{ classes = { "HUNTER" }, f = "e", faction = "A", map = 1448, npc = 5501, x = 61.89, y = 23.58, z = 563.1 },
		{ classes = { "HUNTER" }, faction = "A", map = 1457, npc = 4138, x = 39.62, y = 5.89, z = 1368.9 },
		{ classes = { "HUNTER" }, faction = "AH", map = 2521, npc = 251376, x = 42.4, y = 23.78, z = 976.8 },
		{ classes = { "HUNTER" }, faction = "AH", map = 2521, npc = 252389, x = 59.58, y = 72.6, z = 675.3 },
		{ classes = { "HUNTER" }, faction = "AH", map = 2521, npc = 254084, x = 45.2, y = 44.28, z = 827.3 },
		{ faction = "AH", map = 1422, npc = 10857, x = 42.79, y = 83.81, z = 65.3 },
		{ faction = "A", map = 1422, npc = 12942, x = 42.97, y = 84.32, z = 62.7 },
		{ f = "e", faction = "A", map = 1424, npc = 8161, x = 98.7, y = 3.1, z = 131.6 },
		{ f = "e", faction = "AH", map = 1422, npc = 10856, x = 26.6, y = 55.2, z = 59.5 },
		{ f = "e", faction = "AH", map = 1422, npc = 11278, x = 68.12, y = 77.57, z = 62.1 },
		{ faction = "AH", map = 1424, npc = 3536, x = 80.04, y = 38.76, z = 88.3 },
		{ faction = "A", map = 1416, npc = 13217, x = 39.42, y = 81.55, z = 131.2 },
		{ f = "e", faction = "AH", map = 1416, npc = 3537, x = 53.6, y = 98.7 },
		{ faction = "A", map = 1416, npc = 28990, x = 20.11, y = 63.7, z = 93.4 },
		{ faction = "AH", map = 1416, npc = 275622, x = 14.7, y = 70.91 },
		{ faction = "A", map = 1424, npc = 3543, x = 51.15, y = 56.78, z = 15.3 },
		{ f = "e", faction = "A", map = 1416, npc = 275598, x = 12.63, y = 71.14 },
		{ f = "e", faction = "A", map = 1424, npc = 2404, x = 32.11, y = 44.42, z = 49.4 },
		{ faction = "A", map = 1417, npc = 15127, x = 45.95, y = 45.36, z = 21.9 },
		{ f = "e", faction = "AH", map = 1425, npc = 222686, x = 61.4, y = 34.4 },
		{ f = "e", faction = "A", map = 1421, npc = 3528, x = 46.4, y = 71.88, z = 19 },
		{ faction = "AH", map = 1421, npc = 3534, x = 43.83, y = 84.52, z = 29.4 },
		{ faction = "A", map = 1437, npc = 2679, x = 25.64, y = 25.88, z = 8.7 },
		{ faction = "AH", map = 1423, npc = 16376, x = 71.24, y = 49.9, z = 81.9 },
		{ faction = "A", map = 1437, npc = 1454, x = 8.06, y = 55.95, z = 16.1 },
		{ f = "e", faction = "A", map = 1455, npc = 5155, x = 38.25, y = 5.15, z = 512 },
		{ f = "e", faction = "A", map = 1455, npc = 5133, x = 23.13, y = 15.94, z = 502.3 },
		{ faction = "A", map = 1455, npc = 4259, x = 51.49, y = 42.64, z = 498.9 },
		{ faction = "A", map = 1455, npc = 5107, x = 32.21, y = 58.13, z = 505.2 },
		{ faction = "A", map = 1455, npc = 5123, x = 72.27, y = 65.76, z = 505.4 },
		{ faction = "A", map = 1432, npc = 222, x = 42.72, y = 10.04, z = 310.4 },
		{ faction = "A", map = 1432, npc = 1362, x = 24, y = 18.07, z = 327.2 },
		{ f = "e", faction = "A", map = 1455, npc = 5126, x = 54.86, y = 87.41, z = 512.1 },
		{ faction = "A", map = 1432, npc = 1469, x = 35.87, y = 43.6, z = 341.8 },
		{ faction = "A", map = 1426, npc = 3177, x = 62.89, y = 49.8, z = 406.2 },
		{ faction = "A", map = 1426, npc = 3162, x = 30.14, y = 45.3, z = 394.2 },
		{ faction = "A", map = 1426, npc = 1690, x = 45.26, y = 51.63, z = 397.4 },
		{ faction = "A", map = 1426, npc = 1698, x = 68.77, y = 55.89, z = 383.2 },
		{ faction = "A", map = 1432, npc = 1214, x = 64.8, y = 66.25, z = 322.9 },
		{ faction = "A", map = 1432, npc = 1687, x = 83.06, y = 63.17, z = 407.8 },
		{ faction = "A", map = 1426, npc = 836, x = 28.69, y = 66.45, z = 392.8 },
		{ faction = "AH", map = 1427, npc = 14624, x = 38.58, y = 28.26, z = 309.3 },
		{ faction = "AH", map = 1418, npc = 9179, x = 42.29, y = 52.58, z = 241.2 },
		{ faction = "A", map = 1427, npc = 11703, x = 41.34, y = 74.81, z = 254.8 },
		{ f = "e", faction = "AH", map = 1418, npc = 9544, x = 4.9, y = 94.7, z = 165.4 },
		{ faction = "A", map = 1428, npc = 1296, x = 85.05, y = 68.28, z = 187.6 },
		{ faction = "A", map = 1453, npc = 5509, x = 59.39, y = 33.66, z = 95.4 },
		{ faction = "A", map = 1453, npc = 5512, x = 63.14, y = 37.52, z = 95.4 },
		{ faction = "A", map = 1453, npc = 1324, x = 76.97, y = 57.6, z = 104.5 },
		{ faction = "A", map = 1453, npc = 1333, x = 73.18, y = 57.3, z = 104.4 },
		{ faction = "A", map = 1453, npc = 1319, x = 69.19, y = 57.64, z = 101.5 },
		{ faction = "A", map = 1453, npc = 1320, x = 71.81, y = 62.27, z = 98.8 },
		{ faction = "A", map = 1453, npc = 1348, x = 48.09, y = 55.03, z = 103.3 },
		{ faction = "A", map = 1453, npc = 1349, x = 53.52, y = 57.91, z = 101.9 },
		{ faction = "A", map = 1453, npc = 12805, x = 76.8, y = 65.96, z = 101.1 },
		{ faction = "AH", map = 1453, npc = 12777, x = 75.89, y = 66.91, z = 109.8 },
		{ faction = "A", map = 1429, npc = 1213, x = 47.63, y = 41.46, z = 82 },
		{ faction = "A", map = 1453, npc = 1294, x = 61.91, y = 67.18, z = 97.3 },
		{ faction = "A", map = 1453, npc = 1299, x = 58, y = 67.08, z = 99.6 },
		{ faction = "AH", map = 2548, npc = 259766, x = 77.72, y = 51.92, z = 3.6 },
		{ faction = "A", map = 1453, npc = 1315, x = 52.86, y = 75.08, z = 97.5 },
		{ faction = "A", map = 1453, npc = 1314, x = 53.26, y = 81.96, z = 91 },
		{ faction = "A", map = 1433, npc = 3088, x = 18.64, y = 41.42, z = 89 },
		{ faction = "A", map = 1429, npc = 1198, x = 83.16, y = 66.03, z = 47.4 },
		{ faction = "A", map = 1429, npc = 74, x = 41.34, y = 65.72, z = 58.4 },
		{ faction = "A", map = 1429, npc = 959, x = 64.65, y = 69.55, z = 90.5 },
		{ faction = "A", map = 1433, npc = 256730, x = 10.28, y = 74.67, z = 56.6 },
		{ faction = "A", map = 2548, npc = 259861, x = 64.29, y = 82.04, z = 40.1 },
		{ faction = "A", map = 1433, npc = 3097, x = 83.33, y = 70.95, z = 122.1 },
		{ faction = "A", map = 1429, npc = 1645, x = 25.28, y = 73.91, z = 38.7 },
		{ faction = "A", map = 1431, npc = 228, x = 73.05, y = 44.58, z = 26.3 },
		{ f = "e", faction = "AH", map = 1431, npc = 222684, x = 45.6, y = 51.2 },
		{ faction = "A", map = 1436, npc = 1668, x = 57.55, y = 53.96, z = 33 },
		{ faction = "A", map = 1419, npc = 5508, x = 66, y = 17.31, z = 66.8 },
		{ f = "e", faction = "AH", map = 1430, npc = 240568, x = 48.4, y = 78 },
		{ faction = "AH", map = 1436, npc = 1669, x = 43.43, y = 66.83, z = 50.6 },
		{ faction = "AH", map = 1434, npc = 2483, x = 35.67, y = 10.66, z = 11 },
		{ f = "e", faction = "AH", map = 1434, npc = 222413, x = 15.2, y = 15.6 },
		{ faction = "AH", map = 1434, npc = 2839, x = 28.23, y = 74.61, z = 6.7 },
		{ faction = "AH", map = 1413, npc = 3491, x = 62.23, y = 37.5, z = 8.2 },
		{ faction = "AH", map = 1413, npc = 3658, x = 56.54, y = 36.94 },
		{ faction = "AH", map = 1413, npc = 3683, x = 41.78, y = 38.73, z = 91.9 },
		{ faction = "A", map = 1413, npc = 263569, x = 63.42, y = 58.76, z = 1.2 },
		{ faction = "A", map = 1438, npc = 3588, x = 58.71, y = 39.72, z = 1322.8 },
		{ faction = "A", map = 1438, npc = 3609, x = 56.2, y = 59.51, z = 1308.9 },
		{ faction = "A", map = 1439, npc = 4183, x = 37.5, y = 40.35, z = 8.3 },
		{ faction = "A", map = 1440, npc = 3951, x = 50.2, y = 67.2, z = 101.8 },
		{ faction = "A", map = 1440, npc = 3952, x = 34.44, y = 49.57, z = 111.2 },
		{ f = "e", faction = "A", map = 1440, npc = 14753, x = 61.49, y = 83.86, z = 126.3 },
		{ f = "e", faction = "AH", map = 1440, npc = 222685, x = 89.4, y = 40.4 },
		{ f = "e", faction = "A", map = 1441, npc = 1695, x = 7.6, y = 17.9, z = -36.6 },
		{ faction = "AH", map = 1441, npc = 3053, x = 80.34, y = 76.92, z = -58.7 },
		{ faction = "AH", map = 1442, npc = 4085, x = 62.72, y = 40.25, z = 104.6 },
		{ faction = "AH", map = 1442, npc = 4086, x = 58.17, y = 51.69, z = 65.5 },
		{ faction = "A", map = 1442, npc = 4188, x = 35.38, y = 6.9, z = 234.9 },
		{ faction = "A", map = 1443, npc = 1322, x = 67.87, y = 8.42, z = 168.1 },
		{ faction = "A", map = 1444, npc = 7852, x = 30.56, y = 42.73, z = 10.1 },
		{ f = "e", faction = "AH", map = 1444, npc = 222687, x = 48.4, y = 12.4 },
		{ faction = "A", map = 1445, npc = 4886, x = 64.61, y = 50.4, z = 16.9 },
		{ faction = "AH", map = 1446, npc = 5411, x = 51.41, y = 28.74, z = 8.8 },
		{ faction = "A", map = 1447, npc = 14301, x = 11.92, y = 78.34, z = 109.2 },
		{ faction = "A", map = 1448, npc = 15315, x = 62.37, y = 25.74, z = 574.7 },
		{ faction = "AH", map = 1449, npc = 3000, x = 43.99, y = 7.24, z = -202.8 },
		{ faction = "AH", map = 1450, npc = 4184, x = 51.86, y = 33.05, z = 493.1 },
		{ f = "e", faction = "AH", map = 1451, npc = 15176, x = 51.23, y = 38.86, z = 42.6 },
		{ faction = "AH", map = 1452, npc = 11182, x = 61.62, y = 37.96, z = 721.5 },
		{ faction = "AH", map = 1454, npc = 12792, x = 37.23, y = 64.59, z = 56.2 },
		{ faction = "A", map = 1457, npc = 4164, x = 59.11, y = 46.34, z = 1330.9 },
		{ faction = "A", map = 1457, npc = 4171, x = 65.08, y = 60.35, z = 1333.1 },
		{ f = "e", faction = "A", map = 1457, npc = 4175, x = 60.67, y = 72.48, z = 1333.1 },
		{ f = "e", faction = "A", map = 1457, npc = 4234, x = 56.13, y = 88.91, z = 1330.1 },
		{ f = "e", faction = "A", map = 1457, npc = 4236, x = 52.9, y = 80.5, z = 1337.4 },
		{ f = "e", faction = "A", map = 1459, npc = 4257, x = 43.41, y = 15.64 },
		{ faction = "AH", map = 2482, npc = 243855, x = 68.83, y = 47.43 },
		{ faction = "A", map = 2482, npc = 265866, x = 15.6, y = 50.66 },
		{ faction = "AH", map = 2521, npc = 251364, x = 43.36, y = 23.49, z = 978.8 },
		{ faction = "AH", map = 2521, npc = 251913, x = 44.81, y = 44.36, z = 823.2 },
		{ faction = "AH", map = 2521, npc = 252479, x = 65.33, y = 79.99, z = 648.2 },
		{ faction = "AH", map = 2521, npc = 257422, x = 58.91, y = 75.44, z = 666.8 },
		{ faction = "AH", map = 2521, npc = 265756, x = 53.75, y = 81.29, z = 624.8 },
		{ classes = { "HUNTER" }, faction = "A", map = 1453, npc = 5515, x = 67.35, y = 36.3, z = 95.5 },
		{ classes = { "HUNTER" }, faction = "A", map = 1455, npc = 5115, x = 70.97, y = 89.93, z = 510.4 },
	},
	steps = {
		{
			title = "{zone:1451}",
			goals = {
				{ area = 3425, f = "e", map = 1451, t = "goto", text = "{area:3425}", x = 51.6, y = 38.6, z = 55.1 },
			},
		},
		{
			note = "Ride on west to {area:3425}. {npc:15189} stands upstairs in his building: go up inside, the arrow cannot tell the floors apart.", title = "{area:3425}",
			goals = {
				{ area = 3425, location = "Cenarion Hold", map = 1451, node = 73, npc = 15177, t = "getfp", x = 50.59, y = 34.5, z = 89.1 },
				{ crumbs = { 8275, 8276 }, map = 1451, minLevel = 54, npc = 15191, qlvl = 55, quest = 8280, t = "accept", x = 51.08, y = 38.06, z = 42.2 },
				{ map = 1451, minLevel = 54, note = "{npc:15183}: the tablet fragments come from the Twilight dig", npc = 15183, qlvl = 58, quest = 8284, t = "accept", x = 49.57, y = 37.34, z = 52.1 },
			},
		},
		{
			note = "Dredge Strikers dig in the dunes north-west of the hold; Stonelash Scorpids and Sand Skitterers roam all around.\nCareful: {npc:15185} (62, elite) guard the Caverns of Time's mouth in the south-west, around 21,82: stay out of there.", title = "{zone:1451}: kill these as you meet them",
			goals = {
				{ count = 15, f = "e", lvl = 56, map = 1451, npc = 11740, oi = 1, quest = 8280, spotsPacked = "53.9,32.1,7.7,87,4;54.9,28.4,,49,2;57.2,23.6,,55,4;63.3,22.1,,53,3;67.5,31.1,,49,2;72.4,37.5,,49,2;67.5,47.1,5.1,49,1;60.2,41.7,4.2,49,1;43.6,37.9,,66,4;37.8,34.4,,53,4;32.7,25.4,,49,3;35.6,17.1,,49,2;55.3,12.5,,59,4;59.9,31.7,,70,4,1;52.6,18.4,,87,7,1;61.2,27.3,,49,2,1;55.9,17.7,0.7,49,1,1;38.4,28.5,,49,2,1;63.8,39.2,-0.1,59,3,1;59.9,15.5,,69,4,1;64.9,44.4,,49,2,1;34.3,31.1,,49,2,1;68.7,40.8,,49,2,1;70.6,31.5,,49,2,1", spread = true, t = "kill", target = "Dredge Striker", x = 51.43, y = 31.98, z = 19.7 },
			},
		},
		{
			note = "Back to {area:3425}. {npc:15189} stands upstairs in his building: go up inside, the arrow cannot tell the floors apart.", title = "{area:3425}",
			goals = {
				{ map = 1451, npc = 15191, quest = 8280, t = "turnin", x = 51.08, y = 38.06, z = 42.2 },
				{ map = 1451, minLevel = 54, npc = 15191, pre = { 8280 }, qlvl = 57, quest = 8281, t = "accept", x = 51.08, y = 38.06, z = 42.2 },
			},
		},
		{
			note = "From the hold, west into the sands: Dredge Crushers dig there; Stonelash Pincers, Flayers and Rock Stalkers hunt the same sands.", title = "{zone:1451}: kill these as you meet them",
			goals = {
				{ count = 20, f = "e", lvl = 58, map = 1451, note = "{npc:11741} walks around here: look inside the circle on the map", npc = 11741, oi = 1, quest = 8281, spotsPacked = "44,49.7,,50,2;49.4,56.7,,89,7;52.8,65,,50,2;57.8,59,4.5,50,1;63.3,62.5,,50,2;42.1,62.8,,50,2;33.1,62.4,,76,3;34.8,53.9,,50,2;32.7,45.7,,73,4;32.4,31.3,4.2,50,1;21,36.8,0.4,50,1;20.1,47.3,-1,50,1;40.1,50.8,,50,4,1;38.5,55.9,,50,4,1;48.2,62.9,-0.9,50,1,1;35.1,39.1,,92,5,1;37.8,62.6,1.2,97,4,1;55.1,56.8,-0.3,50,1,1;54,61.1,,50,5,1;29.1,42.3,,135,10,1;27.4,27.8,,50,2,1;21,40.9,,50,2,1", spread = true, t = "kill", target = "Dredge Crusher", x = 44.21, y = 48.19, z = 3.3 },
			},
		},
		{
			note = "{npc:15189} stands upstairs in his building: go up inside, the arrow cannot tell the floors apart.", title = "{area:3425}",
			goals = {
				{ map = 1451, npc = 15191, quest = 8281, t = "turnin", x = 51.08, y = 38.06, z = 42.2 },
				{ candidates = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114 }, t = "vendor" },
			},
		},
		{
			note = "The Twilight's Hammer dig fills the north-west corner: tablet fragments lie on the ground and the Dust Stormers and Desert Rumblers carry them too. Every cultist can drop an {item:20404}: keep twenty, ten for {npc:15306} and ten for {npc:15194} later.\nCareful: take the texts from the Twilight Avengers and Geolords; leave the Twilight Flamereavers (60) and stay out of the hive's mouth, where the {area:2742} elites (59-60) wait.\nThe {area:2742} silithids sometimes drop {quest:8308}: keep it for Bronzebeard's Encampment in the south.", title = "{area:2742}: kill these as you meet them",
			goals = {
				{ count = 8, f = "e", fromId = 180436, fromKind = "object", item = 20378, map = 1451, note = "Twilight Tablet Fragments", oi = 1, quest = 8284, spotsPacked = "19.72,22.1,3.6,0;19.8,9.68,,0;20.6,7.85,,0;20.72,10.25,21.7,0;21,18.08,,0;21.46,10.81,,0;21.48,7.57,33.9,0;21.78,10.33,,0;22.02,14.5,,0;22.25,18.72,,0;22.67,8.3,28.9,0;23.98,13.69,,0;24.03,15.51,,0;24.1,9.7,,0;24.4,11.76,,0;26.44,15.9,23.2,0;26.59,13.2,,0;27.43,10.48,,0;28.4,11.71,15.1,0", t = "collect", x = 22, y = 14.5 },
			},
		},
		{
			title = "{area:3425}",
			goals = {
				{ map = 1451, npc = 15183, quest = 8284, t = "turnin", x = 49.57, y = 37.34, z = 52.1 },
				{ map = 1451, minLevel = 54, npc = 15183, pre = { 8284 }, qlvl = 59, quest = 8285, t = "accept", x = 49.57, y = 37.34, z = 52.1 },
			},
		},
		{
			note = "The hermit hides among the rocks south-east of {area:2738}.", title = "{npc:15194}",
			goals = {
				{ f = "e", map = 1451, note = "Below ground", npc = 15194, quest = 8285, t = "turnin", x = 67.19, y = 69.76, z = 11.5 },
				{ f = "e", map = 1451, minLevel = 54, npc = 15194, pre = { 8285 }, qlvl = 60, quest = 8279, t = "accept", x = 67.19, y = 69.76, z = 11.5 },
			},
		},
		{
			note = "Careful: the Twilight Keepers are level 60: clear the cultists around each one first and fight the keeper at full health.\n{npc:11803} holds the cultists' camp in the far south-west.", title = "The {area:3098}",
			goals = {
				{ count = 1, f = "e", fromId = 11803, fromKind = "npc", fromNpcs = { { npc = 11803, npcName = "Twilight Keeper Exeter" } }, item = 20395, map = 1451, oi = 2, quest = 8279, t = "collect", x = 16.09, y = 86.37, z = 7.1 },
			},
		},
		{
			note = "Ride north along the west side to Mayna's small camp.\nCareful: Mayna is level 60: clear her camp first and fight her at full health.", title = "{npc:15200}",
			goals = {
				{ count = 1, f = "e", fromId = 15200, fromKind = "npc", fromNpcs = { { npc = 15200, npcName = "Twilight Keeper Mayna" } }, item = 20394, map = 1451, oi = 1, quest = 8279, t = "collect", x = 26.35, y = 36.62, z = 1.7 },
			},
		},
		{
			note = "Havunth's camp sits just west of {area:3425}.\nCareful: Havunth is level 60: clear his camp first and fight him at full health.", title = "{npc:11804}",
			goals = {
				{ count = 1, f = "e", fromId = 11804, fromKind = "npc", fromNpcs = { { npc = 11804, npcName = "Twilight Keeper Havunth" } }, item = 20396, map = 1451, oi = 3, quest = 8279, t = "collect", x = 40.86, y = 42.22, z = 0.9 },
			},
		},
		{
			note = "Ride back south-east to the hermit.", title = "{npc:15194}",
			goals = {
				{ f = "e", map = 1451, note = "Below ground", npc = 15194, quest = 8279, t = "turnin", x = 67.19, y = 69.76, z = 11.5 },
				{ f = "e", map = 1451, minLevel = 54, npc = 15194, pre = { 8279 }, qlvl = 60, quest = 8287, t = "accept", x = 67.19, y = 69.76, z = 11.5 },
			},
		},
		{
			note = "{npc:15190} stands upstairs in his building: go up inside, the arrow cannot tell the floors apart.", title = "{area:3425}",
			goals = {
				{ f = "e", map = 1451, npc = 15181, quest = 8287, t = "turnin", x = 49.2, y = 34.18, z = 57.4 },
			},
		},
		{
			title = "Fly to {area:541}",
			goals = {
				{ f = "e", map = 1446, t = "goto", text = "{area:976} flight master", x = 51, y = 29.3 },
				{ area = 541, location = "Marshal's Refuge", node = 79, t = "fly" },
			},
		},
		{
			note = "Fly from {area:976} to {area:541}. {npc:9997}'s friend {npc:9999} has gone missing; {npc:8737} stands at the back of the refuge, with {npc:9117} in the cave behind him; {npc:9618} stands just outside, on the way out east.", title = "{area:541}",
			goals = {
				{ map = 1449, minLevel = 50, npc = 9997, qlvl = 55, quest = 4492, spotsPacked = "43.6,8.5,-203.8,15,2", t = "accept", x = 43.59, y = 8.49, z = -203.8 },
				{ map = 1449, minLevel = 49, note = "The wooden sign beside {npc:9997}", object = 174682, qlvl = 55, quest = 4501, t = "accept", x = 43.54, y = 8.28, z = -202.6 },
			},
		},
		{
			note = "The pylon stands on the slope east of the refuge. {npc:9166} circle the slopes around it: they count for {npc:9997}.\nCareful: {npc:6584} (60), a rare devilsaur, roams the crater's west around 27,46: if you meet him, ride away.", title = "Northern Pylon",
			goals = {
				{ count = 10, f = "e", map = 1449, npc = 9166, oi = 1, quest = 4501, spotsPacked = "56.8,11.7,,56,7,,52;57.2,8.5,,40,8,,52;50.51,11.09,,23,3,,52;43.6,87.1,-227.3,52,6,,52;43.6,91.3,,40,5,,52;50.5,88.69,,20,1,,52;56.9,90.7,-215.1,43,8,,52;57.3,87.4,-237,46,4,,52;62.46,38.39,,18,,1;68.42,35.66,,30,,1;55.79,64.31,,65,,1;44.96,66.55,,31,,1;53.96,71.3,,51,,1", spread = true, t = "kill", target = "Pterrordax", x = 56.4, y = 11.4, z = -228.2 },
				{ count = 15, f = "e", lvl = 54, map = 1449, npc = 9167, oi = 2, quest = 4501, spotsPacked = "39.2,19.6,-275.1,40,2;38.6,29.3,,40,3;40.2,31.4,,40,1;41.75,37.75,-271.6,47,4;38.1,38.3,,40,3;37,41.3,,40,6;34.6,39.7,,40,2;32.6,37.2,-272,40,2;31,33.8,,40,2;29.2,31.5,-272.1,53,4;30.7,28.8,,40,2;32.4,26,,40,1;32.53,24.89,,27;34.4,29.9,,40,3;33.2,32,,40,1;35.8,35.3,-271.4,40,5;32.5,42.7,,40,3;34.4,44.9,,40,3;38.8,50.2,,40,4;40.2,48.5,,40,2;41.5,52.8,,40,2;40.6,65.1,,40,4;39.6,68.4,,40,1;36.51,71.28,-270.8,38,1;34.6,65.3,,40,2;32.2,67.2,,40,2;32.4,78.6,,40,2;40.13,77.25,,34,2;27.7,55,,40,4;23.8,59.8,-225.7,58,7;21.3,60,,44,9;28.5,46.9,-269.7,40,3;26.9,38.6,-272,40,5;29.2,36.8,,40,1;27.3,34.2,,40,2;21.3,40.2,-212.3,41,6;36.4,26.6,,40,2,1;41.9,29.6,,40,4,1;36.1,32.2,,40,3,1;37.8,34.8,,40,2,1;39.6,42.2,,40,1,1;39,45,,40,3,1;28.8,41.7,,40,5,1;31.1,44.8,-271.5,40,4,1;24.5,39.8,,57,10,1;26.5,44.2,,57,5,1;23.1,50,-229.4,40,5,1;36.5,63.2,,40,2,1;26.3,64.2,-272.1,40,4,1;31.3,71.2,-267.9,40,2,1;36.5,77.7,,48,5,1", spread = true, t = "kill", target = "Frenzied Pterrordax", x = 39, y = 19.4, z = -275.1 },
			},
		},
		{
			note = "The gorillas live on {area:1943}, just east of the pylon: take the pelts for {npc:9619} now, while you are up here. Stay out of the deepest cave: {npc:9622} is level 55.\nCareful: Un'Goro Gorillas (level 50-51) call for help from allies within 20 yd once they drop to 25% health. There is a cave full of apes in the area, and fighting there brings many adds.", title = "{area:1943}: kill these as you meet them", when = { { k = "onquest", q = { 4289 } } },
			goals = {
				{ count = 2, f = "e", fromId = 6514, fromKind = "npc", fromNpcs = { { npc = 6514, npcName = "Un'Goro Gorilla" } }, item = 11478, lvl = 51, map = 1449, note = "{item:11478}; below ground", oi = 1, quest = 4289, spotsPacked = "68.5,16.9,-270,42,4;67.9,14.9,,46,8;65.5,15.9,-259.2,52,7;62.6,19.7,-273.7,15,1;62.2,17.4,-270.2,69,5", t = "collect", x = 67.66, y = 16.62, z = -257.1 },
				{ count = 2, f = "e", fromId = 6513, fromKind = "npc", fromNpcs = { { npc = 6513, npcName = "Un'Goro Stomper" } }, item = 11479, lvl = 52, map = 1449, note = "{item:11479}; below ground", oi = 2, quest = 4289, spotsPacked = "68.5,16.9,-270,42,4;67.9,14.9,,46,8;65.5,15.9,-259.2,52,7;62.2,17.4,-270.2,69,5;62.6,19.7,-273.7,15,1,1", t = "collect", x = 67.66, y = 16.62, z = -257.1 },
				{ count = 2, f = "e", fromId = 6516, fromKind = "npc", fromNpcs = { { npc = 6516, npcName = "Un'Goro Thunderer" } }, item = 11480, lvl = 53, map = 1449, note = "{item:11480}; below ground", oi = 3, quest = 4289, spotsPacked = "68.5,16.9,-270,42,4;67.9,14.9,,46,8;65.5,15.9,-259.2,52,7;62.2,17.4,-270.2,69,5;62.6,19.7,-273.7,15,1,1", t = "collect", x = 67.66, y = 16.62, z = -257.1 },
			},
		},
		{
			title = "{area:541}",
			goals = {
				{ map = 1449, npc = 9997, quest = 4501, spotsPacked = "43.6,8.5,-203.8,15,2", t = "turnin", x = 43.6, y = 8.65, z = -203.8 },
				{ map = 1449, minLevel = 48, npc = 9270, qlvl = 53, quest = 3881, t = "accept", x = 43.82, y = 7.24, z = -200.2 },
			},
		},
		{
			note = "{npc:9619} camps at the foot of the ramp into the crater.", title = "{npc:9619}",
			goals = {
				{ map = 1449, minLevel = 48, npc = 9619, pre = { 4291 }, qlvl = 56, quest = 4292, t = "accept", x = 71.51, y = 76.01, z = -254.3 },
				{ map = 1449, minLevel = 47, note = "The pelts come from the gorillas on {area:1943}", npc = 9619, qlvl = 55, quest = 4289, t = "accept", x = 71.51, y = 76.01, z = -254.3 },
			},
		},
		{
			title = "{npc:9619}", when = { { k = "complete", q = 4289 } },
			goals = {
				{ map = 1449, npc = 9619, quest = 4289, t = "turnin", x = 71.51, y = 76.01, z = -254.3 },
				{ map = 1449, minLevel = 50, npc = 9619, pre = { 4289 }, qlvl = 55, quest = 4301, t = "accept", x = 71.51, y = 76.01, z = -254.3 },
			},
		},
		{
			note = "The gorillas live on {area:1943}, east of {area:541}. Keep their pelts for {npc:9619}. Stay out of the deepest cave: {npc:9622} is level 55.\nCareful: Un'Goro Gorillas (level 50-51) call for help from allies within 20 yd once they drop to 25% health. There is a cave full of apes in the area, and fighting there brings many adds.", title = "{area:1943}: kill these as you meet them", when = { { k = "onquest", q = { 4289 } } },
			goals = {
				{ count = 2, f = "e", fromId = 6514, fromKind = "npc", fromNpcs = { { npc = 6514, npcName = "Un'Goro Gorilla" } }, item = 11478, lvl = 51, map = 1449, note = "{item:11478}; below ground", oi = 1, quest = 4289, spotsPacked = "62.6,19.7,-273.7,15,1;62.2,17.4,-270.2,69,5;65.5,15.9,-259.2,52,7;68.5,16.9,-270,42,4;67.9,14.9,,46,8", t = "collect", x = 62.63, y = 19.67, z = -273.7 },
				{ count = 2, f = "e", fromId = 6513, fromKind = "npc", fromNpcs = { { npc = 6513, npcName = "Un'Goro Stomper" } }, item = 11479, lvl = 52, map = 1449, note = "{item:11479}; below ground", oi = 2, quest = 4289, spotsPacked = "62.2,17.4,-270.2,69,5;65.5,15.9,-259.2,52,7;68.5,16.9,-270,42,4;67.9,14.9,,46,8;62.6,19.7,-273.7,15,1,1", t = "collect", x = 62.63, y = 19.67, z = -273.7 },
				{ count = 2, f = "e", fromId = 6516, fromKind = "npc", fromNpcs = { { npc = 6516, npcName = "Un'Goro Thunderer" } }, item = 11480, lvl = 53, map = 1449, note = "{item:11480}; below ground", oi = 3, quest = 4289, spotsPacked = "62.2,17.4,-270.2,69,5;65.5,15.9,-259.2,52,7;68.5,16.9,-270,42,4;67.9,14.9,,46,8;62.6,19.7,-273.7,15,1,1", t = "collect", x = 62.63, y = 19.67, z = -273.7 },
			},
		},
		{
			title = "{npc:9619}", when = { { k = "onquest", q = { 4289 } } },
			goals = {
				{ map = 1449, npc = 9619, quest = 4289, t = "turnin", x = 71.51, y = 76.01, z = -254.3 },
				{ map = 1449, minLevel = 50, npc = 9619, pre = { 4289 }, qlvl = 55, quest = 4301, t = "accept", x = 71.51, y = 76.01, z = -254.3 },
			},
		},
		{
			note = "Ride north along the east side to the gorilla plateau. {npc:9622}, a level 55 gorilla, sits in its deepest cave: clear the gorillas at the cave mouth first.", title = "{npc:9622}",
			goals = {
				{ count = 1, f = "e", fromId = 9622, fromKind = "npc", fromNpcs = { { npc = 9622, npcName = "U'cha" } }, item = 11476, map = 1449, note = "Below ground", oi = 1, quest = 4301, t = "collect", x = 68.14, y = 12.56, z = -261.8 },
			},
		},
		{
			note = "{npc:9684}'s lair lies in the jungle north of {npc:9619}, below the eastern cliffs: use {item:11568} there.\nCareful: {npc:9684} is level 56, a level or two over you here: start at full health, and clear the raptors around the lair first.", title = "{npc:9684}",
			goals = {
				{ count = 1, f = "e", fromId = 9684, fromKind = "npc", fromNpcs = { { npc = 9684, npcName = "Lar'korwi" } }, item = 11510, map = 1449, oi = 1, quest = 4292, t = "collect", x = 79.65, y = 49.83 },
			},
		},
		{
			note = "The pylon stands on the eastern cliffs above {npc:9684}'s lair; the expedition's {item:11113} sits at the abandoned camp in the eastern jungle.", title = "Eastern Pylon and the crate",
			goals = {
				{ count = 1, f = "e", fromId = 161526, fromKind = "object", item = 11113, map = 1449, oi = 1, quest = 3881, t = "collect", x = 68.41, y = 36.58, z = -272.2 },
			},
		},
		{
			note = "Cross the south of the crater to {npc:9619} by the ramp.", title = "{npc:9619}", when = { { k = "onquest", q = { 4301, 4292 } } },
			goals = {
				{ map = 1449, npc = 9619, quest = 4301, t = "turnin", x = 71.51, y = 76.01, z = -254.3 },
				{ map = 1449, npc = 9619, quest = 4292, t = "turnin", x = 71.51, y = 76.01, z = -254.3 },
			},
		},
		{
			note = "West across the south of the crater: Dinosaur Bones lie on the ground in the south-west, among the stegodons: those are elite, pick the bones up around them and take the rest from the Diemetradons. The expedition's {item:11112} lies in the south-west jungle.\nCareful: Gruff (57), a rare devilsaur, prowls the south around 38,75: if you meet him, ride away.", title = "Bones and equipment",
			goals = {
				{ count = 1, f = "e", fromId = 161521, fromKind = "object", item = 11112, map = 1449, oi = 2, quest = 3881, spotsPacked = "38.34,65.87,-271.8,0;38.47,66.31,-271.8,0", t = "collect", x = 38.47, y = 66.31, z = -271.8 },
			},
		},
		{
			note = "North-east from the pylon to {area:543}: {npc:10302} the goblin sits by the water.", title = "{npc:10302}",
			goals = {
				{ map = 1449, minLevel = 51, npc = 10302, qlvl = 55, quest = 974, spotsPacked = "30.9,50.4,-269.1,15,2", t = "accept", x = 30.83, y = 50.54, z = -269.1 },
			},
		},
		{
			note = "Ride east to {area:537}, climb it and use {npc:10541} at the lava vents near the top.", title = "{npc:10541}",
			goals = {
				{ f = "e", map = 1449, object = 148503, oi = 1, quest = 974, t = "interact", x = 49.69, y = 45.64, z = -187.9 },
			},
		},
		{
			note = "Back west to {npc:10302} at the hot springs.", title = "{npc:10302}",
			goals = {
				{ map = 1449, npc = 10302, quest = 974, spotsPacked = "30.9,50.4,-269.1,15,2", t = "turnin", x = 30.94, y = 50.25, z = -269.1 },
				{ map = 1449, minLevel = 51, note = "Ends with {npc:9298} in {zone:1452}, later in this guide: keep it", npc = 10302, pre = { 974 }, qlvl = 55, quest = 980, spotsPacked = "30.9,50.4,-269.1,15,2", t = "accept", x = 30.94, y = 50.25, z = -269.1 },
			},
		},
		{
			note = "{npc:9999} sits on the south-east slope of {area:537}, in the middle of the crater.", title = "{npc:9999}",
			goals = {
				{ map = 1449, note = "Below ground", npc = 9999, quest = 4492, t = "turnin", x = 51.84, y = 49.92, z = -231.4 },
			},
		},
		{
			title = "{npc:9997}",
			goals = {
				{ map = 1449, npc = 9270, quest = 3881, t = "turnin", x = 43.82, y = 7.24, z = -200.2 },
			},
		},
		{
			title = "Fly to {area:2255}",
			goals = {
				{ area = 2255, location = "Everlook", node = 52, t = "fly" },
			},
		},
		{
			note = "{npc:9298} camps beside the hot springs at the western end of the road.", title = "{npc:9298}",
			goals = {
				{ crumbs = { 6603 }, map = 1452, minLevel = 52, npc = 9298, qlvl = 56, quest = 5082, spotsPacked = "31.1,45.4,,17,2", t = "accept", x = 31.2, y = 45.13, z = 541.5 },
			},
		},
		{
			note = "The western Winterfall camp sits in the hills between {npc:9298} and the tunnel. Any furbolg here can drop an {item:12771} (about one in ten: it comes within the kills these quests need): right-click it. They also drop Winterfall Ritual Totems (about one in thirty) and {item:14047}, which only matter if you are Neutral (the totem) or Friendly ({npc:11557}'s {item:14047}) with the Timbermaw: keep them then.\nCareful: the Pathfinders are 53 and the Totemics 54, but the Den Watchers inside the camp are 55: take the camp from its edge and pull one at a time.", title = "{area:2246}: kill these as you meet them",
			goals = {
				{ f = "e", fromNpcs = { { npc = 7441, npcName = "Winterfall Totemic" }, { npc = 7438, npcName = "Winterfall Ursa" }, { npc = 7439, npcName = "Winterfall Shaman" }, { npc = 7440, npcName = "Winterfall Den Watcher" }, { npc = 7442, npcName = "Winterfall Pathfinder" }, { npc = 10916, npcName = "Winterfall Runner" } }, fromNpcsAt = "1,5,4,6;5,1,4,6;4,1,5,6;6,5,1,4;1,5,4;5,4,1;5,1,4;2,4,3;2,3,4;3,2,4;4,2,3;4,2,3;5,1,4,6;5,1,4,6;5,1,4,6;5,1,4;4,2,3;2,3,4", item = 12771, lvl = 54, map = 1452, spotsPacked = "32.8,37.3,,45,4,,55;34.7,37,578.7,40,1;30.3,36.3,557.5,54,8,,56;27.9,34.5,587.9,40,1,,57;39.6,43.5,,58,7,,55;41.1,42.9,,51,6,,56;42.2,44.4,,40,2;65.5,37.8,771.3,51,4,,58;67.3,39.5,,56,4,,58;69.5,38.3,,40,1,,57;68.2,35,,40,3,,56;66.5,34.9,,58,6,,56;31.4,36.3,557.7,40,1,1;33.6,36.5,,40,3,1,55;31.2,35,,40,2,1;42.4,42.8,579,40,2,1;67.3,36,693.6,69,5,1,58;68.2,37.5,,45,5,1,58", spread = true, t = "collect", x = 32.41, y = 37.65, z = 546.6 },
				{ count = 8, f = "e", lvl = 54, map = 1452, npc = 7442, oi = 1, quest = 5082, spotsPacked = "33.3,37,,67,4;34.7,37,578.7,44,1;30.9,35.7,,61,5;39.23,43.13,,23,1;40.8,43.1,,44,4;42.4,42.8,579,44,2;42.2,44.4,,44,2", spread = true, t = "kill", target = "Winterfall Pathfinder", x = 32.36, y = 37.06, z = 556.8 },
				{ count = 8, f = "e", map = 1452, npc = 7440, oi = 2, quest = 5082, spotsPacked = "30.5,36.3,557.5,40,3,,56;32.87,36.99,,48;40,43.23,,51;41.6,42.6,574.6,40,1,,56;66.5,34.9,,58,6,,56;67.6,35.9,693.6,40,3,,56;68.3,34.7,,40,2,,56", spread = true, t = "kill", target = "Winterfall Den Watcher", x = 30.5, y = 36.92, z = 547.7 },
				{ count = 8, f = "e", lvl = 55, map = 1452, npc = 7441, oi = 3, quest = 5082, spotsPacked = "30.1,36.4,551,45,3;32.84,36.99,,42,1;39.9,43,571.4,40,3;39.6,44.3,,40,3;41.4,42.7,573.9,40,1", spread = true, t = "kill", target = "Winterfall Totemic", x = 30.01, y = 36.23, z = 551 },
			},
		},
		{
			title = "{npc:9298}",
			goals = {
				{ map = 1452, npc = 9298, quest = 5082, spotsPacked = "31.1,45.4,,17,2", t = "turnin", x = 31.2, y = 45.13, z = 541.5 },
			},
		},
		{
			note = "Through {area:1769}'s tunnel to its {zone:1452} end.", title = "Into {zone:1452}",
			goals = {
				{ f = "e", map = 1452, t = "goto", text = "Into {zone:1452}", x = 28, y = 34.6 },
			},
		},
		{
			note = "Ride on to {npc:9298}'s camp beside the hot springs.", title = "{npc:9298}",
			goals = {
				{ map = 1452, npc = 9298, quest = 980, spotsPacked = "31.1,45.4,,17,2", t = "turnin", x = 31.2, y = 45.13, z = 541.5 },
				{ t = "note", text = "{quest:980}' follow-up, Strange Sources, is at {area:2256}'s mouth among elite giants and Hederine: skip it." },
			},
		},
		{
			note = "Back north through {area:1769}'s tunnel to {npc:9298}.", title = "{zone:1452}",
			goals = {
				{ f = "e", map = 1452, t = "goto", text = "{npc:9298}", x = 31.3, y = 45.2, z = 541.5 },
			},
		},
		{
			note = "Ride back north-west to {area:2253} on its hill: {npc:11079} and {npc:10301} stand together.", title = "{area:2253}",
			goals = {
				{ crumbs = { 5249, 5250 }, map = 1452, minLevel = 53, npc = 11079, qlvl = 56, quest = 5244, t = "accept", x = 51.95, y = 30.33, z = 744.9 },
				{ map = 1452, npc = 10301, quest = 5244, t = "turnin", x = 52.07, y = 30.37, z = 744.9 },
				{ map = 1452, minLevel = 53, note = "The relics are in the ruins just south of {quest:5250}", npc = 10301, pre = { 5244 }, qlvl = 56, quest = 5245, t = "accept", x = 52.07, y = 30.37, z = 744.9 },
				{ crumbs = { 6604 }, map = 1452, minLevel = 53, npc = 10301, qlvl = 59, quest = 4861, t = "accept", x = 52.07, y = 30.37, z = 744.9 },
			},
		},
		{
			note = "The ruins lie around the frozen lake south of {area:2253}. Pick up the four relic fragments lying in the ruins: {npc:10304} in the {zone:1423} takes them, on the next guide.", title = "{quest:5244}",
			goals = {
				{ carriedTo = "forever/alliance/50-60/04-western-plaguelands", count = 1, f = "e", fromId = 175888, fromKind = "object", item = 12896, map = 1452, oi = 1, quest = 5245, t = "collect", x = 55.04, y = 42.87, z = 659.4 },
				{ carriedTo = "forever/alliance/50-60/04-western-plaguelands", count = 1, f = "e", fromId = 175892, fromKind = "object", item = 12898, map = 1452, oi = 3, quest = 5245, t = "collect", x = 53.19, y = 43.42, z = 659.4 },
				{ carriedTo = "forever/alliance/50-60/04-western-plaguelands", count = 1, f = "e", fromId = 175893, fromKind = "object", item = 12899, map = 1452, oi = 4, quest = 5245, t = "collect", x = 52.38, y = 41.49, z = 659.2 },
				{ carriedTo = "forever/alliance/50-60/04-western-plaguelands", count = 1, f = "e", fromId = 175891, fromKind = "object", item = 12897, map = 1452, oi = 2, quest = 5245, t = "collect", x = 50.88, y = 41.71, z = 659.2 },
			},
		},
		{
			note = "Ride south-east from {area:2255} down the valley to {npc:10301}'s damaged crate in the snow at {area:2245}, with his wrecked wagon just east of it.", title = "{npc:10301}'s camp",
			goals = {
				{ map = 1452, object = 175587, quest = 4861, t = "turnin", x = 58.99, y = 59.74, z = 762.9 },
				{ map = 1452, minLevel = 53, object = 175587, pre = { 4861 }, qlvl = 59, quest = 4863, t = "accept", x = 58.99, y = 59.74, z = 762.9 },
				{ map = 1452, object = 175586, quest = 4863, t = "turnin", x = 61.38, y = 60.71, z = 775.1 },
			},
		},
		{
			skipto = { { to = "s5:chillwind", when = { k = "onquest", neg = true, q = { 978, 3461, 4512, 5216, 5245, 6028, 6030, 96812 } } } }, title = "Fly to {area:1537}",
			goals = {
				{ f = "e", map = 1437, t = "goto", text = "{area:150} flight master", x = 9.5, y = 59.7 },
				{ area = 1537, location = "Ironforge", node = 6, t = "fly" },
			},
		},
		{
			note = "{npc:14724} and {npc:14723} each take sixty Wool, sixty Silk and sixty Mageweave, then sixty {item:14047}: hand in what you carry (or buy at the Auction House), skip the rest.", title = "{zone:1455}", when = { { k = "onquest", q = { 3461 } } },
			goals = {
				{ map = 1455, note = "{npc:8507}, {object:32362}", npc = 8507, quest = 3461, spotsPacked = "31.2,4.6,509,15,4", t = "turnin", x = 31.39, y = 4.82, z = 509 },
			},
		},
		{
			note = "{npc:14724} and {npc:14723} each take sixty Wool, sixty Silk and sixty Mageweave, then sixty {item:14047}: hand in what you carry (or buy at the Auction House), skip the rest.", title = "{zone:1455}", when = { { k = "onquest", q = { 7804 } } },
			goals = {
				{ direct = true, map = 1455, minLevel = 40, npc = 14723, optional = true, qlvl = 60, quest = 7804, spotsPacked = "43.3,32,502.3,15,6", t = "turnin", x = 43.1, y = 32.25, z = 502.3 },
			},
		},
		{
			note = "{npc:14724} and {npc:14723} each take sixty Wool, sixty Silk and sixty Mageweave, then sixty {item:14047}: hand in what you carry (or buy at the Auction House), skip the rest.", title = "{zone:1455}", when = { { k = "onquest", q = { 7809 } } },
			goals = {
				{ direct = true, map = 1455, minLevel = 40, npc = 14724, optional = true, qlvl = 60, quest = 7809, spotsPacked = "73.9,47.9,502,15,4", t = "turnin", x = 73.58, y = 47.88, z = 502 },
			},
		},
		{
			note = "{npc:14724} and {npc:14723} each take sixty Wool, sixty Silk and sixty Mageweave, then sixty {item:14047}: hand in what you carry (or buy at the Auction House), skip the rest.", skipto = { { to = "s5:chillwind", when = { k = "onquest", neg = true, q = { 978, 3461, 4512, 5216, 5245, 6028, 6030, 96812 } } } }, title = "{zone:1455}",
			goals = {
				{ count = 60, f = "e", item = 4338, map = 1455, note = "{item:4338}, from your bags", optional = true, t = "collect", x = 24.2, y = 74.7 },
				{ count = 60, f = "e", item = 4338, map = 1455, note = "{item:4338}, from your bags", optional = true, t = "collect", x = 24.2, y = 74.7 },
				{ candidates = { 115, 116, 117, 118, 119, 120, 121, 122, 123, 124, 125, 126, 127, 128, 129, 130 }, class = true, only = { classes = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK" } }, t = "train", zone = 1455 },
			},
		},
		{
			skipto = { { to = "s5:chillwind", when = { k = "onquest", neg = true, q = { 978, 3461, 4512, 5216, 5245, 6028, 6030, 96812 } } } }, title = "Fly to {area:271}",
			goals = {
				{ f = "e", map = 1455, t = "goto", text = "{zone:1455} flight master", x = 55.9, y = 47.9 },
				{ area = 271, location = "Southshore", node = 14, t = "fly" },
			},
		},
		{
			note = "Ride north from {area:271} into Alterac and west to the walls of {area:279}: {npc:34365} stands outside them.", title = "{npc:34365}", when = { { k = "onquest", q = { 96812 } } },
			goals = {
				{ map = 1416, npc = 34365, quest = 96812, t = "turnin", x = 21.59, y = 73.04, z = 90.3 },
			},
		},
		{
			label = "s5:chillwind", note = "Pureheart, Dumah, Valorfist and MacDonnell stand around the middle of the camp, by the flight master.", title = "{area:3197}",
			goals = {
				{ area = 3197, location = "Chillwind Camp", map = 1422, node = 66, npc = 12596, spotsPacked = "43,85,64.8,15,2", t = "getfp", x = 42.88, y = 84.91, z = 64.8 },
				{ map = 1422, minLevel = 48, note = "{npc:11616}: the termites come later, in the {area:2277}", npc = 11616, qlvl = 55, quest = 5903, t = "accept", x = 43.33, y = 84.77, z = 62.7 },
			},
		},
		{
			note = "Follow the southern road east out of the {zone:1422}.", title = "Into {zone:1423}",
			goals = {
				{ f = "e", map = 1423, t = "goto", text = "Into {zone:1423}", x = 8.8, y = 66.2 },
			},
		},
		{
			note = "The ruins of {area:2262} lie south of the road. {npc:10926}'s ghost plays by the ruined house at the south end.", title = "{npc:10926}",
			goals = {
				{ crumbs = { 5142, 5601 }, map = 1423, minLevel = 50, npc = 10926, qlvl = 55, quest = 5149, t = "accept", x = 31.09, y = 77.99, z = 87 },
			},
		},
		{
			note = "The three pieces of the doll lie in the ruined houses of {area:2262}; picking one up can call out ghosts. Combine them into the doll.", title = "{npc:10926}'s doll",
			goals = {
				{ f = "e", map = 1423, t = "goto", x = 36.4, y = 90.8, z = 87 },
				{ count = 1, fromId = 176116, fromKind = "object", item = 12886, map = 1423, note = "{item:12886}; inside", optional = true, spotsPacked = "32.58,79.56,77.7,0;33.95,77.35,80.5,0;33.96,79.47,,0", t = "collect", x = 33.96, y = 79.47 },
				{ count = 1, fromId = 176142, fromKind = "object", item = 12887, map = 1423, optional = true, spotsPacked = "32.72,79.12,82,0;33.89,79.61,78.2,0;33.95,77.35,,0", t = "collect", x = 33.89, y = 79.61, z = 78.2 },
				{ count = 1, fromId = 176143, fromKind = "object", item = 12888, map = 1423, note = "{item:12888}; inside", optional = true, spotsPacked = "32.62,79.57,,0;33.05,79.65,77.3,0;33.88,77.39,80.5,0;33.89,79.51,,0", t = "collect", x = 33.89, y = 79.51 },
				{ objs = { { count = 1, text = "Pamela's Doll" } }, quest = 5149, t = "complete" },
			},
		},
		{
			title = "{npc:10926}",
			goals = {
				{ map = 1423, npc = 10926, quest = 5149, t = "turnin", x = 31.09, y = 77.99, z = 87 },
			},
		},
		{
			note = "Ride north-west to the Dalson farm. The diary lies in the barn; a wandering skeleton carries the outhouse key, and {npc:10836} waits in the outhouse with the cabinet key. {npc:11152} stands just south-west of the farmhouse, and its Cauldron Lord beside it carries the key.", title = "{area:200}", when = { { k = "onquest", q = { 5060 } } },
			goals = {
				{ direct = true, map = 1422, minLevel = 52, note = "{object:175924}, in the farmhouse; inside", object = 175924, qlvl = 55, quest = 5060, t = "turnin", x = 47.34, y = 49.69, z = 65.8 },
			},
		},
		{
			note = "Ride north-west to the Dalson farm. The diary lies in the barn; a wandering skeleton carries the outhouse key, and {npc:10836} waits in the outhouse with the cabinet key. {npc:11152} stands just south-west of the farmhouse, and its Cauldron Lord beside it carries the key.", title = "{area:200}",
			goals = {
				{ f = "e", fromId = 10836, fromKind = "npc", fromNpcs = { { npc = 10836, npcName = "Farmer Dalson" } }, item = 12739, map = 1422, t = "collect", x = 48.2, y = 49.7 },
			},
		},
		{
			note = "Fly to {zone:1453} for Highlord Bolvar's errand for SI:7 and {npc:10778}'s parcel, then straight back.", title = "Fly to {zone:1453}", when = { { k = "level", n = 56, op = ">=" } },
			goals = {
				{ f = "e", map = 1422, t = "goto", text = "{area:3197} flight master", x = 42.9, y = 85 },
				{ location = "Stormwind", node = 2, t = "fly" },
			},
		},
		{
			note = "{npc:14722} takes sixty Silk, sixty Mageweave and sixty {item:14047}: hand in what you carry (or buy at the Auction House), skip the rest.", title = "{zone:1453}", when = { { k = "onquest", q = { 7794 } } },
			goals = {
				{ direct = true, map = 1453, minLevel = 40, npc = 14722, optional = true, qlvl = 60, quest = 7794, spotsPacked = "53.9,81.4,97.4,15,2", t = "turnin", x = 53.82, y = 81.26, z = 97.4 },
			},
		},
		{
			note = "{npc:14722} takes sixty Silk, sixty Mageweave and sixty {item:14047}: hand in what you carry (or buy at the Auction House), skip the rest.", title = "{zone:1453}", when = { { k = "level", n = 56, op = ">=" } },
			goals = {
				{ t = "note", text = "Emma's charm goes back to {npc:10778} in the {zone:1422}, out of the way now: skip it." },
				{ candidates = { 246, 120, 121, 117, 116, 247, 118, 122, 123, 124, 125, 126, 127, 128, 129, 130 }, class = true, only = { classes = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "MAGE", "WARLOCK", "DRUID" } }, t = "train", zone = 1453 },
				{ count = 60, item = 4338, map = 1453, note = "{item:4338}, from your bags", optional = true, t = "collect", x = 61.2, y = 71.3 },
			},
		},
		{
			title = "Fly to {area:3197}", when = { { k = "level", n = 56, op = ">=" } },
			goals = {
				{ f = "e", map = 1453, t = "goto", text = "{zone:1453} flight master", x = 66.3, y = 62.1 },
				{ area = 3197, location = "Chillwind Camp", node = 66, t = "fly" },
			},
		},
		{
			note = "Ride north up the road to the Northridge lumber mill; {npc:11610} hides at the camp's edge.", title = "{npc:11610}",
			goals = {
				{ map = 1422, minLevel = 50, npc = 11610, qlvl = 56, quest = 6004, t = "accept", x = 51.83, y = 28.1, z = 33.5 },
			},
		},
		{
			note = "The Scarlet Medics, Hunters, Knights and Mages patrol the lumber camp and the road toward {area:190}.", title = "The Scarlet Crusade",
			goals = {
				{ count = 2, f = "e", map = 1422, npc = 1826, oi = 3, quest = 6004, spotsPacked = "49.86,41.47,,33;51.2,40.3,63.9,15,2,1,56;53.1,37.3,,24,3,1,56;57.5,35.9,165.8,15,2,1,56", t = "kill", target = "Scarlet Mage", x = 49.86, y = 41.47 },
				{ count = 2, f = "e", lvl = 53, map = 1422, npc = 1831, oi = 2, quest = 6004, spotsPacked = "51.9,44.3,57.4,40,4;47.3,51.4,60.6,40,1;40.8,52.4,61.3,40,3;38.6,56,60.2,40,1;43.7,67.8,54,40,1,1", spread = true, t = "kill", target = "Scarlet Hunter", x = 51.45, y = 44.14, z = 57.3 },
				{ count = 2, f = "e", lvl = 54, map = 1422, npc = 10605, oi = 1, quest = 6004, spotsPacked = "51.37,43.54,,53,1;47.3,51.3,60.6,128,1;40.1,52.9,,128,4;43.7,67.8,54,128,1,1", spread = true, t = "kill", target = "Scarlet Medic", x = 51.76, y = 44.83, z = 58.6 },
				{ count = 2, f = "e", lvl = 55, map = 1422, npc = 1833, oi = 4, quest = 6004, spotsPacked = "50.4,41.2,59.5,31,6;53.2,36.9,90.7,18,3;49.2,33.8,,27,2;46.4,34.4,,28,2;47.4,31.9,106.9,15,1,1;57.7,36.4,168.9,15,1,1", t = "kill", target = "Scarlet Knight", x = 50.23, y = 42.22, z = 59.6 },
			},
		},
		{
			title = "{npc:11610}",
			goals = {
				{ map = 1422, npc = 11610, quest = 6004, t = "turnin", x = 51.83, y = 28.1, z = 33.5 },
				{ map = 1422, minLevel = 50, npc = 11610, pre = { 6004 }, qlvl = 57, quest = 6023, t = "accept", x = 51.83, y = 28.1, z = 33.5 },
			},
		},
		{
			note = "{npc:11613} (56) walks the Northridge camp east of {npc:11610}; {npc:11611} (57) guards the tower at {area:190}'s southern approach.\nCareful: Guards stand at the tower's base and one more circles it on patrol. Clear them before you engage Durgen so they don't join the fight.", title = "Radley and Durgen",
			goals = {
				{ count = 1, f = "e", map = 1422, npc = 11613, oi = 1, quest = 6023, t = "kill", target = "Huntsman Radley", x = 57.83, y = 36.1, z = 168.5 },
				{ count = 1, f = "e", map = 1422, npc = 11611, oi = 2, quest = 6023, t = "kill", target = "Cavalier Durgen", x = 55.15, y = 23.62, z = 107.2 },
			},
		},
		{
			note = "{npc:11610} hides at the lumber camp's edge.", title = "{npc:11610}",
			goals = {
				{ map = 1422, npc = 11610, quest = 6023, t = "turnin", x = 51.83, y = 28.1, z = 33.5 },
			},
		},
		{
			note = "Ride east to the border river: {npc:1855} lives in a small hut on the bank. His hunts are in the {area:2277} and {area:2627}, at the end of this guide's ride east.", title = "{npc:1855}",
			goals = {
				{ map = 1423, minLevel = 52, npc = 1855, qlvl = 56, quest = 5542, spotsPacked = "5,35.5,72.7,15,2", t = "accept", x = 5.02, y = 35.5, z = 72.7 },
				{ map = 1423, minLevel = 52, npc = 1855, qlvl = 56, quest = 5543, spotsPacked = "5,35.5,72.7,15,2", t = "accept", x = 4.99, y = 35.3, z = 72.7 },
			},
		},
		{
			note = "Ride south from {npc:1855}'s hut to {area:201}. {npc:11078} (58) guards the cauldron.\nCareful: Soulwrath is level 58, a level over you here: clear the ghouls around the cauldron first and pull him alone.", title = "{area:201}",
			goals = {
				{ map = 1422, minLevel = 50, note = "For {npc:11053} at {area:3197}, at the end of this guide", object = 176392, pre = { 5225 }, qlvl = 58, quest = 5226, spotsPacked = "62.6,58.5,58.9,15,2", t = "accept", x = 62.37, y = 58.56, z = 58.9 },
			},
		},
		{
			note = "Ride east along the southern road across the {zone:1423} to {area:2268}: Plaguehound Runts and Plaguebats roam beside it.\nCareful: Gargantuan Plaguebats (60) fly among the smaller bats near the western border: take the Plaguebats of your level.", title = "{zone:1423}: kill these as you meet them",
			goals = {
				{ count = 30, map = 1423, npc = 8600, oi = 1, quest = 5543, spotsPacked = "24.23,59.35,,48,4,,55;28.4,58.4,110.6,50,1,,55;30.7,59.3,121.1,50,3,,55;29.86,62.57,,56,3,,55;35.6,57.9,,68,4,,55;40.58,59.48,,36,1,,55;38.26,66.03,134.5,26,1,,55;35.77,70.82,,60,3,,55;32.1,72.1,108.9,50,1,,55;38.5,76.3,156.5,50,1,,55;46.72,65.8,,70,4,,55;53.5,74.2,,50,3,,55;57.3,65.5,86.8,50,1,,55;64,71.7,,50,2,,55;21.1,80.1,,50,2,,55;15.8,68.3,,50,3,,55;14.7,63.8,,50,3,,55;12.6,66.8,,74,6,,55;15,58.8,,50,3,,55;13.5,55.1,,52,3,,55;18,52.1,103.6,50,1,,55;18.4,56.2,,67,3,,55;18.6,63.24,,15;7.98,49.18,,35;4.92,41.83,,44;4.8,37.65,,23;23,55.4,,50,2,1,55;26.4,54.1,134,50,1,1,55;28.2,71.7,,75,6,1,55;21.3,75.2,,64,3,1,55;40.8,73.3,150,50,1,1,55;56.4,72.7,84.2,50,1,1,55;60.3,68.2,93.6,50,1,1,55", spread = true, t = "kill", target = "Plaguebat", x = 23.85, y = 60.49, z = 104.2 },
				{ count = 20, map = 1423, npc = 8596, oi = 1, quest = 5542, spotsPacked = "20.9,60.08,88,27,1,,54;18.81,63.08,,32;16.6,59.5,,59,2,,54;18.24,55.53,,61,3,,54;13.1,54,,59,4,,54;8.21,49.14,73.7,40,1,,54;5.79,45.79,73.6,17,1,,54;3.9,35.2,62.9,59,1,,54;11.9,67,,84,5,,54;15.81,66.93,,54,4,,54;19.89,68.25,,34,1,,54;20.7,75.4,104.6,59,1,,54;26.51,70.6,,19,1,,54;26.8,71.2,,59,2,,54;30.8,70.5,120.8,59,1,,54;28.58,63.65,,103;28.27,58.98,,50;23.92,58.67,,60;26.7,51.5,171.1,59,1,,54;36.7,55.2,139.6,59,1,,54;38.9,74.2,175,59,1,,54;50.4,70.5,,59,3,,54;55.2,62.8,86.3,59,1,,54;61.4,69.4,,59,3,,54;37.9,61.8,,77,4,1,54;38.2,68.5,126.8,59,1,1,54;45.2,65.5,,73,3,1,54", spread = true, t = "kill", target = "Plaguehound Runt", x = 20.8, y = 60.51, z = 88 },
			},
		},
		{
			note = "West into the middle of the zone: Marduk's sword lies in the {area:2623} and Horgus' skull at {area:2624}, north of it, each where ghosts fight; grown Plaguehounds hunt the plains between.", title = "{quest:5181}",
			goals = {
				{ count = 5, lvl = 56, map = 1423, npc = 8597, oi = 2, quest = 5542, spotsPacked = "46.2,51.8,75.4,51,3;46.19,48.18,101,40,1;48.86,48.94,,31,1;42.7,46.7,77,51,1;40.9,52.7,,51,2;56.3,51,73.9,51,1;59.7,49.1,119.3,51,1;64.3,45,76.4,51,1;67.3,54.2,,64,3;66.3,59.5,,61,4;70.3,60.4,,51,2;61.8,61.6,86.5,51,1;58.23,57.66,81.5,39,2;56.8,48,,51,2,1;60.4,55.2,,51,2,1;62.3,51.3,77.5,51,1,1", spread = true, t = "kill", target = "Plaguehound", x = 45.43, y = 52.19, z = 76.8 },
			},
		},
		{
			note = "Ride north-west to {area:2276}, at the edge of the {area:2277}.", title = "{npc:10304}", when = { { k = "complete", q = 5245 } },
			goals = {
				{ map = 1423, npc = 10304, quest = 5245, t = "turnin", x = 46.48, y = 16.15, z = 98.2 },
			},
		},
		{
			note = "West through the {area:2277} to {area:2627}: fill the {item:15042} at the big termite mounds, and kill the Frenzied Plaguehounds and the Carrion Devourers on the way.\nCareful: the Frenzied Plaguehounds are 57-58: pull them one at a time.", title = "{area:2277}: kill these as you meet them",
			goals = {
				{ count = 100, fromId = 177464, fromKind = "object", item = 15043, map = 1423, oi = 1, quest = 5903, spotsPacked = "42.2,24,99.1,46,1;37.7,26.7,,53,5;38.5,19.2,,46,3;34.6,18.1,,46,3;28,19.1,,46,2;22.2,17.6,161,46,1;20.9,23.1,,46,3;16.01,26.82,103.6,15,1;17.8,16.1,,56,3;24.1,30.7,99.5,46,2;27.8,29.1,,46,2;32.7,29.8,,97,6;40.4,21.5,106.3,46,1,1;40,27.4,,46,2,1;37.6,22.4,,46,2,1;34.9,23,,46,2,1;36.9,31.9,,58,4,1;31.5,25.2,,46,2,1;30.7,18.1,,46,2,1;28.4,22.4,,73,3,1;25.5,16.3,,46,2,1;23.6,24.3,,46,3,1;22,28.4,,64,6,1;19.8,18,,56,4,1;18.4,26.4,,46,2,1;17.8,21.7,,61,5,1", spread = true, t = "collect", x = 42.18, y = 23.95, z = 99.1 },
				{ count = 5, lvl = 58, map = 1423, npc = 8598, oi = 3, quest = 5542, spotsPacked = "42.3,23.5,,42,2;43.6,32.3,95.8,47,4;49.1,37.7,79.3,42,1;54.8,39.3,81,42,2;61.1,39.2,,43,2;61.49,35.36,,39,3;63.6,32.2,,47,3;55.1,29.3,,45,3;54.6,18.2,105.3,42,1;48.7,23,,45,4;26.9,33.4,,42,2;19.5,28.2,,42,3;16.5,18.9,126.1,58,5;45.5,24.5,,48,3,1;44.5,28.3,96,42,1,1;40,30.5,102.9,81,6,1;45.8,31.5,90.2,42,4,1;45.4,35,89.4,42,1,1;50.7,27.5,92.4,42,1,1;50.5,14.9,114.3,42,2,1;52.2,22.3,,42,2,1;54.1,25,,44,3,1;55.3,21.4,119.8,42,1,1;29.8,33.5,,42,3,1;26.3,29.4,96.3,42,1,1;57.9,25.9,,57,4,1;56.1,35.3,,68,3,1;59.3,19.9,100.4,42,1,1;60.4,29.8,,42,2,1", spread = true, t = "kill", target = "Frenzied Plaguehound", x = 41.64, y = 23.08, z = 101.6 },
			},
		},
		{
			note = "Cross the river west to {npc:1855}'s hut.\nCareful: the short way from {area:2627} to {npc:1855} is the {area:2626}, whose south mouth opens by his hut: Crypt Fiends, Walkers, Horrors and Slayers (53-58) stand close together inside. Pull them one at a time, or ride round by the road outside it.", title = "{npc:1855}",
			goals = {
				{ map = 1423, npc = 1855, quest = 5543, spotsPacked = "5,35.5,72.7,15,2", t = "turnin", x = 4.99, y = 35.3, z = 72.7 },
				{ map = 1423, npc = 1855, quest = 5542, spotsPacked = "5,35.5,72.7,15,2", t = "turnin", x = 4.99, y = 35.3, z = 72.7 },
			},
		},
		{
			note = "Ride south-west through the {zone:1422} to {area:3197}.", title = "{zone:1422}",
			goals = {
				{ area = 3197, f = "e", map = 1422, t = "goto", text = "{area:3197}", x = 43.4, y = 84.8, z = 62.7 },
			},
		},
		{
			title = "{area:3197}", when = { { k = "onquest", q = { 5237 } } },
			goals = {
				{ direct = true, map = 1422, minLevel = 50, npc = 10838, pre = { 5226 }, qlvl = 58, quest = 5237, t = "turnin", x = 42.71, y = 83.93, z = 66.3 },
			},
		},
		{
			title = "{area:3197}",
			goals = {
				{ map = 1422, npc = 11616, quest = 5903, t = "turnin", x = 43.33, y = 84.77, z = 62.7 },
				{ t = "note", text = "Dumah's next task sets a barrel down at Northridge, behind you now: skip it." },
				{ map = 1422, npc = 11053, quest = 5226, t = "turnin", x = 42.88, y = 84.39, z = 64 },
			},
		},
		{
			title = "Fly to {zone:1453}",
			goals = {
				{ f = "e", map = 1422, t = "goto", text = "{area:3197} flight master", x = 42.9, y = 85 },
				{ location = "Stormwind", node = 2, t = "fly" },
			},
		},
		{
			note = "Without the flight to {zone:1453} at 56 earlier in this guide: {npc:10778}'s parcel goes to {npc:10782} in the {object:2096}, then {npc:3520} takes her own errand on the canals. {npc:14722} takes sixty Silk, sixty Mageweave and sixty {item:14047}: hand in what you carry (or buy at the Auction House), skip the rest.", title = "{zone:1453}", when = { { k = "onquest", q = { 7794 } } },
			goals = {
				{ direct = true, map = 1453, minLevel = 40, npc = 14722, optional = true, qlvl = 60, quest = 7794, spotsPacked = "53.9,81.4,97.4,15,2", t = "turnin", x = 53.82, y = 81.26, z = 97.4 },
			},
		},
		{
			note = "Without the flight to {zone:1453} at 56 earlier in this guide: {npc:10778}'s parcel goes to {npc:10782} in the {object:2096}, then {npc:3520} takes her own errand on the canals. {npc:14722} takes sixty Silk, sixty Mageweave and sixty {item:14047}: hand in what you carry (or buy at the Auction House), skip the rest.", title = "{zone:1453}", when = { { k = "onquest", q = { 5022 } } },
			goals = {
				{ t = "note", text = "Emma's charm goes back to {npc:10778} in the {zone:1422}, behind you now: skip it." },
				{ candidates = { 246, 120, 121, 117, 116, 247, 118, 122, 123, 124, 125, 126, 127, 128, 129, 130 }, class = true, only = { classes = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "MAGE", "WARLOCK", "DRUID" } }, t = "train", zone = 1453 },
				{ count = 60, item = 4338, map = 1453, note = "{item:4338}, from your bags", optional = true, t = "collect", x = 61.2, y = 71.3 },
			},
		},
		{
			note = "Take the boat to Theramore: {zone:2482}, the next guide, starts with the flight to {area:2255}.", title = "{object:176369}", when = { { area = 15, k = "zone", name = "Dustwallow Marsh", neg = true } },
			goals = {
				{ f = "e", map = 1437, t = "goto", text = "{object:176369}", x = 5.13, y = 63.61 },
			},
		},
	},
} end)

DB:AddTexts("frFR", "custom/alliance/ilhron-60-or", function() return { ["At level 60 quest experience is paid in gold: easy solo quests, none waiting on a drop below 100 %."] = "Au niveau 60, l'expérience des quêtes est payée en or : des quêtes faciles, en solo, dont aucune ne dépend d'un butin à moins de 100 %.", ["Ilhron: gold at 60, solo"] = "Ilhron : de l'or au niveau 60, en solo", ["Quests left in {zone:1451}, {zone:1449} and {zone:1452}, then {zone:1422} and {zone:1423}."] = "Les quêtes restantes en {zone:1451}, à {zone:1449} et au {zone:1452}, puis dans les {zone:1422} et les {zone:1423}." } end)
