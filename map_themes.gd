class_name MapThemes
extends RefCounted

# Every map except the city is described here. To change a map, edit its entry.
#
# moods:   [title, sky top, sky middle, horizon, hills, sunlight, ambient, sun power, ambient power, headlights, stars]
# left:    [slope width, height at the end of the slope, extra height far away]
# trees:   [kind, number on the left, number on the right, shortest, tallest, colours]
# rail:    [colour, stripe colour, stripe glows]
# water:   [height, colour, crest colour, glow]; empty for none
# feature: one landmark per loop of the road
const THEMES := {
	"hills": {
		"moods": [
			["MORNING PASS", "3f86c9", "8fc3e8", "cfe4e8", "4f7f86", "fff3dc", "b9cfd6", 1.25, 0.8, 0.0, 0.0],
			["HIGH MEADOWS", "2f74c0", "79b6e6", "c0dbe2", "3f7a72", "fffaf0", "b6ced2", 1.3, 0.8, 0.0, 0.0],
			["GOLDEN VALLEY", "4a79b5", "c9b391", "e6c897", "74765a", "ffe2b8", "c9bfae", 1.2, 0.85, 0.1, 0.0],
			["MISTY DUSK", "3a4a78", "8a86ad", "b3a5b6", "4a5470", "e9e0ff", "a9b0d0", 1.05, 0.95, 0.4, 0.2],
		],
		"left": [45.0, 26.0, 0.0], "right": [28.0, -11.0, 30.0], "rough": 1.0,
		"ground": ["5aa84a", "6cb955", "4c9843", "7cc25c"], "rock": ["8f897b", "7f7a6e"], "steep": 0.72, "bands": false,
		"trees": [["pine", 6, 4, 4.5, 8.5, ["2f7a45", "27693d", "3b8a4e"]]],
		"boulders": [3, "948e80"], "leaf": "2a7a63",
		"tar": Vector3(0.125, 0.125, 0.128), "edge_light": Vector3.ZERO, "rail": ["c9ced6", "e53b34", false],
		"fog": 0.0065, "bend": Vector2(0.0008, 0.0002),
		"snow": 0.7, "clouds": 0.5, "peaks": 1.0, "planet": 0.0,
		"water": [], "feature": ["cabin", "9a6238", "b8452f"],
	},
	"canyon": {
		"moods": [
			["RED MORNING", "3f7fc0", "a9c3d6", "e8c9a4", "a8674a", "fff0d6", "d6c0ae", 1.25, 0.8, 0.0, 0.0],
			["HIGH SUN", "2f78c4", "8dbbe0", "e6d0b0", "b0704e", "fff8ea", "d2c4b4", 1.3, 0.8, 0.0, 0.0],
			["CANYON FIRE", "4a3f7a", "c2705a", "e8a06a", "8a4636", "ffd9b0", "d0aea0", 1.2, 0.9, 0.2, 0.1],
			["DESERT NIGHT", "101a40", "2c3a70", "6a6a96", "4a3a58", "d8dcff", "a4a8d6", 1.05, 0.95, 0.5, 1.0],
		],
		"left": [16.0, 19.0, 5.0], "right": [22.0, 8.0, 16.0], "rough": 1.1,
		"ground": ["d9a066", "cf9259", "e0ac74", "c98a50"], "rock": ["b5583a", "c96f48", "9c4630", "d98a5c"], "steep": 0.86, "bands": true,
		"trees": [["cactus", 2, 4, 2.2, 4.2, ["4f8a4a", "5c9a52"]]],
		"boulders": [5, "a85a3c"], "leaf": "5c9a52",
		"tar": Vector3(0.135, 0.124, 0.118), "edge_light": Vector3.ZERO, "rail": ["8a5a3a", "f0d0a0", false],
		"fog": 0.005, "bend": Vector2(0.0007, 0.00015),
		"snow": 0.0, "clouds": 0.15, "peaks": 0.7, "planet": 0.0,
		"water": [], "feature": ["arch", "b5583a"],
	},
	"snow": {
		"moods": [
			["FIRST LIGHT", "4a7fc0", "a4c4e2", "d6dfe8", "7d97b4", "fff0e0", "b4c6da", 1.0, 0.75, 0.0, 0.0],
			["CLEAR SUMMIT", "2d6cb8", "86b4de", "c8dcea", "6f90b2", "ffffff", "b0c6dc", 1.05, 0.75, 0.0, 0.0],
			["ROSE GLACIER", "4a5a9c", "b494b8", "dcb8bc", "7a7ca4", "ffe0d4", "bcb4d0", 1.0, 0.8, 0.1, 0.1],
			["POLAR NIGHT", "0c1838", "24427a", "5a7aa4", "3a5078", "cfe0ff", "8ea6d0", 0.85, 0.85, 0.5, 1.0],
		],
		"left": [42.0, 28.0, 0.0], "right": [28.0, -9.0, 34.0], "rough": 1.0,
		"ground": ["d5e1ec", "e2ebf3", "c8d8e6", "ecf2f7"], "rock": ["8792a2", "76818f"], "steep": 0.74, "bands": false,
		"trees": [["snow_pine", 6, 5, 4.0, 8.0, ["2f6258", "3a7064"]]],
		"boulders": [2, "9aa6b4"], "leaf": "3a7064",
		"tar": Vector3(0.115, 0.122, 0.14), "edge_light": Vector3.ZERO, "rail": ["4f6f8c", "ff8a1f", false],
		"fog": 0.007, "bend": Vector2(0.0008, 0.00022),
		"snow": 1.0, "clouds": 0.4, "peaks": 1.15, "planet": 0.0,
		"water": [], "feature": ["cabin", "7a4a30", "eef4f9"],
	},
	"coast": {
		"moods": [
			["SEA BREEZE", "2f8ad0", "8ccbea", "cfe8ec", "3f8fb0", "fff8ea", "bcd4dc", 1.25, 0.8, 0.0, 0.0],
			["BLUE NOON", "2478c8", "6fb8e6", "bfe0ec", "2f84ac", "ffffff", "b8d2de", 1.3, 0.8, 0.0, 0.0],
			["AMBER SHORE", "4a6aae", "d6a08c", "eebc90", "6a7a98", "ffe0b8", "d0bcb4", 1.2, 0.85, 0.1, 0.0],
			["MOONLIT BAY", "0e1c48", "2a4a86", "5f82a8", "2c4a74", "d4e2ff", "9cb0da", 1.05, 0.95, 0.5, 0.9],
		],
		"left": [26.0, 17.0, 6.0], "right": [14.0, -9.0, 0.0], "rough": 0.9,
		"ground": ["8fb25c", "9dbe68", "82a552", "b4bc74"], "rock": ["cdb88e", "bda67c"], "steep": 0.78, "bands": false,
		"trees": [["palm", 4, 2, 5.0, 7.5, []]],
		"boulders": [4, "c0ac86"], "leaf": "3f9a58",
		"tar": Vector3(0.128, 0.126, 0.126), "edge_light": Vector3.ZERO, "rail": ["eef0f2", "2f84ac", false],
		"fog": 0.0045, "bend": Vector2(0.0009, 0.0001),
		"snow": 0.0, "clouds": 0.45, "peaks": 0.0, "planet": 0.0,
		"water": [-5.2, "1c7fa6", "9adbe8", 0.0], "feature": ["lighthouse"],
	},
	"cherry": {
		"moods": [
			["BLOSSOM DAY", "6aa4dc", "b0d0ec", "ecd8e2", "8a94b0", "fff6f0", "d0c8d8", 1.2, 0.8, 0.0, 0.0],
			["PETAL WIND", "5a98d8", "a4ccee", "e4dce6", "7f9ab0", "ffffff", "cccad8", 1.25, 0.8, 0.0, 0.0],
			["PINK EVENING", "5a5aa4", "c890b4", "eeb4b4", "7a6a94", "ffe0d8", "d0b4c8", 1.15, 0.9, 0.1, 0.1],
			["LANTERN NIGHT", "1a1a4a", "443e7c", "8a709c", "4a4470", "e4dcff", "b0a6d6", 1.05, 0.95, 0.5, 0.8],
		],
		"left": [50.0, 15.0, 6.0], "right": [40.0, 4.0, 18.0], "rough": 0.8,
		"ground": ["86b865", "94c472", "7aac5c", "a4cc80"], "rock": ["9a948c", "8a857e"], "steep": 0.7, "bands": false,
		"trees": [["round", 6, 5, 3.6, 6.0, ["ffb7d0", "ff9cc0", "ffd0e0"]]],
		"boulders": [2, "a09a92"], "leaf": "7aac5c",
		"tar": Vector3(0.122, 0.12, 0.13), "edge_light": Vector3.ZERO, "rail": ["b8452f", "fff3e8", false],
		"fog": 0.006, "bend": Vector2(0.0007, 0.00015),
		"snow": 0.9, "clouds": 0.45, "peaks": 0.9, "planet": 0.0,
		"water": [], "feature": ["cabin", "e8dcc8", "4a5470"],
	},
	"jungle": {
		"moods": [
			["GREEN MIST", "5f9a9c", "a0c4b8", "c4d8c8", "4a7a68", "fff8e0", "b4ccbc", 1.2, 0.85, 0.0, 0.0],
			["CANOPY LIGHT", "4f94a8", "94c4bc", "bcd6c4", "3f7460", "fffbe8", "b0ccbc", 1.25, 0.85, 0.0, 0.0],
			["AFTER RAIN", "56748c", "98a8a4", "b8c0b0", "4c6a60", "f4f0e0", "b0bcb8", 1.15, 0.9, 0.2, 0.0],
			["FIREFLY NIGHT", "0e2430", "2a5450", "5a8474", "28483e", "d8ffec", "98c0b0", 1.0, 0.95, 0.5, 0.6],
		],
		"left": [30.0, 21.0, 6.0], "right": [25.0, -7.0, 24.0], "rough": 1.2,
		"ground": ["3f8a4a", "4c9a54", "367c42", "5aa65c"], "rock": ["6f7d68", "5f6d5a"], "steep": 0.7, "bands": false,
		"trees": [["round", 6, 5, 6.5, 11.0, ["2f7a45", "3f9150", "27693d", "57a052"]], ["palm", 2, 2, 5.0, 8.0, []]],
		"boulders": [3, "7a8872"], "leaf": "4aa052",
		"tar": Vector3(0.118, 0.124, 0.12), "edge_light": Vector3.ZERO, "rail": ["6b4a34", "e0cc92", false],
		"fog": 0.0095, "bend": Vector2(0.0009, 0.0002),
		"snow": 0.0, "clouds": 0.6, "peaks": 0.7, "planet": 0.0,
		"water": [], "feature": ["arch", "7a8872"],
	},
	"volcano": {
		"moods": [
			["ASH MORNING", "4a4458", "8a7478", "b89484", "5c4a50", "ffe8d8", "bcaab0", 1.15, 0.95, 0.2, 0.0],
			["EMBER SKY", "3a2a40", "8a4a48", "c47a5c", "4c343c", "ffdcc0", "c0a0a0", 1.15, 0.95, 0.25, 0.1],
			["LAVA GLOW", "281a30", "6e3038", "b05a3c", "3c262e", "ffd0b0", "c09a98", 1.1, 1.0, 0.35, 0.3],
			["BLACK SUMMIT", "14122a", "3a2840", "74484c", "2c2230", "e8d8ff", "b0a0bc", 1.05, 1.0, 0.5, 0.8],
		],
		"left": [34.0, 25.0, 8.0], "right": [15.0, -9.0, 30.0], "rough": 1.4,
		"ground": ["5a4e56", "665860", "50464e", "70626a"], "rock": ["7a6864", "483c42"], "steep": 0.76, "bands": false,
		"trees": [["spire", 3, 2, 1.8, 4.5, ["6a5a5c", "584a4e"]], ["ember", 3, 1, 0.8, 1.8, ["ff7a1f", "ffb03d"]]],
		"boulders": [4, "4a3e44"], "leaf": "5a4e56",
		"tar": Vector3(0.125, 0.12, 0.128), "edge_light": Vector3(1.0, 0.38, 0.08), "rail": ["8a8088", "ff7a1f", true],
		"fog": 0.006, "bend": Vector2(0.0008, 0.0002),
		"snow": 0.0, "clouds": 0.55, "peaks": 1.2, "planet": 0.0,
		"water": [-5.2, "a82a0c", "ffb03d", 1.0], "feature": ["arch", "483c42"],
	},
	"autumn": {
		"moods": [
			["CRISP MORNING", "4a8ac8", "a4c8e0", "e4d8c0", "8a7a68", "fff0d4", "cfc4b6", 1.25, 0.8, 0.0, 0.0],
			["GOLDEN WOODS", "3f7cc0", "90bcdc", "e0d2b4", "94785a", "fff6e4", "ccc2b4", 1.3, 0.8, 0.0, 0.0],
			["HARVEST SUN", "4c5c98", "d09a7c", "ecb478", "805e50", "ffdcae", "d0b8a8", 1.2, 0.85, 0.1, 0.0],
			["OCTOBER DUSK", "26284e", "6a5078", "a87c84", "54465c", "ece0ff", "b8a8c8", 1.05, 0.95, 0.45, 0.5],
		],
		"left": [45.0, 20.0, 6.0], "right": [28.0, -8.0, 26.0], "rough": 1.0,
		"ground": ["a8a24a", "b89a45", "94984a", "c9a850"], "rock": ["8c8274", "7c7266"], "steep": 0.72, "bands": false,
		"trees": [["round", 6, 5, 4.0, 7.0, ["e8a23c", "d9642c", "c23f2a", "f0c04a"]], ["pine", 2, 1, 5.0, 8.0, ["3f6a45", "355c3c"]]],
		"boulders": [3, "8c8274"], "leaf": "b89a45",
		"tar": Vector3(0.125, 0.12, 0.118), "edge_light": Vector3.ZERO, "rail": ["7a5238", "f4e0b8", false],
		"fog": 0.006, "bend": Vector2(0.0008, 0.0002),
		"snow": 0.3, "clouds": 0.4, "peaks": 0.9, "planet": 0.0,
		"water": [], "feature": ["cabin", "7a4a30", "5a6a4a"],
	},
	"moon": {
		"moods": [
			["LANDING ZONE", "05060f", "0c1022", "1e2438", "5a6072", "ffffff", "9aa2b8", 1.25, 0.75, 0.3, 1.0],
			["GREY SEA", "04060e", "0a1226", "1a2844", "525c74", "f0f6ff", "94a2c0", 1.25, 0.75, 0.3, 1.0],
			["EARTHLIGHT", "050a1a", "0e1c3c", "223a60", "4c6080", "dcebff", "92aad0", 1.2, 0.8, 0.4, 1.0],
			["FAR SIDE", "060410", "140e28", "2c2244", "544a6c", "ece4ff", "a094c4", 1.15, 0.85, 0.5, 1.0],
		],
		"left": [40.0, 10.0, 10.0], "right": [40.0, -4.0, 14.0], "rough": 1.3,
		"ground": ["9aa0ac", "8c929e", "a8aeb9", "7f8591"], "rock": ["6c717b", "60656f"], "steep": 0.8, "bands": false,
		"trees": [["spire", 2, 2, 1.0, 3.0, ["878d98", "747a85"]]],
		"boulders": [6, "7c828d"], "leaf": "9aa0ac",
		"tar": Vector3(0.10, 0.105, 0.125), "edge_light": Vector3(0.15, 0.8, 1.0), "rail": ["d8dde6", "4be3ff", true],
		"fog": 0.0025, "bend": Vector2(0.0005, 0.0002),
		"snow": 0.0, "clouds": 0.0, "peaks": 0.6, "planet": 1.0,
		"water": [], "feature": ["dome"],
	},
}
