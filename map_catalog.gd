class_name MapCatalog
extends RefCounted

# Keep this order: saves store the row number.
# The first two maps are owned from the start (see STARTER in save_store.gd).
const MAPS := [
	{"name": "Neon City", "theme": "city", "price": 0, "note": "Palms, towers and neon", "tones": ["2b4a9c", "b8789c", "ff3d81"]},
	{"name": "Green Pass", "theme": "hills", "price": 0, "note": "Winding mountain road", "tones": ["3f86c9", "a9d4e8", "4f9a45"]},
	{"name": "Desert Canyon", "theme": "canyon", "price": 8000, "note": "Red rock and cactus", "tones": ["3f7fc0", "e8c9a4", "b5583a"]},
	{"name": "Snow Summit", "theme": "snow", "price": 20000, "note": "Ice, pines and peaks", "tones": ["4a7fc0", "a4c4e2", "f5f9fc"]},
	{"name": "Coastal Highway", "theme": "coast", "price": 35000, "note": "Palms above the sea", "tones": ["2f8ad0", "8ccbea", "1c7fa6"]},
	{"name": "Cherry Valley", "theme": "cherry", "price": 50000, "note": "Blossom season", "tones": ["6aa4dc", "ffb7d0", "86b865"]},
	{"name": "Rainforest", "theme": "jungle", "price": 65000, "note": "Mist and giant trees", "tones": ["a0c4b8", "3f8a4a", "1f5a34"]},
	{"name": "Volcano Ridge", "theme": "volcano", "price": 80000, "note": "Lava beside the road", "tones": ["3a2a40", "8a4a48", "ff7a1f"]},
	{"name": "Autumn Trail", "theme": "autumn", "price": 100000, "note": "Gold and red leaves", "tones": ["4a8ac8", "e8a23c", "c23f2a"]},
	{"name": "Moon Base", "theme": "moon", "price": 120000, "note": "Grey plains under Earth", "tones": ["05060f", "3a4058", "c9ced8"]},
]
