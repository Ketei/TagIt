class_name WizardBodyData
extends RefCounted


const EXPORT_PATH: String = "user://wizard_entries.json"
const CLOTH_EXPORT_PATH: String = "user://clothing_entries.json"

enum PropertyMode {
	DROPDOWN = 0,
	CHECK = 1,
	RANGE = 2,
	COLORS = 3,
	MULTI_SELECT = 4,
}

enum StandaloneMode {
	NEVER = 0, # Never include standalone tag. Default
	ONLY_UNIQUE = 1, # Only include standalone if no property tag is added.
	ALWAYS = 2, # Always include standalone tag
}


const BODY_ENTRIES: Dictionary[String, Dictionary] = {
	"height": {
		"menu": "Scale",
		"display": "Height",
		"tooltip": "How tall a character is or looks.",
		"properties": {
			"height": {
				"display": "Height",
				"mode": PropertyMode.DROPDOWN,
				"options": [
					{"display": "Micro", "tag": "micro"},
					{"display": "Short", "tag": "short"},
					{"display": "Average"},
					{"display": "Tall", "tag": "tall"},
					{"display": "Macro", "tag": "macro", "tooltip": "Characters who are giant compared to the world around them"}],
				"default": 2},
			"dwarf": {
				"display": "Dwarfism",
				"mode": PropertyMode.CHECK,
				"check_display": "Has Dwarfism",
				"tags": {true: "dwarfism"},
				"tooltip": "Very short, but visibly adult characters."}}},
	"weight": {
		"menu": "Scale",
		"display": "Weight",
		"properties": {
			"fat_amount": {
				"display": "Fat Amount",
				"mode": PropertyMode.DROPDOWN,
				"default": 1,
				"options": [
					{"display": "Skinny", "tag": "skinny"},
					{"display": "Average"},
					{"display": "Chubby", "tag": "slightly chubby"},
					{"display": "Overweight", "tag": "overweight"},
					{"display": "Obese", "tag": "morbidly obese"},
					{"display": "Blob", "tag": "blobby", "tooltip": "Morbidly obese to an absurd degree"}
				]}}},
	"fur": {
		"menu": "Body",
		"display": "Fur",
		"tag": "fur",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"property_order": ["color", "length", "markings"],
		"properties": {
			"color": {
				"display": "Fur Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} fur"},
			"length": {
				"display": "Length",
				"mode": PropertyMode.DROPDOWN,
				"default": 1,
				"options": [
					{"display": "Short", "tag": "short fur"},
					{"display": "Average"},
					{"display": "Long", "tag": "long fur"}]},
			"markings": {
				"display": "Markings",
				"mode": PropertyMode.CHECK,
				"check_display": "Has Markings",
				"tags": {true: "fur markings"}}}},
	"scales": {
		"menu": "Body",
		"display": "Scales",
		"tag": "scales",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"properties": {
			"color": {
				"display": "Scale Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} scales"},
			"markings": {
				"display": "Markings",
				"mode": PropertyMode.CHECK,
				"check_display": "Has Markings",
				"tags": {true: "scale markings"},
				"tooltip": "Scale Markings"}}
		},
	"feathers": {
		"menu": "Body",
		"display": "Feathers",
		"tag": "feathers",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"properties": {
			"color": {
				"display": "Feather Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} feathers"},
			"markings": {
				"display": "Markings",
				"mode": PropertyMode.CHECK,
				"check_display": "Has Markings",
				"tags": {true: "feather markings"},
				"tooltip": "Feather Markings"}}
		},
	"wool": {
		"menu": "Body",
		"display": "Wool",
		"tag": "wool",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"properties": {
			"color": {
				"display": "Wool Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} wool"}}
		},
	"skin": {
		"menu": "Body",
		"display": "Skin",
		"properties": {
			"color": {
				"display": "Skin Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} skin"}}
		},
	"exoskeleton": {
		"menu": "Body",
		"display": "Exoskeleton",
		"tag": "exoskeleton",
		"include_standalone": StandaloneMode.ALWAYS,
		"properties": {
			"color": {
				"display": "Exoskeleton Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} exoskeleton"},
			"markings": {
				"display": "Markings",
				"mode": PropertyMode.CHECK,
				"tags": {true: "exoskeleton markings"}}}
		},
	"anus": {
		"menu": "Genitals",
		"display": "Anus",
		"tag": "anus",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"properties": {
			"size": {
				"display": "Size",
				"mode": PropertyMode.DROPDOWN,
				"default": 1,
				"options": [
					{"display": "Small", "tag": "small anus", "tooltip": "A noticeably small anus"},
					{"display": "Average", "tooltip": "An average-sized anus"},
					{"display": "Big", "tag": "big anus", "tooltip": "A larger than average (but not unreallistically large) anus"},
					{"display": "Huge", "tag": "huge anus", "tooltip": "An unrealistically large, but still 'believable' anus"},
					{"display": "Hyper", "tag": "hyper anus", "tooltip": "An unrealistic and extremely large anus far beyond realism"}]},
			"color": {
				"display": "Color",
				"mode": PropertyMode.COLORS,
				"tag": "{c} anus"},
			"tail_anus": {
				"display": "Tail Anus",
				"mode": PropertyMode.CHECK,
				"check_display": "At tail base",
				"tags": {true: "tail anus"}},
			"attributes": {
				"display": "Attributes",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Anatomically Correct", "tag": "anatomically correct anus", "tooltip": "An anus that matches the character's species."},
					{"display": "Detailed", "tag": "detailed anus"},
					{"display": "Glowing", "tag": "glowing anus"},
					{"display": "Mottled", "tag": "mottled anus"},
					{"display": "Puffy", "tag": "puffy anus", "tooltip": "A plump, usually protruding outwards, anus"}]}}
		},
	"balls": {
		"menu": "Genitals",
		"display": "Balls",
		"tag": "balls",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"exclude_standalone_when": [
			"size", "color", "height"],
		"properties": {
			"size": {
				"display": "Ball Size",
				"mode": PropertyMode.DROPDOWN,
				"default": 2,
				"options": [
					{"display": "Micro", "tag": "micro balls", "tooltip": "Disproportionately small balls"},
					{"display": "Small", "tag": "small balls", "tooltip": "Below average ball size"},
					{"display": "Average"},
					{"display": "Big", "tag": "big balls", "tooltip": "Larger than average, but still realistic, balls"},
					{"display": "Huge", "tag": "huge balls", "tooltip": "Unrealistically large but still 'believable' balls"},
					{"display": "Hyper", "tag": "hyper balls", "tooltip": "Extraordinarily large balls,\nfar beyond the realm of reality"}]},
			"color": {
				"display": "Ball Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} balls"},
			"height": {
				"display": "Hang",
				"mode": PropertyMode.DROPDOWN,
				"tooltip": "How low do the balls hang",
				"default": 1,
				"options": [
					{"display": "Tight", "tag": "tight balls"},
					{"display": "Normal"},
					{"display": "Saggy", "tag": "saggy balls"}]}},
			"attributes": {
				"display": "Attributes",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Scrotal Raphe", "tag": "scrotal raphe", "tooltip": "A seam or ridge of tissue\nrunning through the middle of the scrotum"},
					{"display": "Flap", "tag": "scrotum flap", "tooltip": "When the scrotum is depicted with loose extra skin,\noften at the bottom middle of the sac."},
					{"display": "Veiny", "tag": "veiny balls"}]}
		},
	"breasts": {
		"menu": "Torso",
		"display": "Breasts",
		"tag": "breasts",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"exclude_standalone_when": ["size", "color"],
		"properties": {
			"size": {
				"display": "Size",
				"mode": PropertyMode.DROPDOWN,
				"default": 2,
				"options": [
					{"display": "Flat", "tag": "flat chested"},
					{"display": "Small", "tag": "small breasts"},
					{"display": "Average", "tag": "medium breasts"},
					{"display": "Big", "tag": "big breasts", "tooltip": "Above average but still realistic, breasts"},
					{"display": "Huge", "tag": "huge breasts", "tooltip": "Very large but still 'believable' breasts"},
					{"display": "Hyper", "tag": "hyper breasts", "tooltip": "Disproportionately large breasts\nfar beyond the realm or reality"}]},
			"color": {
				"display": "Breast Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} breasts"},
			"attributes": {
				"display": "Attributes",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Featureless", "tag": "featureless breasts", "tooltip": "Breasts without nipples/areola"},
					{"display": "Top Heavy", "tag": "top heavy", "tooltip": "A physique where the upper body/breasts has noticeably more mass than their lower body"}]}}
		},
	"beak": {
		"menu": "Head",
		"display": "Beak",
		"tag": "beak",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"properties": {
			"color": {
				"display": "Beak color",
				"mode": PropertyMode.COLORS,
				"tag": "{c} beak"}}
		},
	"claws": {
		"menu": "Limbs",
		"display": "Claws",
		"tag": "claws",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"properties": {
			"color": {
				"display": "Claw Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} claws"},
			"location": {
				"display": "Location",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Toe", "tag": "toe claws"},
					{"display": "Finger", "tag": "finger claws"},
					{"display": "Heel", "tag": "heel claw"}]},
			"length": {
				"display": "Length",
				"mode": PropertyMode.CHECK,
				"check_display": "Long Claws",
				"tags": {true: "long claws"},
				"tooltip": "Above average claw length"},
			"size": {
				"display": "Size",
				"mode": PropertyMode.DROPDOWN,
				"tooltip": "How big are the claws",
				"default": 1,
				"options": [
					{"display": "Small", "tag": "small claws"},
					{"display": "Average"},
					{"display": "Big", "tag": "big claws"}]}
			}
		},
	"ears": {
		"menu": "Head",
		"display": "Ears",
		"properties": {
			"count": {
				"display": "Ear Count",
				"mode": PropertyMode.RANGE,
				"range": {"min": -1, "max": 20},
				"default": 2,
				"tooltip": "How many ears the character has",
				"format": {
					"-1": "",
					"0": "earless",
					"1": "1 ear",
					"2": "",
					"_": "{n} ears"}},
			"color": {
				"display": "Ear Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} ears"},
			"size": {
				"display": "Size",
				"mode": PropertyMode.DROPDOWN,
				"tooltip": "How big in general scale the ears are",
				"default": 1,
				"options": [
					{"display": "Small", "tag": "small ears"},
					{"display": "Average"},
					{"display": "Big", "tag": "big ears"},
					{"display": "Huge", "tag": "huge ears"},
					{"display": "Hyper", "tag": "hyper ears"}]},
			"length": {
				"display": "Length",
				"mode": PropertyMode.DROPDOWN,
				"tooltip": "How long the ears are",
				"default": 1,
				"options": [
					{"display": "Short", "tag": "short ears"},
					{"display": "Average"},
					{"display": "Long", "tag": "long ears"}]},
			"pierced": {
				"display": "Pierced",
				"mode": PropertyMode.CHECK,
				"check_display": "Has Piercings",
				"tags": {true: "ear piercing"}}
		}},
	"eyes": {
		"menu": "Head",
		"display": "Eyes",
		"properties": {
			"count": {
				"display": "Eye Count",
				"mode": PropertyMode.RANGE,
				"default": 2,
				"range": {"min": -1, "max": 20},
				"format": {
					"-1": "",
					"0": "eyeless",
					"1": "1 eye",
					"2": "",
					"_": "{n} eyes"}},
			"sclera": {
				"display": "Sclera Color",
				"mode": PropertyMode.COLORS,
				"tag": "{c} sclera",
				"overrides": {
					"white": ""}},
			"color": {
				"display": "Eye Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} eye"},
			"chromia": {
				"display": "Heterochromia",
				"mode": PropertyMode.CHECK,
				"check_display": "Has heterochromia",
				"tooltip": "When a character's two entirely different colored eyes",
				"tags": {true: "heterochromia"}},
			"shape": {
				"display": "Style",
				"mode": PropertyMode.DROPDOWN,
				"tooltip": "When the entire eye or the whole iris shape is different.",
				"options": [
					{"display": "Regular"},
					{"display": "Beady", "tag": "beady eyes"},
					{"display": "Dot", "tag": "dot eyes"},
					{"display": "Heart", "tag": "heart eyes"},
					{"display": "Ringed", "tag": "ringed eyes"},
					{"display": "Spiral", "tag": "spiral eyes"},
					{"display": "Star", "tag": "star eyes"},
					{"display": "X", "tag": "x eyes"}]},
			"pupils": {
				"display": "Pupils",
				"mode": PropertyMode.DROPDOWN,
				"tooltip": "The, circle at the center of the iris.",
				"options": [
					{"display": "Circle"},
					{"display": "Slit", "tag": "slit pupils"},
					{"display": "Horizontal", "tag": "horizontal pupils"},
					{"display": "heart", "tag": "heart pupils"},
					{"display": "Square", "tag": "square pupils"},
					{"display": "Spiral", "tag": "spiral pupils"},
					{"display": "Symbol", "tag": "symbol-shaped pupils"},
					{"display": "X", "tag": "x pupils"},
					{"display": "None", "tag": "no pupils"}]}
		}},
	"feet": {
		"menu": "Limbs",
		"display": "Feet",
		"tag": "feet",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"exclude_standalone_when": [
			"color",
			"type",
			"webbed"],
		"properties": {
			"color": {
				"display": "Feet Colors",
				"mode": PropertyMode.COLORS,
				"combine_with": "type",
				"combine_if": {
					"paws": "{c} paws",
					"hooves": "{c} hooves",
					"talons": "{c} talons"},
				"tag": "{c} feet"},
			"toes": {
				"display": "Toe Count",
				"mode": PropertyMode.RANGE,
				"tooltip": "How many toes are in each feet",
				"range": {"min": -1, "max": 10},
				"default": 4,
				"format": {
					"-1": "",
					"0": "featureless feet",
					"1": "1 toe",
					"_": "{n} toes"}},
			"form": {
				"display": "Form",
				"mode": PropertyMode.DROPDOWN,
				"tooltip": "The shape of the feet",
				"default": 1,
				"options": [
					{"display": "N/A"},
					{"display": "Plantigrade", "tag": "plantigrade", "tooltip": "Naturally walks or stands on its metatarsals"},
					{"display": "Digitigrade", "tag": "digitigrade", "tooltip": "Naturally walks or stands on its digits"},
					{"display": "Unguligrade", "tag": "unguligrade", "tooltip": "Naturally walks or stands only on hooves"},
					{"display": "Hooved plantigrade", "tag": "hooved plantigrade", "tooltip": "Has hooves but naturally\nwalks or stands on their metatarsals"},
					{"display": "Featureless", "tag": "featureless feet"}]},
			"type": {
				"display": "Feet Type",
				"mode": PropertyMode.DROPDOWN,
				"options": [
					{"display": "Humanoid", "tag": "humanoid feet"},
					{"display": "Paws", "tag": "paws"},
					{"display": "Talons", "tag": "talons"},
					{"display": "Hooves", "tag": "hooves"},
					{"display": "N/A"}]},
			"webbed": {
				"display": "Webbed",
				"mode": PropertyMode.CHECK,
				"check_display": "Webbed Feet",
				"tags": {true: "webbed feet"}}
		}},
	"frill": {
		"menu": "Other",
		"display": "Frill",
		"tag": "frill (anatomy)",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"properties": {
			"color": {
				"display": "Frill Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} frill"},
			"location": {
				"display": "Location",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Head", "tag": "head frill"},
					{"display": "Ears", "tag": "ear frill"},
					{"display": "Neck", "tag": "neck frill"},
					{"display": "Back", "tag": "dorsal frill"},
					{"display": "Fin", "tag": "fin frill"},
					{"display": "Tail", "tag": "tail frill"}]},
		}},
	"hair": {
		"menu": "Head",
		"display": "Hair",
		"tag": "hair",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"properties": {
			"length": {
				"display": "Length",
				"mode": PropertyMode.DROPDOWN,
				"options": [
					{"display": "Short Hair", "tag": "short hair", "tooltip": "Hair above neck"},
					{"display": "Average Hair"},
					{"display": "Long Hair", "tag": "long hair", "tooltip": "Hair below neck"}]},
			"color": {
				"display": "Color",
				"mode": PropertyMode.COLORS,
				"tag": "{c} hair",
				"overrides": {
					"yellow": "blonde hair"}}}},
	"hands": {
		"menu": "Limbs",
		"display": "Hands",
		"properties": {
			"shape": {
				"display": "Hand Shape",
				"mode": PropertyMode.DROPDOWN,
				"options": [
					{"display": "Humanoid"},
					{"display": "Paw", "tag": "handpaw", "tooltip": "A non-humanoid hand that resembles a paw"},
					{"display": "Talon", "tag": "talon hands", "tooltip": "A non-humanoid hand that resembles a talon"}]},
			"webbed": {
				"display": "Webbed Hands",
				"mode": PropertyMode.CHECK,
				"check_display": "Webbed",
				"tags": {true: "webbed hands"}},
			"color": {
				"display": "Hand Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} hands"},
			"finger_count": {
				"display": "Finger Count",
				"mode": PropertyMode.RANGE,
				"range": {"min": -1, "max": 10},
				"default": 5,
				"format": {
					"-1": "",
					"0": "featureless hands",
					"1": "1 finger",
					"_": "{n} fingers"}},
			"nails": {
				"display": "Nail Shape",
				"mode": PropertyMode.DROPDOWN,
				"options": [
					{"display": "Humanoid", "tag": "fingernails"},
					{"display": "Claws", "tag": "finger claws"},
					{"display": "Hooves", "tag": "hooved fingers"},
					{"display": "N/A"}]}
		}},
	"hips": {
		"menu": "Torso",
		"display": "Hips",
		"properties": {
			"width": {
				"display": "Size",
				"mode": PropertyMode.DROPDOWN,
				"default": 1,
				"options": [
					{"display": "Narrow", "tag": "narrow hips"},
					{"display": "Average"},
					{"display": "Wide", "tag": "wide hips", "tooltip": "Larger-than-average hips but still realistic"},
					{"display": "Huge", "tag": "huge hips", "tooltip": "Unrealistically wide hips,\nbut still 'believable'"},
					{"display": "Hyper", "tag": "hyper hips", "tooltip": "Disproportionally wide hips\nfar beyond the realm of reality"}]},
			"bot_heavy": {
				"display": "Bottom Heavy",
				"mode": PropertyMode.CHECK,
				"check_display": "Is Bottom Heavy",
				"tooltip": "The character's lower half is\nnotably larger than their upper body.",
				"tags": {true: "bottom heavy"}}
		}},
	"horn": {
		"menu": "Other",
		"display": "Horns",
		"tag": "horn",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"properties": {
			"location": {
				"display": "Locations",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Arm", "tag": "arm horn"},
					{"display": "Back", "tag": "back horn"},
					{"display": "Cheek", "tag": "cheek horn"},
					{"display": "Chest", "tag": "chest horn"},
					{"display": "Chin", "tag": "chin horn"},
					{"display": "Ear", "tag": "ear horn"},
					{"display": "Floating", "tag": "floating horn"},
					{"display": "Forehead", "tag": "forehead horn"},
					{"display": "Head", "tag": "head horn"},
					{"display": "Jaw", "tag": "jaw horn"},
					{"display": "Nose", "tag": "nose horn"},
					{"display": "Shoulder", "tag": "shoulder horn"}]},
			"color": {
				"display": "Horn Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} horn"},
			"count": {
				"display": "Count",
				"mode": PropertyMode.RANGE,
				"range": {"min": 0, "max": "20"},
				"default": 2,
				"tooltip": "How many horns the character has",
				"format": {
					"0": "",
					"1": "1 horn",
					"_": "{n} horns"}},
			"shape": {
				"display": "Shape",
				"mode": PropertyMode.DROPDOWN,
				"options": [
					{"display": "Straigth", "tag": "straight horn"},
					{"display": "Curved", "tag": "curved horn"},
					{"display": "Forked", "tag": "forked horn"},
					{"display": "Spiral", "tag": "spiral horn"},
					{"display": "N/A"}]},
			"texture": {
				"display": "Texture",
				"mode": PropertyMode.DROPDOWN,
				"options": [
					{"display": "Smooth", "tag": "smooth horn"},
					{"display": "Ridged", "tag": "ridged horn"},
					{"display": "N/A"}]},
			"length": {
				"display": "Lenght",
				"mode": PropertyMode.DROPDOWN,
				"default": 1,
				"options": [
					{"display": "Short", "tag": "short horn"},
					{"display": "Average"},
					{"display": "Long", "tag": "long horn"},
					{"display": "N/A"}]}
		}},
	"knot": {
		"menu": "Genitals",
		"display": "Knot",
		"tag": "knot",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"properties": {
			"size": {
				"display": "Size",
				"mode": PropertyMode.DROPDOWN,
				"default": 1,
				"options": [
					{"display": "Small", "tag": "small knot"},
					{"display": "Regular"},
					{"display": "Big", "tag": "big knot"},
					{"display": "Huge", "tag": "huge knot"},
					{"display": "Hyper", "tag": "hyper knot"}]},
			"color": {
				"display": "Knot Color",
				"mode": PropertyMode.COLORS,
				"tag": "{c} knot"},
			"attributes": {
				"display": "Attributes",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Multi-knot", "tag": "multi knot", "tooltip": "Multiple Knots"},
					{"display": "Veiny", "tag": "veiny knot"}]}
		}},
	"markings": {
		"menu": "Body",
		"display": "Markings",
		"tag": "markings",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"tooltip": "A unique, often non-repeating, shape.",
		"properties": {
			"color": {
				"display": "Marking Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} markings"},
			"glow": {
				"display": "Glowing",
				"mode": PropertyMode.CHECK,
				"check_display": "Markings Glow",
				"tags": {true: "glowing markings"}},
			"shape": {
				"display": "Shape",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Arrow", "tag": "arrow (marking)"},
					{"display": "Cogweel", "tag": "cogweel (marking)"},
					{"display": "Diamond", "tag": "diamond (marking)"},
					{"display": "Handprint", "tag": "handprint (marking)"},
					{"display": "Heart", "tag": "heart (marking)"},
					{"display": "Mole", "tag": "mole (marking)"},
					{"display": "Moon", "tag": "moon (marking)"},
					{"display": "Musical Note", "tag": "musical note (marking)"},
					{"display": "Pawprint", "tag": "pawprint (marking)"},
					{"display": "Radiation Symbol", "tag": "radiation symbol (marking)"},
					{"display": "Skull", "tag": "skull (marking)"},
					{"display": "Star", "tag": "star (marking)"},
					{"display": "Sun", "tag": "sun (marking)"},
					{"display": "Tear", "tag": "tear (marking)"}]},
			"location": {
				"display": "Locations",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Ankle", "tag": "ankle markings"},
					{"display": "Anus", "tag": "anus markings"},
					{"display": "Arm", "tag": "arm markings"},
					{"display": "Back", "tag": "back markings"},
					{"display": "Back Of Head", "tag": "occipital markings"},
					{"display": "Ball", "tag": "ball markings"},
					{"display": "Belly", "tag": "belly markings"},
					{"display": "Breast", "tag": "breast markings"},
					{"display": "Butt", "tag": "butt markings"},
					{"display": "Cheek", "tag": "cheek markings"},
					{"display": "Chest", "tag": "chest markings"},
					{"display": "Ear", "tag": "ear markings"},
					{"display": "Eye", "tag": "eye markings"},
					{"display": "Facial", "tag": "facial markings"},
					{"display": "Foot", "tag": "foot markings"},
					{"display": "Forehead", "tag": "forehead markings"},
					{"display": "Hand", "tag": "hand markings"},
					{"display": "Hip", "tag": "hip markings"},
					{"display": "Leg", "tag": "leg markings"},
					{"display": "Neck", "tag": "neck markings"},
					{"display": "Penis", "tag": "penis markings"},
					{"display": "Sheath", "tag": "sheath markings"},
					{"display": "Shoulder", "tag": "shoulder markings"},
					{"display": "Slit", "tag": "slit markings"},
					{"display": "Snout", "tag": "snout markings"},
					{"display": "Tail", "tag": "tail markings"},
					{"display": "Thigh", "tag": "thigh markings"},
					{"display": "Vulva", "tag": "vulva markings"},
					{"display": "Wing", "tag": "wing markings"},
					{"display": "Wrist", "tag": "wrist markings"}]}
		}},
	"nipples": {
		"menu": "Torso",
		"display": "Nipples",
		"tag": "nipples",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"exclude_standalone_when": [
			"nipple_count",
			"nipple_size",
			"color",
			"nipple_props"],
		"properties": {
			"nipple_count": {
				"display": "Nipple Count",
				"mode": PropertyMode.RANGE,
				"tooltip": "How many nipples the character has",
				"default": 2,
				"range": {"min": -1, "max": 20},
				"format": {
					"-1": "",
					"0": "featureless breasts",
					"1": "1 nipple",
					"2": "",
					"_": "{n} nipples"}},
			"nipple_size": {
				"display": "Nipple Size",
				"mode": PropertyMode.DROPDOWN,
				"default": 1,
				"options": [
					{"display": "Small", "tag": "small nipples"},
					{"display": "Average"},
					{"display": "Big", "tag": "big nipples"},
					{"display": "Huge", "tag": "huge nipples"},
					{"display": "Hyper", "tag": "hyper nipples"}]},
			"color": {
				"display": "Nipple Color",
				"mode": PropertyMode.COLORS,
				"tag": "{c} nipples"},
			"height": {
				"display": "Nipple Height",
				"mode": PropertyMode.DROPDOWN,
				"default": 1,
				"options": [
					{"display": "Inverted", "tag": "inverted nipples"},
					{"display": "Average"},
					{"display": "Erect", "tag": "erect nipples"}]},
			"nipple_props": {
				"display": "Nipple Properties",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Puffy", "tag": "puffy nipples"},
					{"display": "Pierced", "tag": "pierced nipples"},
					{"display": "Mottled", "tag": "mottled nipples"},
					{"display": "Glistening", "tag": "glistening nipples"},
					{"display": "Glowing", "tag": "glowing nipples"},
					{"display": "Gaping", "tag": "gaping nipples"},
					{"display": "Dip", "tag": "nipple dip", "tooltip": "When the nipples have a gentle indentation or slit in them."}
				]},
			"areola_size": {
				"display": "Areola Size",
				"mode": PropertyMode.DROPDOWN,
				"default": 1,
				"options": [
					{"display": "Small", "tag": "small areola"},
					{"display": "Average"},
					{"display": "Big", "tag": "big areola"},
					{"display": "Huge", "tag": "huge areola"},
					{"display": "Hyper", "tag": "hyper areola"}]},
			"areola_shape": {
				"display": "Areola Shape",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Round"},
					{"display": "Heart", "tag": "heart areola"},
					{"display": "Star", "tag": "star areola"}]
					},
			"areola_props": {
				"display": "Areola Properties",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Glistening", "tag": "glistening areola"},
					{"display": "Glowing", "tag": "glowing areola"},
					{"display": "Mottled", "tag": "mottled areola"},
					{"display": "Pierced", "tag": "pierced areola"},
					{"display": "Puffy", "tag": "puffy areola"}
				]}}},
	"paws": {
		"menu": "Limbs",
		"display": "Paws",
		"tag": "paws",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"properties": {
			"color": {
				"display": "Paw Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} paws"}}},
	"pawpads": {
		"menu": "Limbs",
		"display": "Pawpads",
		"tag": "pawpads",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"properties": {
			"color": {
				"display": "Pawpad Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} pawpads"}}},
	"patterns": {
		"menu": "Body",
		"display": "Patterns",
		"tag": "markings",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"tooltip": "Marks or shapes on the body, often repeating.",
		"properties": {
			"color": {
				"display": "Pattern Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} markings"},
			"glow": {
				"display": "Glow",
				"mode": PropertyMode.CHECK,
				"check_display": "Glowing Patterns",
				"tags": {true: "glowing markings"}
			},
			"pattern": {
				"display": "Pattern",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Blaze", "tag": "blaze (marking)"},
					{"display": "Chevron", "tag": "chevron (marking)"},
					{"display": "Circuit", "tag": "circuit (marking)"},
					{"display": "Fingerless", "tag": "fingerless (marking)"},
					{"display": "Flame", "tag": "flame (marking)"},
					{"display": "Floral", "tag": "floral (marking)"},
					{"display": "Gloves", "tag": "gloves (marking)"},
					{"display": "Mask", "tag": "mask (marking)"},
					{"display": "Muzzle", "tag": "muzzle (marking)"},
					{"display": "Ring", "tag": "ring (marking)"},
					{"display": "Rune", "tag": "rune (marking)"},
					{"display": "Socks", "tag": "socks (marking)"},
					{"display": "Spiral", "tag": "spiral (marking)"},
					{"display": "Spotted", "tag": "spotted (marking)"},
					{"display": "Stockings", "tag": "stockings (marking)"},
					{"display": "Striped", "tag": "striped (marking)"},
					{"display": "Toeless", "tag": "toeless (marking)"},
					{"display": "Tribal", "tag": "tribal (marking)"}]},
			"location": {
				"display": "Locations",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Ankle", "tag": "ankle markings"},
					{"display": "Anus", "tag": "anus markings"},
					{"display": "Arm", "tag": "arm markings"},
					{"display": "Back", "tag": "back markings"},
					{"display": "Back Of Head", "tag": "occipital markings"},
					{"display": "Ball", "tag": "ball markings"},
					{"display": "Belly", "tag": "belly markings"},
					{"display": "Breast", "tag": "breast markings"},
					{"display": "Butt", "tag": "butt markings"},
					{"display": "Cheek", "tag": "cheek markings"},
					{"display": "Chest", "tag": "chest markings"},
					{"display": "Ear", "tag": "ear markings"},
					{"display": "Eye", "tag": "eye markings"},
					{"display": "Facial", "tag": "facial markings"},
					{"display": "Foot", "tag": "foot markings"},
					{"display": "Forehead", "tag": "forehead markings"},
					{"display": "Hand", "tag": "hand markings"},
					{"display": "Hip", "tag": "hip markings"},
					{"display": "Leg", "tag": "leg markings"},
					{"display": "Neck", "tag": "neck markings"},
					{"display": "Penis", "tag": "penis markings"},
					{"display": "Sheath", "tag": "sheath markings"},
					{"display": "Shoulder", "tag": "shoulder markings"},
					{"display": "Slit", "tag": "slit markings"},
					{"display": "Snout", "tag": "snout markings"},
					{"display": "Tail", "tag": "tail markings"},
					{"display": "Thigh", "tag": "thigh markings"},
					{"display": "Vulva", "tag": "vulva markings"},
					{"display": "Wing", "tag": "wing markings"},
					{"display": "Wrist", "tag": "wrist markings"}]}
		}},
	"penis": {
		"menu": "Genitals",
		"display": "Penis",
		"tag": "penis",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"exclude_standalone_when": [
			"count", "type", "color", "size", "length", "girth"],
		"properties": {
			"count": {
				"display": "Count",
				"mode": PropertyMode.RANGE,
				"range": {"min": 0, "max": 20},
				"default": 1,
				"format": {
					"0": "",
					"1": "",
					"_": "{n} penises"}},
			"type": {
				"display": "Shape",
				"mode": PropertyMode.DROPDOWN,
				"options": [
					{"display": "Humanoid", "tag": "humanoid penis"},
					{"display": "Animal", "tag": "animal penis", "tooltip": "When the penis belongs to an animal"},
					{"display": "Prehensile", "tag": "prehensile penis"},
					{"display": "Hybrid", "tag": "hybrid penis"},
					{"display": "Mechanical", "tag": "mechanical penis"},
					{"display": "Unusual", "tag": "unusual penis"},
					{"display": "N/A"}]},
			"animal_type": {
				"display": "Animal Shape",
				"mode": PropertyMode.DROPDOWN,
				"tooltip": "The shape of the animal the penis is of",
				"enabled_when": {"property": "type", "is": "animal penis"},
				"options": [
					{"display": "N/A"},
					{"display": "Ant-Eater", "tag": "anteater penis"},
					{"display": "Antelope", "tag": "antelope penis"},
					{"display": "Armadillo", "tag": "armadillo penis"},
					{"display": "Bat", "tag": "chiropteran penis"},
					{"display": "Bear", "tag": "ursine penis"},
					{"display": "Bovine", "tag": "bovine penis"},
					{"display": "Camel", "tag": "camelid penis"},
					{"display": "Canine", "tag": "canine penis"},
					{"display": "Cervine", "tag": "cervine penis"},
					{"display": "Cetacean", "tag": "cetacean penis"},
					{"display": "Crocodile", "tag": "crocodilian penis"},
					{"display": "Duck", "tag": "duck penis"},
					{"display": "Echidna", "tag": "echidna penis"},
					{"display": "Elephant", "tag": "elephant penis"},
					{"display": "Equine", "tag": "equine penis"},
					{"display": "Feline", "tag": "feline penis"},
					{"display": "Fossa", "tag": "fossa penis"},
					{"display": "Gastropod", "tag": "gastropod penis"},
					{"display": "Giraffe", "tag": "giraffe penis"},
					{"display": "Goat", "tag": "caprine penis"},
					{"display": "Hyena", "tag": "hyaenid penis"},
					{"display": "Kangaroo", "tag": "marsupial penis"},
					{"display": "Ostrich", "tag": "ostrich penis"},
					{"display": "Otter", "tag": "lutrine penis"},
					{"display": "Pig", "tag": "porcine penis"},
					{"display": "Rabbit", "tag": "lagomorph penis"},
					{"display": "Raccoon", "tag": "raccoon penis"},
					{"display": "Rhino", "tag": "rhino penis"},
					{"display": "Rodent", "tag": "rodent penis"},
					{"display": "Seal", "tag": "seal penis"},
					{"display": "Shark", "tag": "claspers"},
					{"display": "Tapir", "tag": "tapir penis"},
					{"display": "Tasmanian Tiger", "tag": "thylacine penis"},
					{"display": "Turtle", "tag": "turtle penis"},
					{"display": "Weasel", "tag": "mustelid penis"}]},
			"knotted_canine": {
				"display": "Knotted",
				"mode": PropertyMode.CHECK,
				"check_display": "Knotted Penis",
				"tooltip": "When the penis of the character posseses a knot",
				"tags": {true: "knotted penis"},
				"enabled_when": {"property": "animal_type", "is": "canine penis"}},
			"color": {
				"display": "Penis Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} penis"},
			"size": {
				"display": "Size",
				"mode": PropertyMode.DROPDOWN,
				"default": 2,
				"options": [
					{"display": "Micro", "tag": "micropenis"},
					{"display": "Small", "tag": "small penis"},
					{"display": "Average"},
					{"display": "Big", "tag": "big penis"},
					{"display": "Huge", "tag": "huge penis"},
					{"display": "Hyper", "tag": "hyper penis"}]},
			"length": {
				"display": "Length",
				"mode": PropertyMode.DROPDOWN,
				"default": 1,
				"options": [
					{"display": "Short", "tag": "short penis"},
					{"display": "Average"},
					{"display": "Long", "tag": "long penis"}]},
			"girth": {
				"display": "Girth",
				"mode": PropertyMode.DROPDOWN,
				"default": 1,
				"options": [
					{"display": "Thin", "tag": "thin penis"},
					{"display": "Average"},
					{"display": "Thick", "tag": "thick penis"}]},
			"erect": {
				"display": "Erection",
				"mode": PropertyMode.DROPDOWN,
				"options": [
					{"display": "Flaccid", "tag": "flaccid"},
					{"display": "Half-Erect", "tag": "half-erect"},
					{"display": "Erect", "tag": "erection"}]},
			"texture": {
				"display": "Texture",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Barbed", "tag": "penile spines"},
					{"display": "Nubbed", "tag": "nubbed penis"},
					{"display": "Ribbed", "tag": "ribbed penis"},
					{"display": "Ridged", "tag": "ridged penis"},
					{"display": "Scaled", "tag": "scaled penis"},
					{"display": "Spiked", "tag": "spiked penis"}]},
			"traits": {
				"display": "Traits",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Hemipenes", "tag": "hemipenes"},
					{"display": "Knotted", "tag": "knotted penis"},
					{"display": "Medial Ring", "tag": "medial ring"}]},
			"attributes": {
				"display": "Attributes",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Anatomically Correct", "tag": "anatomically correct penis"},
					{"display": "Mottled", "tag": "mottled penis"},
					{"display": "Pierced", "tag": "penis piercing"},
					{"display": "Prehensile", "tag": "prehensile penis"},
					{"display": "Veiny", "tag": "veiny penis"}
					]}
		}},
	"pussy": {
		"menu": "Genitals",
		"display": "Pussy",
		"tag": "vulva",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"properties": {
			"type": {
				"display": "Shape",
				"mode": PropertyMode.DROPDOWN,
				"options": [
					{"display": "Humanoid", "tag": "humanoid vulva"},
					{"display": "Animal", "tag": "animal vulva"},
					{"display": "Hybrid", "tag": "hybrid vulva"},
					{"display": "Mechanical", "tag": "mechanical vulva"},
					{"display": "Unusual", "tag": "unusual vulva"},
					{"display": "N/A"}]},
			"color": {
				"display": "Pussy Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} vulva"},
			"size": {
				"display": "Size",
				"mode": PropertyMode.DROPDOWN,
				"options": [
					{"display": "Small", "tag": "small vulva"},
					{"display": "Average"},
					{"display": "Big", "tag": "big vulva"},
					{"display": "Hyper", "tag": "hyper vulva"}]},
			"attributes": {
				"display": "Attributes",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Anatomically Correct", "tag": "anatomically correct vulva", "tooltip": "A vulva that matches the character's species"},
					{"display": "Innie", "tag": "innie vulva"},
					{"display": "Plump", "tag": "plump labia"},
					{"display": "Gaping", "tag": "gaping vagina"}]}
		}},
	"ridges": {
		"menu": "Other",
		"display": "Ridges",
		"tag": "ridges",
		"include_standalone": StandaloneMode.ALWAYS,
		"tooltip": "A row of blunt protrusions on the body",
		"properties": {
			"location": {
				"display": "Location",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Head", "tag": "head ridge"},
					{"display": "Dorsal", "tag": "dorsal ridge"},
					{"display": "Tail", "tag": "tail ridge"},
					{"display": "N/A"}]}}},
	"sheath": {
		"menu": "Genitals",
		"display": "Sheath",
		"tag": "sheath",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"exclude_standalone_when": ["size", "length", "girth", "color"],
		"properties": {
			"size": {
				"display": "Size",
				"mode": PropertyMode.DROPDOWN,
				"default": 1,
				"options": [
					{"display": "Small", "tag": "small sheath"},
					{"display": "Average"},
					{"display": "Big", "tag": "big sheath"},
					{"display": "Huge", "tag": "huge sheath"},
					{"display": "Hyper", "tag": "hyper sheath"}]},
			"length": {
				"display": "Length",
				"mode": PropertyMode.CHECK,
				"check_display": "Long Sheath",
				"tooltip": "A sheath that is longer than average\noften reaching or passing the navel.",
				"tags": {true: "long sheath"}},
			"girth": {
				"display": "Thick",
				"mode": PropertyMode.CHECK,
				"check_display": "Is Thick",
				"tags": {true: "thick sheath"}},
			"style": {
				"display": "Attatched",
				"mode": PropertyMode.DROPDOWN,
				"options": [
					{"display": "N/A"},
					{"display": "Attached", "tag": "attached sheath", "tooltip": "When the majority of the length of the\nsheath is attached to the underbelly"},
					{"display": "Detached", "tag": "detached sheath", "tooltip": "A sheath that hangs down, floating free or\nis otherwise just attached primarily at its base"}]},
			"color": {
				"display": "Color",
				"mode": PropertyMode.COLORS,
				"tag": "{c} sheath"},
			"pattern": {
				"display": "Markings",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Striped", "tag": "striped sheath"},
					{"display": "Spotted", "tag": "spotted sheath"}]},
			"attributes": {
				"display": "Attributes",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Retracted", "tag": "retracted sheath"},
					{"display": "Glowing", "tag": "glowing sheath"},
					{"display": "Pierced", "tag": "sheath piercing"},
					{"display": "Slit", "tag": "sheath slit", "tooltip": "The opening of the sheath where fur is not present."}]}
		}},
	"genital_slit": {
		"menu": "Genitals",
		"display": "Genital Slit",
		"tag": "genital slit",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"exclude_standalone_when": ["size", "color"],
		"properties": {
			"size": {
				"display": "Size",
				"mode": PropertyMode.DROPDOWN,
				"options": [
					{"display": "Small", "tag": "small genital slit"},
					{"display": "Average"},
					{"display": "Big", "tag": "big genital slit"},
					{"display": "Huge", "tag": "huge genital slit"},
					{"display": "Hyper", "tag": "hyper genital slit"}]},
			"color": {
				"display": "Slit Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} genital slit"},
			"attributes": {
				"display": "Attributes",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Puffy", "tag": "puffy genital slit"},
					{"display": "Gaping", "tag": "gaping slit"}]}
		}},
	"spikes": {
		"menu": "Other",
		"display": "Spikes",
		"tag": "spikes (anatomy)",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"tooltip": "Sharp pointy protrusions, as part of a characters anatomy",
		"properties": {
			"color": {
				"display": "Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} spikes"},
			"locations": {
				"display": "Location",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Arms", "tag": "arm spikes"},
					{"display": "Elbow", "tag": "elbow spikes"},
					{"display": "Back", "tag": "back spikes"},
					{"display": "Chest", "tag": "chest spike"},
					{"display": "Face", "tag": "facial spikes"},
					{"display": "Cheek", "tag": "cheek spikes"},
					{"display": "Chin", "tag": "chin spikes"},
					{"display": "Jaw", "tag": "jaw spikes"},
					{"display": "Hand", "tag": "hand spikes"},
					{"display": "Head", "tag": "head spikes"},
					{"display": "Leg", "tag": "leg spikes"},
					{"display": "Belly", "tag": "spiked abdomen"},
					{"display": "Balls", "tag": "spiked balls"},
					{"display": "Penis", "tag": "spiked penis"},
					{"display": "Shell", "tag": "spiked shell"},
					{"display": "Tail", "tag": "spiked tail"},
					{"display": "Wings", "tag": "spiked wings"}]},
		}},
	"tail": {
		"menu": "Limbs",
		"display": "Tail",
		"tag": "tail",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"properties": {
			"type": {
				"display": "Tail Type",
				"mode": PropertyMode.DROPDOWN,
				"options": [
					{"display": "Furry", "tag": "furry tail"},
					{"display": "Scaly", "tag": "scaly tail"},
					{"display": "Feathery", "tag": "tail feathers"},
					{"display": "Fish", "tag": "fish tail"},
					{"display": "Snake", "tag": "snake tail"},
					{"display": "N/A"}]},
			"color": {
				"display": "Tail Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} tail"},
			"size": {
				"display": "Size",
				"mode": PropertyMode.DROPDOWN,
				"default": 1,
				"options": [
					{"display": "Small", "tag": "small tail"},
					{"display": "Average"},
					{"display": "Big", "tag": "big tail"},
					{"display": "Huge", "tag": "huge tail"},
					{"display": "Hyper", "tag": "hyper tail"}]},
			"girth": {
				"display": "Girth",
				"mode": PropertyMode.DROPDOWN,
				"default": 2,
				"options": [
					#"Line,Thin,Average,Thick"
					{"display": "Line", "tag": "line tail"},
					{"display": "Thin", "tag": "thin tail"},
					{"display": "Average"},
					{"display": "Thick", "tag": "thick tail"}]},
			"length": {
				"display": "Length",
				"mode": PropertyMode.DROPDOWN,
				"default": 1,
				"options": [
					{"display": "Short", "tag": "short tail"},
					{"display": "Average"},
					{"display": "Long", "tag": "long tail"}]},
			"shape": {
				"display": "Shape",
				"mode": PropertyMode.DROPDOWN,
				"options": [
					{"display": "N/A"},
					{"display": "Scut", "tag": "scut tail"},
					{"display": "Nub", "tag": "nub tail"},
					{"display": "Forked", "tag": "forked tail"}]},
			"form": {
				"display": "Form",
				"mode": PropertyMode.DROPDOWN,
				"options": [
					{"display": "N/A"},
					{"display": "Curved", "tag": "curved tail"},
					{"display": "Curled", "tag": "curled tail"},
					{"display": "Crooked", "tag": "crooked tail"},
					{"display": "Erect", "tag": "erect tail"},
					{"display": "Wavy", "tag": "wavy tail"}]},
			"tip": {
				"display": "Tail Tip",
				"mode": PropertyMode.DROPDOWN,
				"options": [
					{"display": "N/A"},
					{"display": "Tuft", "tag": "tail tuft"},
					{"display": "Mace", "tag": "mace tail"},
					{"display": "Spade", "tag": "spade tail"},
					{"display": "Blade", "tag": "blade tail"}]},
			"prehensile": {
				"display": "Prehensile",
				"mode": PropertyMode.CHECK,
				"check_display": "Is prehensile",
				"tags": {true: "prehensile tail"},
				"tooltip": "Tails that possess the ability to grasp,\nhold or otherwise control like a hand."}
		}},
	"tattoo": {
		"menu": "Other",
		"display": "Tattoo",
		"tag": "tattoo",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"properties": {
			"color": {
				"display": "Tattoo Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} tattoo"},
			"location": {
				"display": "Location",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Abdominal", "tag": "abdominal tattoo"},
					{"display": "Ankle", "tag": "ankle tattoo"},
					{"display": "Anus", "tag": "anus tattoo"},
					{"display": "Areola", "tag": "areola tattoo"},
					{"display": "Arm", "tag": "arm tattoo"},
					{"display": "Back", "tag": "back tattoo"},
					{"display": "Ball", "tag": "ball tattoo"},
					{"display": "Belly", "tag": "belly tattoo"},
					{"display": "Breast", "tag": "breast tattoo"},
					{"display": "Butt", "tag": "butt tattoo"},
					{"display": "Cheek", "tag": "cheek tattoo"},
					{"display": "Chest", "tag": "chest tattoo"},
					{"display": "Ear", "tag": "ear tattoo"},
					{"display": "Eye", "tag": "eye tattoo"},
					{"display": "Facial", "tag": "facial tattoo"},
					{"display": "Forehead", "tag": "forehead tattoo"},
					{"display": "Foot", "tag": "foot tattoo"},
					{"display": "Full Body", "tag": "full body tattoo"},
					{"display": "Hand", "tag": "hand tattoo"},
					{"display": "Head", "tag": "head tattoo"},
					{"display": "Hip", "tag": "hip tattoo"},
					{"display": "Leg", "tag": "leg tattoo"},
					{"display": "Navel", "tag": "navel tattoo"},
					{"display": "Neck", "tag": "neck tattoo"},
					{"display": "Nipple", "tag": "nipple tattoo"},
					{"display": "Penis", "tag": "penis tattoo"},
					{"display": "Pubic", "tag": "pubic tattoo"},
					{"display": "Shoulder", "tag": "shoulder tattoo"},
					{"display": "Tail", "tag": "tail tattoo"},
					{"display": "Thigh", "tag": "thigh tattoo"},
					{"display": "Tongue", "tag": "tongue tattoo"},
					{"display": "Vulva", "tag": "vulva tattoo"},
					{"display": "Waist", "tag": "waist tattoo"},
					{"display": "Wrist", "tag": "wrist tattoo"}]},
			"design": {
				"display": "Design",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Anchor", "tag": "anchor tattoo"},
					{"display": "Barcode", "tag": "barcode tattoo"},
					{"display": "Butterfly", "tag": "butterfly tattoo"},
					{"display": "Clover", "tag": "clover tattoo"},
					{"display": "Dragon", "tag": "dragon tattoo"},
					{"display": "Gender Symbol", "tag": "gender symbol tattoo"},
					{"display": "Heart", "tag": "heart tattoo"},
					{"display": "Pawprint", "tag": "pawprint tattoo"},
					{"display": "Pentagram", "tag": "pentagram tattoo"},
					{"display": "Skull", "tag": "skull tattoo"},
					{"display": "Star", "tag": "star tattoo"},
					{"display": "Sun", "tag": "sun tattoo"},
					{"display": "Tramp Stamp", "tag": "tramp stamp tattoo"},
					{"display": "Tribal", "tag": "tribal tattoo"},
					{"display": "Womb", "tag": "womb tattoo"}]},
			"attributes": {
				"display": "Attributes",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Glow", "tag": "glowing tattoo"}]}
		}},
	"teeth": {
		"menu": "Head",
		"display": "Teeth",
		"properties": {
			"type": {
				"display": "Type",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "N/A"},
					{"display": "Buckteeth", "tag": "buckteeth"},
					{"display": "Fangs", "tag": "fangs"},
					{"display": "Sabertooth", "tag": "sabertooth (anatomy)"},
					{"display": "Tusks", "tag": "tusks"}]},
			"color": {
				"display": "Teeth Colors",
				"mode": PropertyMode.COLORS,
				"overrides": {"white": ""}},
			"attributes": {
				"display": "Attributes",
				"options": [
					{"display": "Sharp", "tag": "sharp teeth"},
					{"display": "Snaggle Tooth", "tag": "snaggle tooth", "tooltip": "A tooth that is unaligned or broken"}]}
		}},
	"thighs": {
		"menu": "Torso",
		"display": "Thighs",
		"properties": {
			"girth": {
				"display": "Width",
				"mode": PropertyMode.DROPDOWN,
				"default": 3,
				"options": [
					{"display": "Stick", "tag": "stick thighs"},
					{"display": "Micro", "tag": "micro thighs"},
					{"display": "Thin", "tag": "thin thighs"},
					{"display": "Average"},
					{"display": "Thick", "tag": " thick thighs"},
					{"display": "Huge", "tag": "huge thighs"},
					{"display": "Hyper", "tag": "hyper thighs"}]},
			"color": {
				"display": "Thigh Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} thighs"},
			"gap": {
				"display": "Thigh Gap",
				"mode": PropertyMode.CHECK,
				"check_display": "Has Gap",
				"tags": {true: "thigh gap"}},
			"attributes": {
				"display": "Attributes",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Toned", "tag": "toned thighs"},
					{"display": "Muscular", "tag": "muscular thighs"},
					{"display": "Veiny", "tag": "veiny thighs"}]}
		}},
	"tongue": {
		"menu": "Head",
		"display": "Tongue",
		"tag": "tongue",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"properties": {
			"shape": {
				"display": "Shape",
				"mode": PropertyMode.DROPDOWN,
				"options": [
					{"display": "Regular"},
					{"display": "Forked", "tag": "forked tongue"},
					{"display": "Tapering", "tag": "tapering tongue"},
					{"display": "Segmented", "tag": "segmented tongue"},
					{"display": "Ribbed", "tag": "ribbed tongue"}]},
			"color": {
				"display": "Tongue Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} tongue"},
			"attributes": {
				"display": "Attributes",
				"mode": PropertyMode.MULTI_SELECT,
				"options": [
					{"display": "Barbed", "tag": "barbed tongue"},
					{"display": "Granular", "tag": "granular tongue"},
					{"display": "Slippery", "tag": "slippery tongue"},
					{"display": "Mellow", "tag": "mellow tongue"}]}
		}},
	"tuft": {
		"menu": "Other",
		"display": "Tuft",
		"tag": "tuft",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"properties": {
			"color": {
				"display": "Tuft Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} tuft"}}},
	"wings": {
		"menu": "Limbs",
		"display": "Wings",
		"tag": "wings",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"properties": {
			"color": {
				"display": "Wing Colors",
				"mode": PropertyMode.COLORS,
				"tag": "{c} wings"}}
	}}


const CLOTHING_ENTRIES: Dictionary[String, Dictionary] = {
	"armwear": {
		"display": "Armwear",
		"tag": "armwear",
		"only_tag": "armwear only",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"tooltip": "Articles of clothing designed to cover a considerable part of the arm and sometimes the hands",
		"entries": {
			"arm_warmer": {
				"display": "Arm Warmers",
				"tag": "arm warmers",
				"only_tag": "arm warmers only"},
			"bridal_gauntlets": {
				"display": "Bridal Gauntlets",
				"tag": "bridal gauntlets",
				"only_tag": "bridal gauntlets only",
				"tooltip": "Long, tight-fitting gloves,\nsecured around the middle finger"},
			"detached_sleeves": {
				"display": "Detached Sleeves",
				"tag": "detached sleeves"},
			"elbow_gloves": {
				"display": "Elbow Gloves",
				"tag": "Elbow Gloves"},
			"fishnet": {
				"display": "Fishnet Armwear",
				"tag": "fishnet armwear"},
			"wrist_warmer": {
				"display": "Wrist Warmers",
				"tag": "wrist warmers"}}},
	"bottomwear": {
		"display": "Bottomwear",
		"tag": "bottomwear",
		"only_tag": "bottomwear only",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"tooltip": "Clothing worn on the lower and outermost part of the body around the pelvic region",
		"entries": {
			"loincloth": {
				"display": "Loincloth",
				"tag": "loincloth",
				"only_tag": "loincloth only"},
			"pants": {
				"display": "Pants",
				"tag": "pants",
				"only_tag": "pants only"},
			"shorts": {
				"display": "Shorts",
				"tag": "shorts",
				"only_tag": "shorts only"},
			"skirt": {
				"display": "Skirt",
				"tag": "skirt",
				"only_tag": "skirt only"}}},
	"chastity": {
		"display": "Chastity",
		"tag": "chastity device",
		"only_tag": "chastity device only",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"tooltip": "A lockable BDSM device that limits access to the genitals",
		"entries": {
			"cage": {
				"display": "Chastity Cage",
				"tag": "chastity cage",
				"only_tag": "chastity cage only"},
			"belt": {
				"display": "Chastity Belt",
				"tag": "chastity belt",
				"only_tag": "chastity belt only"},
			"bra": {
				"display": "Chastity Bra",
				"tag": "chastity bra"}}},
	"collar": {
		"display": "Collar",
		"tag": "collar",
		"only_tag": "collar only",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"tooltip": "A device that snaps, buckles, and/or otherwise secures/locks around one's neck.",
		"entries": {
			"chain": {
				"display": "Chain Collar",
				"tag": "chain collar"},
			"frilly": {
				"display": "Frilly Collar",
				"tag": "frilly collar",
				"tooltip": "A collar decorated with frills or similar ornamentation"},
			"leather": {
				"display": "Leather Collar",
				"tag": "leather collar"},
			"metal": {
				"display": "Metal Collar",
				"tag": "metal collar"},
			"shock": {
				"display": "Shock Collar",
				"tag": "shock collar"},
			"spiked": {
				"display": "Spiked Collar",
				"tag": "spiked collar"},
			"studded": {
				"display": "Studded Collar",
				"tag": "studded collar"}}},
	"diaper": {
		"display": "Diaper",
		"tag": "diaper",
		"include_standalone": StandaloneMode.ALWAYS,
		"only_tag": "diaper only",
		"tooltip": "A type of underwear, recognized by its puffed out appearance, that allows one to release waste without the use of a toilet.",
		"entries": {
			"abu": {
				"display": "ABUniverse",
				"tag": "abuniverse"},
			"cloth": {
				"display": "Cloth Diaper",
				"tag": "cloth diaper"},
			"frilly": {
				"display": "Frilly Diaper",
				"tag": "frilly diaper"},
			"pullup": {
				"display": "Pull-Ups",
				"tag": "pull-ups (diaper)"}}},
	"eyewear": {
		"display": "Eyewear",
		"tag": "eyewear",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"only_tag": "eyewear only",
		"tooltip": "Items designed to be worn over\nyour eyes, usually to protect them",
		"entries": {
			"blinders": {
				"display": "Blinders",
				"tag": "blinders"},
				"blindfold": {
					"display": "Blindfold",
					"tag": "blindfold",
					"only_tag": "blindfold only"},
				"patch": {
					"display": "Eye patch",
					"tag": "eye patch",
					"only_tag": "eye patch only"},
				"glasses": {
					"display": "Glasses",
					"tag": "glasses",
					"only_tag": "glasses only"},
				"goggles": {
					"display": "Goggles",
					"tag": "goggles",
					"only_tag": "googles only"},
				"monocle": {
					"display": "Monocle",
					"tag": "monocle",
					"only_tag": "monocle only"},
				"shutter_shades": {
					"display": "Shutter shades",
					"tag": "shutter shades"},
				"sunglasses": {
					"display": "Sunglasses",
					"tag": "sunglasses",
					"only_tag": "sunglasses only"},
				"visor": {
					"display": "Visor",
					"tag": "visor",
					"only_tag": "visor only"}}},
	"footwear": {
		"display": "Footwear",
		"tag": "footwear",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"only_tag": "footwear only",
		"tooltip": "A clothing item typically worn on the feet",
		"entries": {
			"boots": {
				"display": "Boots",
				"tag": "boots",
				"only_tag": "boots only"},
			"crocs": {
				"display": "Crocs",
				"tag": "crocs"},
			"fishnet_footwear": {
				"display": "Fishnet footwear",
				"tag": "fishnet footwear"},
			"foot_wraps": {
				"display": "Foot wraps",
				"tag": "foot wraps"},
			"high_heels": {
				"display": "High heels",
				"tag": "high heels",
				"only_tag": "high heels only"},
			"mary_janes": {
				"display": "Mary janes",
				"tag": "mary janes"},
			"sandals": {
				"display": "Sandals",
				"tag": "sandals",
				"only_tag": "sandals only"},
			"slippers": {
				"display": "Slippers",
				"tag": "slippers",
				"only_tag": "slippers only"},
			"sneakers": {
				"display": "Sneakers",
				"tag": "sneakers",
				"only_tag": "sneakers only"},
			"socks": {
				"display": "Socks",
				"tag": "socks",
				"only_tag": "socks only"}}},
	"handwear": {
		"display": "Handwear",
		"tag": "handwear",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"only_tag": "handwear only",
		"tooltip": "Clothing that is designed to be worn on hands",
		"entries": {
			"boxing_gloves": {
				"display": "Boxing gloves",
				"tag": "boxing gloves",
				"only_tag": "boxing gloves only"},
			"fishnet_handwear": {
				"display": "Fishnet handwear",
				"tag": "fishnet handwear"},
			"gloves": {
				"display": "Gloves",
				"tag": "gloves",
				"only_tag": "gloves only"},
			"mittens": {
				"display": "Mittens",
				"tag": "mittens",
				"only_tag": "mittens only"},
			"oven_mitts": {
				"display": "Oven mitts",
				"tag": "oven mitts",
				"only_tag": "oven mitts only"}}},
	"headwear": {
		"display": "Headwear",
		"tag": "headwear",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"only_tag": "headwear only",
		"tooltip": "Articles of clothing worn on the head.",
		"entries": {
			"hat": {
				"display": "Hat",
				"tag": "hat",
				"only_tag": "hat only"},
			"hat_with_feather": {
				"display": "Hat feather",
				"tag": "hat feather"},
			"headkerchief": {
				"display": "Headkerchief",
				"tag": "headkerchief",
				"only_tag": "headkerchief only"},
			"headscarf": {
				"display": "Headscarf",
				"tag": "headscarf",
				"only_tag": "headscarf only"},
			"hood": {
				"display": "Hood",
				"tag": "hood",
				"only_tag": "hood only"}}},
	"headgear": {
		"display": "Headgear",
		"tag": "headgear",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"only_tag": "headgear only",
		"tooltip": "An article of non-clothing headpiece designed to be worn on the head",
		"entries": {
			"crown": {
				"display": "Crown",
				"tag": "crown",
				"only_tag": "crown only"},
			"headset": {
				"display": "Headset",
				"tag": "headset",
				"only_tag": "headset only",
				"tooltip": "HGeadphones with an attached microphone, a visual device, or a both"},
			"headphones": {
				"display": "Headphones",
				"tag": "headphones",
				"only_tag": "headphones only",
				"tooltip": "A pair of small loudspeakers held close to someone's ears"},
			"helmet": {
				"display": "Helmet",
				"tag": "helmet",
				"only_tag": "helmet only"}}},
	"jewelry": {
		"display": "Jewelry",
		"tag": "jewelry",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"only_tag": "jewelry only",
		"tooltip": "Accessories usually worn as vanity objects.",
		"entries": {
			"armlet": {
				"display": "Armlet",
				"tag": "armlet",
				"only_tag": "armlet only"},
			"anklet": {
				"display": "Anklet",
				"tag": "anklet",
				"only_tag": "anklet only"},
			"bangle": {
				"display": "Bangle",
				"tag": "bangle",
				"tooltip": "A rigid bracelet or anklet.",
				"only_tag": "bangle only"},
			"bracelet": {
				"display": "Bracelet",
				"tag": "bracelet",
				"only_tag": "bracelet only"},
			"brooch": {
				"display": "Brooch",
				"tag": "brooch",
				"only_tag": "brooch only"},
			"circlet": {
				"display": "Circlet",
				"tag": "circlet",
				"only_tag": "circlet only"},
			"medallion": {
				"display": "Medallion",
				"tag": "medallion",
				"only_tag": "medallion only"},
			"necklace": {
				"display": "Necklace",
				"tag": "necklace",
				"only_tag": "necklace only"},
			"pendant": {
				"display": "Pendant",
				"tag": "pendant",
				"only_tag": "pendant only"},
			"ring": {
				"display": "Ring",
				"tag": "ring (jewelry)",
				"only_tag": "ring only"},
			"torc": {
				"display": "Torc",
				"tag": "torc",
				"tooltip": "A large, single-piece, rigid or stiff neck ring in metal\nThe great majority are open at the front"},
			"usekh": {
				"display": "Usekh",
				"tag": "usekh",
				"tooltip": "A type of broad collar or necklace often depicted worn by egyptian gods."},
			"pectoral": {
				"display": "Egyptian Pectoral",
				"tag": "pectoral (jewelry)",
				"tooltip": "Egyptian jewelry worn upon the neck or chest.\nUnlike the usekh it doesn't cover fully the shoulders."},
			"tribal_jewelry": {
				"display": "Tribal",
				"tag": "tribal jewelry"}}},
	"legwear": {
		"display": "Legwear",
		"tag": "legwear",
		"only_tag": "legwear only",
		"tooltip": "Garments worn on legs",
		"entries": {
			"fishnet_legwear": {
				"display": "Fishnet",
				"tag": "fishnet legwear"},
			"knee_highs": {
				"display": "Knee Highs",
				"tag": "knee highs"},
			"leggings": {
				"display": "Leggings",
				"tag": "leggings",
				"only_tag": "leggings only"},
			"leg_warmers": {
				"display": "Leg Warmers",
				"tag": "leg warmers",
				"only_tag": "leg warmers only"},
			"leg_wraps": {
				"display": "Leg Wraps",
				"tag": "leg wraps"},
			"pantyhose": {
				"display": "Pantyhose",
				"tag": "pantyhose",
				"only_tag": "pantyhose only"},
			"stockings": {
				"display": "Stockings",
				"tag": "stockings",
				"only_tag": "stockings only"},
			"tights": {
				"display": "Tights",
				"tag": "tights",
				"only_tag": "tights only"},
			"thigh_highs": {
				"display": "Thigh Highs",
				"tag": "thigh highs",
				"only_tag": "thigh highs only"}}},
	"tail_acc": {
		"display": "Tail Accessory",
		"tag": "tail accessory",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"only_tag": "accessories only",
		"tooltip": "Decorative accessories placed on the tail",
		"entries": {
			"bag": {
				"display": "Tail bag",
				"tag": "tail bag"},
			"band": {
				"display": "Tailband",
				"tag": "tailband"},
			"bell": {
				"display": "Tail bell",
				"tag": "tail bell"},
			"belt": {
				"display": "Tail belt",
				"tag": "tail belt"},
			"collar": {
				"display": "Tail collar",
				"tag": "tail collar"},
			"garter": {
				"display": "Tail garter",
				"tag": "tail garter"},
			"ornament": {
				"display": "Tail ornament",
				"tag": "tail ornament"},
			"ribbon": {
				"display": "Tail ribbon",
				"tag": "tail ribbon"}}},
	"tail_jewelry": {
		"display": "Tail Jewelry",
		"tag": "tail jewelry",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"only_tag": "jewelry only",
		"tooltip": "Jewelry that is placed on the tail",
		"entries": {
			"bangle": {
				"display": "Tail Bangle",
				"tag": "tail bangle",
				"tooltip": "A rigid ring worn on the tail."},
			"bracelet": {
				"display": "Tail Bracelet",
				"tag": "tail bracelet"},
			"ring": {
				"display": "Tail Ring",
				"tag": "tail ring"},
			"ring_piercing": {
				"display": "Tail Ring Piercing",
				"tag": "tail ring (piercing)"}}},
	"tail_wear": {
		"display": "Tail Clothing",
		"tag": "tail clothing",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"tooltip": "Clothing designed to be worn on the tail",
		"entries": {
			"fishnet": {
				"display": "Fishnet Tailwear",
				"tag": "fishnet tailwear"},
			"sleeve": {
				"display": "Tail sleeve",
				"tag": "tail sleeve"},
			"stocking": {
				"display": "Tail stocking",
				"tag": "tail stocking"},
			"warmer": {
				"display": "Tail warmer",
				"tag": "tail warmer"}}},
	"topwear": {
		"display": "Topwear",
		"tag": "topwear",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"only_tag": "topwear only",
		"tooltip": "A garment that covers the upper body",
		"entries": {
			"coat": {
				"display": "Coat",
				"tag": "coat",
				"only_tag": "coat only"},
			"jacket": {
				"display": "Jacket",
				"tag": "jacket",
				"only_tag": "jacket only"},
			"shirt": {
				"display": "Shirt",
				"tag": "shirt",
				"only_tag": "shirt only"},
			"sweater": {
				"display": "Sweater",
				"tag": "sweater",
				"only tag": "sweater only"},
			"vest": {
				"display": "Vest",
				"tag": "vest",
				"only_tag": "vest only"}}},
	"underwear": {
		"display": "Underwear",
		"tag": "underwear",
		"include_standalone": StandaloneMode.ONLY_UNIQUE,
		"only_tag": "underwear only",
		"tooltip": "Clothing designed to be worn underneath other clothing",
		"entries": {
			"boxer_briefs": {
				"display": "Boxer briefs",
				"tag": "boxer briefs",
				"only_tag": "boxer briefs only"},
			"boxers": {
				"display": "Boxers",
				"tag": "boxers (clothing)",
				"only_tag": "boxers only"},
			"boy_shorts": {
				"display": "Boy shorts",
				"tag": "boy shorts"},
			"bra": {
				"display": "Bra",
				"tag": "bra",
				"only_tag": "bra only"},
			"briefs": {
				"display": "Briefs",
				"tag": "briefs",
				"only_tag": "briefs only"},
			"jockstrap": {
				"display": "Jockstrap",
				"tag": "jockstrap",
				"only_tag": "jockstrap only"},
			"lingerie": {
				"display": "Lingerie",
				"tag": "lingerie",
				"only_tag": "lingerie only"},
			"panties": {
				"display": "Panties",
				"tag": "panties",
				"only_tag": "panties only"},
			"thong": {
				"display": "Thong",
				"tag": "thong",
				"only_tag": "thong_only"}}}
}


static var _importer_regex: RegEx


static func _static_init() -> void:
	_importer_regex = RegEx.new()
	_importer_regex.compile("^(?J)(?:(?<op><=|>=|==|!=|[<>=!])\\s*(?<num>-?\\d+(?:\\.\\d+)?)|(?<num>-?\\d+(?:\\.\\d+)?)\\s*(?<op><=|>=|==|!=|[<>=!]))$")


static func _property_mode_to_str(mode: PropertyMode) -> String:
	match mode:
		PropertyMode.DROPDOWN:
			return "dropdown"
		PropertyMode.CHECK:
			return "checkbox"
		PropertyMode.RANGE:
			return "range"
		PropertyMode.COLORS:
			return "color"
		PropertyMode.MULTI_SELECT:
			return "multi_choice"
		_:
			return ""


static func _str_range_to_data(text: String) -> Dictionary:
	if text.is_empty():
		return {}
	
	var reg_result: RegExMatch = _importer_regex.search(text)
	if reg_result == null:
		return {}
	
	var op_str: String = ""
	var num_str: String = ""
	var inverted_op: bool = false
	
	var op_val: int = OP_EQUAL
	
	if reg_result.get_string(1).is_empty():
		num_str = reg_result.get_string(3)
		op_str = reg_result.get_string(4)
		inverted_op = true
	else:
		op_str = reg_result.get_string(1)
		num_str = reg_result.get_string(2)
	
	match op_str:
		"=", "==":
			op_val = OP_EQUAL
		"!", "!=":
			op_val = OP_NOT_EQUAL
		"<":
			if inverted_op: # 10< -> >10
				op_val = OP_GREATER
			else:
				op_val = OP_LESS
		">":
			if inverted_op: # 10> -> <10
				op_val = OP_LESS
			else:
				op_val = OP_GREATER
		"<=":
			if inverted_op: # 10<= -> >=10
				op_val = OP_GREATER_EQUAL
			else: # <=10
				op_val = OP_LESS_EQUAL
		">=":
			if inverted_op: # 10 >= -> <= 10
				op_val = OP_LESS_EQUAL
			else: # >= 10
				op_val = OP_GREATER_EQUAL
	
	var data: Dictionary = {
		"integer": int(num_str.to_float()),
		"operator": op_val}
	
	return data


static func _str_to_property_mode(text: String) -> int:
	var low: String = text.strip_edges().to_lower()
	match low:
		"dropdown":
			return PropertyMode.DROPDOWN
		"checkbox":
			return PropertyMode.CHECK
		"range":
			return PropertyMode.RANGE
		"color":
			return PropertyMode.COLORS
		"multi_choice", "multi-choice":
			return PropertyMode.MULTI_SELECT
		_:
			return -1


static func _standalone_to_str(stand: StandaloneMode) -> String:
	match stand:
		StandaloneMode.NEVER:
			return "never"
		StandaloneMode.ONLY_UNIQUE:
			return "unique"
		StandaloneMode.ALWAYS:
			return "always"
		_:
			return "never"


static func _str_to_standalone(stand_str: String) -> int:
	var txt: String = stand_str.strip_edges().to_lower()
	match txt:
		"never":
			return StandaloneMode.NEVER
		"unique":
			return StandaloneMode.ONLY_UNIQUE
		"always":
			return StandaloneMode.ALWAYS
		_:
			return StandaloneMode.NEVER


static func _operator_to_str(operator: int) -> String:
	match operator:
		OP_EQUAL: return "=="
		OP_NOT_EQUAL: return "!="
		OP_LESS: return "<"
		OP_LESS_EQUAL: return "<="
		OP_GREATER: return ">"
		OP_GREATER_EQUAL: return ">="
		_: return "=="


static func get_clothing_entries() -> Dictionary[String, Dictionary]:
	var path: String = ProjectSettings.globalize_path(CLOTH_EXPORT_PATH)
	if FileAccess.file_exists(path):
		var file: String = FileAccess.get_file_as_string(path)
		if not file.is_empty():
			var data: Variant = JSON.parse_string(file)
			if typeof(data) == TYPE_DICTIONARY:
				for entry_id in data:
					var entry_data: Dictionary = data[entry_id]
					if entry_data.has("include_standalone"):
						var std_int: int = _str_to_standalone(entry_data["include_standalone"])
						entry_data["include_standalone"] = std_int
				var dict: Dictionary[String, Dictionary] = {}
				dict.assign(data)
				return dict
	
	return CLOTHING_ENTRIES


static func clothing_json_exists() -> bool:
	var path: String = ProjectSettings.globalize_path(CLOTH_EXPORT_PATH)
	return FileAccess.file_exists(path)


static func body_json_exists() -> bool:
	var path: String = ProjectSettings.globalize_path(EXPORT_PATH)
	return FileAccess.file_exists(path)


static func get_body_entries() -> Dictionary[String, Dictionary]:
	var path: String = ProjectSettings.globalize_path(EXPORT_PATH)
	if FileAccess.file_exists(path):
		var file: String = FileAccess.get_file_as_string(path)
		if not file.is_empty():
			var data: Variant = JSON.parse_string(file)
			if typeof(data) == TYPE_DICTIONARY:
				for entry_id in data:
					var entry_data: Dictionary = data[entry_id]
					var props: Dictionary = entry_data.get("properties", DictUtils.EMPTY)
					
					if entry_data.has("include_standalone"):
						var std_int: int = _str_to_standalone(entry_data["include_standalone"])
						entry_data["include_standalone"] = std_int
					for property_id in props:
						var prop_dict: Dictionary = props[property_id]
						var mode_string: String = prop_dict.get("mode", "")
						var mode: int = _str_to_property_mode(mode_string)
						prop_dict["mode"] = mode
						
						if prop_dict.has("enabled_when") and prop_dict["enabled_when"] is Dictionary and prop_dict["enabled_when"].has("is"):
							var is_data: Variant = prop_dict["enabled_when"]["is"]
							if is_data is String:
								var op_data: Dictionary = _str_range_to_data(is_data.strip_edges())
								if not op_data.is_empty():
									prop_dict["enabled_when"]["is"] = op_data["integer"]
									prop_dict["enabled_when"]["operator"] = op_data["operator"]
				
				var dict: Dictionary[String, Dictionary]
				dict.assign(data)
				return dict
	
	return BODY_ENTRIES


static func export_clothing_entries() -> void:
	var convert_dict: Dictionary = CLOTHING_ENTRIES.duplicate(true)
	for entry_id in convert_dict:
		var dict: Dictionary = convert_dict[entry_id]
		
		if dict.has("include_standalone"):
			var std_str: String = _standalone_to_str(dict["include_standalone"])
			dict["include_standalone"] = std_str
		
	var path: String = ProjectSettings.globalize_path(CLOTH_EXPORT_PATH)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(convert_dict, "\t"))
		file.close()
	else:
		var err_str: String = error_string(FileAccess.get_open_error())
		push_error("Couldn't export to '%s'. Error: %s" % [path, err_str])


static func export_body_entries() -> void:
	var convert_dict: Dictionary = BODY_ENTRIES.duplicate(true)
	for entry_id in convert_dict:
		var dict: Dictionary = convert_dict[entry_id]
		var props: Dictionary = dict.get("properties", DictUtils.EMPTY)
		
		if dict.has("include_standalone"):
			var std_str: String = _standalone_to_str(dict["include_standalone"])
			dict["include_standalone"] = std_str
		
		for property_id in props:
			var prop_dict: Dictionary = props[property_id]
			var mode: int = prop_dict.get("mode", -1)
			if -1 < mode:
				prop_dict["mode"] = _property_mode_to_str(mode)
			if prop_dict.get("enabled_when", DictUtils.EMPTY).has("operator"):
				var target: Dictionary = prop_dict["enabled_when"]
				var op_string: String = _operator_to_str(target["operator"])
				var math_str: String = op_string + str(target["is"])
				target["is"] = math_str
				target.erase("operator")
	
	var path: String = ProjectSettings.globalize_path(EXPORT_PATH)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(convert_dict, "\t"))
		file.close()
	else:
		var err_str: String = error_string(FileAccess.get_open_error())
		push_error("Couldn't export to '%s'. Error: %s" % [path, err_str])


static func open_clothing_entries() -> bool:
	if not clothing_json_exists():
		return false
	
	var path: String = ProjectSettings.globalize_path(CLOTH_EXPORT_PATH)
	var err: int = OS.shell_open(path)
	if err != OK:
		push_error("Failed to open file: '%s'. Error: %s" % [path, error_string(err)])
	return err == OK


static func open_body_entries() -> bool:
	if not body_json_exists():
		return false
	
	var path: String = ProjectSettings.globalize_path(EXPORT_PATH)
	var err: int = OS.shell_open(path)
	if err != OK:
		push_error("Failed to open file: '%s'. Error: %s" % [path, error_string(err)])
	return err == OK


static func convert_properties(characters: Dictionary) -> Dictionary:
	const BODY_TYPES: Array[Dictionary] = [
		{
			"name": "Height",
			"tag": "height",
			"include_standalone": false,
			"use_colors": false,
			"properties": [
				{
					"id": "height",
					"name": "Height",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Micro,Short,Average,Tall,Macro",
					"tags": ["micro", "short", "", "tall", "macro"],
					"value": 2
				},
				{
					"id": "dwarfism",
					"name": "Dwarfism",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Has dwarfism",
					"tags": ["", "dwarfism"],
					"tooltip": ["Very short, but visibly adult characters."]
				}
			]
		},
		{
			"name": "Weight",
			"tag": "body_fat",
			"include_standalone": false,
			"use_colors": false,
			"properties": [
				{
					"id": "fat_amount",
					"name": "Fat Amount",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Skinny,Average,Chubby,Overweight,Obese,Morbidly Obese,Blob",
					"tags": ["skinny", "", "slightly chubby", "overweight", "obese", "morbidly obese", "blobby"],
					"value": 1
				}
			]
		},
		{
			"name": "Fur",
			"tag": "fur",
			"include_standalone": true,
			"properties": [{
				"id": "length",
				"name": "Length",
				"mode": TreeItem.CELL_MODE_RANGE,
				"text": "Short fur,Average length,Long fur",
				"tags": ["short fur", "", "long fur"],
				"value": 1
				},
				{
					"id": "markings",
					"name": "Markings",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Has markings",
					"tags": ["", "fur markings"],
					"tooltip": ["Fur markings"]
				}
			]},
		{
			"name": "Scales",
			"tag": "scales",
			"include_standalone": true,
			"properties": [
				{
					"id": "markings",
					"name": "Markings",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Has markings",
					"tags": ["", "scale markings"],
					"tooltip": ["Scale markings"]
				}
			]},
		{
			"name": "Feathers",
			"tag": "feathers",
			"include_standalone": true,
			"properties": [
				{
					"id": "markings",
					"name": "Markings",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Has markings",
					"tags": ["", "feather markings"],
					"tooltip": ["Feather markings"]
				}
			]},
		{
			"name": "Wool",
			"tag": "wool",
			"include_standalone": true},
		{
			"name": "Skin",
			"tag": "skin",
			"include_standalone": false},
		{
			"name": "Exoskeleton",
			"tag": "exoskeleton",
			"include_standalone": true,
			"tooltip": "External skeletons that supports and protect the creature.",
			"properties": [
				{
					"id": "markings",
					"name": "Markings",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Has markings",
					"tags": ["", "exoskeleton markings"],
					"tooltip": ["Exoskeleton markings"]
				}
			]},
		{
			"name": "Anus",
			"tag": "anus",
			"include_standalone": true,
			"use_checkboxes": [16],
			"properties": [
				{
					"id": "size",
					"name": "Size",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Small,Average,Big,Huge,Hyper",
					"tags": ["small anus", "", "big anus", "huge anus", "hyper anus"],
					"value": 1
				},{
					"id": "correct",
					"name": "Anatomically correct",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Is correct",
					"tags": ["", "anatomically correct anus"]
				},
			]},
		{
			"name": "Balls",
			"tag": "balls",
			"include_standalone": true,
			"properties": [
				{
					"id": "size",
					"name": "Size",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Small,Average,Big,Huge,Hyper",
					"tags": ["small balls", "", "big balls", "huge balls", "hyper balls"],
					"value": 1
				},
				{
					"id": "height",
					"name": "Hang",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Tight,Normal,Saggy",
					"tags": ["tight balls", "", "saggy balls"],
					"tooltip": ["How low do the balls hang."],
					"value": 1
				},
				{
					"id": "seam",
					"name": "Scrotal Raphe",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Has raphe",
					"tags": ["", "ball markings"],
					"tooltip": ["Fleshy seam or ridge of tissue running through the middle of the scrotum"]
				}
			]},
		{
			"name": "Breasts",
			"tag": "breasts",
			"include_standalone": true,
			"exclude_values": [0],
			"properties":[
				{
					"id": "size",
					"name": "Size",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Flat,Small,Average,Big,Huge,Hyper",
					"tags": ["flat chested", "small breasts", "medium breasts", "big breasts", "huge breasts", "hyper breasts"],
					"value": 2
				},
				{
					"id": "featureless",
					"name": "Featureless",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Are featureless",
					"tags": ["", "featureless breasts"],
					"tooltip": ["Breasts without nipples/areola"]
				},
				{
					"id": "heavy",
					"name": "Top Heavy",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Is Top Heavy",
					"tags": ["", "top heavy"],
					"tooltip": ["A physique where the upper body/breasts has noticeably more mass than their lower body"]
				}
			]
		},
		{
			"name": "Beak",
			"tag": "beak",
			"include_standalone": true},
		{
			"name": "Claws",
			"tag": "claws",
			"include_standalone": true,
			"use_checkboxes": [17],
			"exclude_values": [0]},
		{
			"name": "Ears",
			"tag": "ears",
			"include_standalone": false,
			"exclude_values": [0],
			"properties": [
				{
					"id": "count",
					"name": "Ear Count",
					"mode": TreeItem.CELL_MODE_RANGE,
					"formats": {"not_applicable": "", "zero": "earless", "singular": "1 ear", "plural": "{0} ears", "multi_tag": "multi ear", "multi_tag_count": 3},
					"exceptions": [2],
					"range": [-1, 20],
					"value": 2,
					"tooltip": ["How many ears the character has", "Set to -1 for N/A"]
				},
				{
					"id": "size",
					"name": "Size",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Small,Average,Big,Huge,Hyper",
					"tags": ["small ears", "", "big ears", "huge ears", "hyper ears"],
					"value": 1,
					"tooltip": ["How BIG in general scale the ears are"]
				},
				{
					"id": "length",
					"name": "Length",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Short,Average,Long",
					"tags": ["short ears", "", "long ears"],
					"value": 1,
					"tooltip": ["How long the ears are"]
				},
				{
					"id": "pierced",
					"name": "Piercings",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Has piercings",
					"tags": ["", "ear piercing"]
				},
				{
					"id": "colors",
					"name": "Inner colors",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Monotone,Two Tones,Multicolored,N/A",
					"tags": ["monotone inner ear", "two tone inner ear", "multicolored inner ear", ""],
					"value": 0
				}
			]
		},
		{
			"name": "Eyes",
			"tag": "eyes",
			"include_standalone": false,
			"exclude_values": [0],
			"properties": [
				{
					"id": "count",
					"name": "Eye count",
					"mode": TreeItem.CELL_MODE_RANGE,
					"formats": {"not_applicable": "", "zero": "eyeless", "singular": "1 eye", "plural": "{0} eyes", "multi_tag": "multi eye", "multi_tag_count": 3},
					"exceptions": [2],
					"range": [-1, 20],
					"value": 2,
					"tooltip": ["How many eyes the character has", "Set to -1 for N/A"]
				},
				{
					"id": "shape",
					"name": "Eye Shape",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Regular|N/A,Beady,Dot,Heart,Ringed,Spiral,Star,X Shaped",
					"tags": ["", "beady eyes", "dot eyes", "heart eyes", "ringed eyes", "spiral eyes", "star eyes", "x eyes"],
					"value": 0,
					"tooltip": ["When the entire eye or the whole iris shape is different."]
				},
				{
					"id": "pupils",
					"name": "Pupils",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "No pupils,Regular|N/A,Slit,Horizontal,Heart,Star,Square,Spiral,Symbol-Shaped,X Shaped",
					"tags": ["no pupils", "", "slit pupils", "horizontal pupils", "heart pupils", "square pupils", "spiral pupils", "symbol-shaped pupils", "x pupils"],
					"value": 1,
					"tooltip": ["The, usually black, circle at the center of the iris."]
				},
				{
					"id": "hetero",
					"name": "Heterochromia",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Has Heterochromia",
					"tags": ["", "heterochromia"],
					"tooltip": ["When a character's two entirely different colored eyes."]
				},
				{
					"id": "sclera",
					"name": "Sclera",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Black,Blue,Brown,Cyan,Green,Grey,Orange,Pink,Purple,Red,White,Yellow",
					"tags": ["black sclera", "blue sclera", "brown sclera", "cyan sclera", "green sclera", "grey sclera", "orange sclera", "pink sclera", "purple sclera", "red sclera", "", "yellow sclera"],
					"value": 10,
					"tooltip": ["The outer area of the eye (around the iris)."]
				}
			]},
		{
			"name": "Feet",
			"tag": "feet",
			"include_standalone": true,
			"color_overrides": {
				"type": {
					"paws": "%s paws",
					"hooves": "%s hooves"}},
			"properties": [
				{
					"id": "toe_count",
					"name": "Toes (per feet)",
					"mode": TreeItem.CELL_MODE_RANGE,
					"formats": {"not_applicable": "", "zero": "featureless feet", "singular": "1 toe", "plural": "{0} toes", "multi_tag": "", "multi_tag_count": 100},
					"range": [-1, 10],
					"value": 5,
					"tooltip": ["How many toes are in each hand", "Set to -1 for N/A"]
				},
				{
					"id": "type",
					"name": "Type",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Plantigrade,Digitigrade,Unguligrade,Hooved Plantigrade,Featureless",
					"tags": ["plantigrade", "digitigrade", "unguligrade", "hooved plantigrade", "featureless feet"],
					"value": 1
				},
				{
					"id": "shape",
					"name": "Shape",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "N/A,Featureless,Hooves,Humanoid,Paws,Talons",
					"tags": ["", "featureless feet", "hooves", "humanoid feet", "paws", "talons"],
					"value": 4
				},
				{
					"id": "webbed",
					"name": "Webbed",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Are webbed",
					"tags": ["", "webbed feet"]
				}
			]},
		{
			"name": "Frill",
			"tag": "frill (anatomy)",
			"include_standalone": true,
			"use_checkboxes": [13],
			"tooltip": "Membranous or bony structure found around the neck or head of some animals"
		},
		{
			"name": "Hair",
			"tag": "hair",
			"include_standalone": true,
			"properties":[
				{
					"id": "length",
					"name": "Length",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Short (Above neck),Long (Below neck),N/A",
					"tags": ["short hair", "long hair"]
				}
			]},
		{
			"name": "Hands",
			"tag": "hands",
			"include_standalone": false,
			"properties": [
				{
					"id": "finger_count",
					"name": "Finger count (Per hand)",
					"mode": TreeItem.CELL_MODE_RANGE,
					"formats": {"not_applicable": "", "zero": "featureless hands", "singular": "1 finger", "plural": "{0} fingers", "multi_tag": "", "multi_tag_count": 100},
					"range": [-1, 10],
					"value": 5,
					"tooltip": ["How many fingers are in each hand", "Set to -1 for N/A"]
				},
				{
					"id": "nail_type",
					"name": "Finger nails",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Nails,Claws,Hoofs,N/A",
					"tags": ["fingernails", "finger claws", "hooved fingers", ""],
					"value": 1
				},
				{
					"id": "type",
					"name": "Hand Shape",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Regular,Handpaw,Talon",
					"tags": ["", "handpaw", "talon hands"]
				},
				{
					"id": "webbed",
					"name": "Webbed Hands",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Are webbed",
					"tags": ["", "webbed hands"]
				}
			]},
		{
			"name": "Hips",
			"tag": "hips",
			"include_standalone": false,
			"use_colors": false,
			"properties": [
				{
					"id": "width",
					"name": "Width",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Narrow,Average,Wide,Huge,Hyper",
					"tags": ["narrow hips", "", "wide hips", "huge hips", "hyper hips"],
					"value": 1
				},
				{
					"id": "heavy",
					"name": "Bottom Heavy",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Is Bottom Heavy",
					"tags": ["", "bottom heavy"],
					"tooltip": ["If the character's lower half is\nnotably larger than their upper body."]
				}
			]
		},
		{
			"name": "Horns",
			"tag": "horn",
			"include_standalone": true,
			"use_checkboxes": [5],
			"tooltip": "A long and sometimes thick pointed projection of the skin",
			"properties": [
				{
					"id": "count",
					"name": "Horn count",
					"mode": TreeItem.CELL_MODE_RANGE,
					"formats": {"not_applicable": "", "zero": "", "singular": "1 horn", "plural": "{0} horns", "multi_tag": "multi horn", "multi_tag_count": 3},
					"exceptions": [2],
					"range": [-1, 20],
					"value": 2,
					"tooltip": ["How many horns the character has", "Set to -1 or 0 for N/A"]
				},
				{
					"id": "shape",
					"name": "Shape",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Straight horn,Curved horn,Forked horn,Spiral horn,N/A",
					"tags": ["straight horn", "curved horn", "forked horn", "spiral horn", ""],
					"value": 0
				},
				{
					"id": "texture",
					"name": "Texture",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "N/A,Ridged,Smooth",
					"tags": ["", "ridged horn", "smooth horn"],
					"value": 0
				},
				{
					"id": "length",
					"name": "Length",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Short horn,Long horn,N/A",
					"tags": ["short horn", "long horn", ""],
					"value": 1
				}
				
			]},
		{
			"name": "Knot",
			"tag": "knot",
			"include_standalone": true,
			"properties": [
				{
					"id": "size",
					"name": "Knot size",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Small,Regular,Big,Huge,Hyper",
					"tags": ["small knot", "", "big knot", "huge knot", "hyper knot"],
					"value": 1
				},{
					"id": "multi",
					"name": "Multi knot",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Has multiple",
					"tags": ["", "multi knot"]
				},{
					"id": "vein",
					"name": "Veiny",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Is veiny",
					"tags": ["", "veiny knot"]
				},
			]
		},
		{
			"name": "Marks",
			"tag": "markings",
			"include_standalone": true,
			"use_checkboxes": [3, 10],
			"tooltip": "A unique, often non-repeating, shape.",
			"properties": [
				{
					"id": "glowing",
					"name": "Glowing",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Glows",
					"tags": ["", "glowing markings"]
				}
			]
		},
		{
			"name": "Nipples",
			"tag": "nipples",
			"include_standalone": true,
			"exclude_values": [0],
			"use_checkboxes": [11, 12],
			"properties": [
				{
					"id": "size",
					"name": "Nipple Size",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Small,Average,Big,Huge,Hyper",
					"tags": ["small nipples", "", "big nipples", "huge nipples", "hyper nipples"],
					"value": 1
				},{
					"id": "areola_size",
					"name": "Areola Size",
					"mode":TreeItem.CELL_MODE_RANGE,
					"text": "Small,Average,Big,Huge,Hyper",
					"tags": ["small areola", "", "big areola", "huge areola", "hyper areola"],
					"value": 1
				},
				{
					"id": "areola_shape",
					"name": "Areola Shape",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Round,Heart,Star",
					"tags": ["", "heart areola", "star areola"]
				},
				{
					"id": "count",
					"name": "Nipple count",
					"mode": TreeItem.CELL_MODE_RANGE,
					"formats": {"not_applicable": "", "zero": "featureless breasts", "singular": "1 nipple", "plural": "{0} nipples", "multi_tag": "multi nipple", "multi_tag_count": 3},
					"exceptions": [2],
					"range": [-1, 20],
					"value": 2,
					"tooltip": ["How many nipples the character has", "Set to -1 for N/A"]
				},
				{
					"id": "height",
					"name": "Height",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Inverted,Average,Erect",
					"tags": ["inverted nipples", "", "erect nipples"],
					"value": 1,
					"tooltip": [
						"How far apart the nipple reaches from the breast",
						"Inverted: When the nipple is retracted into the breast.\nErect: When the nipple is pointing outwards and is longer than normal for the character."]
				},
				{
					"id": "dip",
					"name": "Dip",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Has dip",
					"tags": ["", "nipple dip"],
					"tooltip": ["When the nipples have a gentle indentation or slit in them."]
				},
			]
		},
		{
			"name": "Paws",
			"tag": "paws",
			"include_standalone": true,
			"exclude_values": [0]},
		{
			"name": "Pawpads",
			"tag": "pawpads",
			"include_standalone": true,
			"exclude_values": [0]},
		{
			"name": "Patterns",
			"tag": "markings",
			"include_standalone": true,
			"use_checkboxes": [2, 10],
			"tooltip": "Marks or shapes on the body, often repeating.",
			"properties": [
				{
					"id": "glowing",
					"name": "Glowing",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Glows",
					"tags": ["", "glowing markings"]
				}
			]
		},
		{
			"name": "Penis",
			"tag": "penis",
			"include_standalone": true,
			"use_checkboxes": [14, 15],
			"properties": [
				{
					"id": "count",
					"name": "Count",
					"mode": TreeItem.CELL_MODE_RANGE,
					"formats": {"not_applicable": "", "zero": "", "singular": "", "plural": "{0} penises", "multi_tag": "multi penis", "multi_tag_count": 2},
					"exceptions": [0, 1],
					"range": [0, 20],
					"value": 1,
					"tooltip": ["How many penises the character has", "Set to 0 for N/A"]
				},
				{
					"id": "type",
					"name": "Type",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Animal,Prehensile,Humanoid,Hybrid,Mechanical,Unusual,N/A",
					"tags": ["animal penis", "prehensile penis", "humanoid penis", "hybrid penis", "mechanical penis", "unusual penis", ""]
				},
				{
					"id": "size",
					"name": "Size",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Micro,Small,Average,Big,Huge,Hyper",
					"tags": ["micropenis", "small penis", "", "big penis", "huge penis", "hyper penis"],
					"value": 2,
					"tooltip": ["General size of the penis"]
				},
				{
					"id": "length",
					"name": "Length",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Short,Average,Long",
					"tags": ["short penis", "", "long penis"],
					"value": 1,
				},
				{
					"id": "girth",
					"name": "Girth",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Thin,Average,Thick",
					"tags": ["thin penis", "", "thick penis"],
					"value": 1,
					"tooltip": ["When the penis has a big diameter or circumference in relation the length."]
				},
				{
					"id": "is_erect",
					"name": "Erection",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Flaccid (Visible),Half-erect,Erect",
					"tags": ["flaccid", "half-erect", "erection"],
					"value": 2
				},
				{
					"id": "correct",
					"name": "Anatomically correct",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Is correct",
					"tags": ["", "anatomically correct penis"]
				},
				{
					"id": "pierced",
					"name": "Pierced",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Is pierced",
					"tags": ["", "penis piercing "]
				},
			]
		},
		{
			"name": "Pussy",
			"tag": "vulva",
			"include_standalone": true,
			"exclude_values": [0],
			"properties": [
				{
					"id": "type",
					"name": "Type",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Animal,Humanoid,Hybrid,Mechanical,Unusual,N/A",
					"tags": ["animal vulva", "humanoid vulva", "hybrid vulva", "mechanical vulva", "unusual vulva", ""],
					"value": 1
				},
				{
					"id": "size",
					"name": "Size",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Small,Average,Big,Hyper",
					"tags": ["small vulva", "", "big vulva", "hyper vulva"],
					"value": 1
				},
				{
					"id": "innie", # shape -> innie
					"name": "Innie Pussy",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Is innie",
					"tags": ["", "innie vulva"],
					"value": 0
				},
				{
					"id": "gaping",
					"name": "Gaping Pussy",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Is gaping",
					"tags": ["", "gaping vagina"]
				},
				{
					"id": "plump",
					"name": "Plump Pussy",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Is plump",
					"tags": ["", "plump labia"]
				},
				{
					"id": "correct",
					"name": "Anatomically correct",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Is correct",
					"tags": ["", "anatomically correct vulva"]
				}]
		},
		{
			"name": "Ridges",
			"tag": "ridge",
			"tooltip": "A row of blunt protrusions on the body",
			"use_checkboxes": [7],
			"include_standalone": false,
			"use_colors": false
		},
		{
			"name": "Sheath",
			"tag": "sheath",
			"include_standalone": true,
			"exclude_values": [0],
			"properties": [
				{
					"id": "size",
					"name": "Size",
					"text": "Small,Average,Big,Huge,Hyper",
					"mode": TreeItem.CELL_MODE_RANGE,
					"tags": ["small sheath", "", "big sheath", "huge sheath", "hyper sheath"],
					"value": 1
				}
			]
		},
		{
			"name": "Slit",
			"tag": "genital slit",
			"include_standalone": true,
			"exclude_values": [0],
			"properties": [
				{
					"id": "size",
					"name": "Size",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Small,Average,Big,Huge,Hyper",
					"tags": ["small genital slit", "", "big genital slit", "huge genital slit", "hyper genital slit"],
					"value": 1
				},
				{
					"id": "gaping",
					"name": "Gaping",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Is gaping",
					"tags": ["", "gaping slit"]
				},
				{
					"id": "puffy",
					"name": "Puffy",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Is puffy",
					"tags": ["", "puffy genital slit"]
				}
			]
		},
		{
			"name": "Spikes",
			"tag": "spikes (anatomy)",
			"include_standalone": true,
			"use_checkboxes": [6],
			"exclude_values": [0],
			"tooltip": "A short pointed projection of the skin. Relatively shorter than horns",
		},
		{
			"name": "Tail",
			"tag": "tail",
			"include_standalone": true,
			"properties": [
				{
					"id": "type",
					"name": "Type",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Furry,Scaly,Feathers,Fish,Snake,N/A",
					"tags": ["furry tail", "scaly tail", "tail feathers", "fish tail", "snake tail", ""],
					"value": 0
				},
				{
					"id": "size",
					"name": "Size",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Small,Average,Big,Huge,Hyper",
					"tags": ["small tail", "", "big tail", "huge tail", "hyper tail"],
					"value": 1
				},
				{
					"id": "girth",
					"name": "Width",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Line,Thin,Average,Thick",
					"tags": ["line tail", "thin tail", "", "thick tail"],
					"value": 2
				},
				{
					"id": "length",
					"name": "Length",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Short,Average,Long",
					"tags": ["short tail", "", "long tail"],
					"value": 1
				},
				{
					"id": "shape",
					"name": "Shape",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "N/A,Scut,Nub,Forked",
					"tags": ["", "scut tail", "nub tail", "forked tail"],
					"value": 0
				},
				{
					"id": "form",
					"name": "Form",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "N/A,Curved,Curled,Crooked,Erect,Wavy",
					"tags": ["", "curved tail", "curled tail", "crooked tail", "erect tail", "wavy tail"],
					"value": 0
				},
				{
					"id": "tip",
					"name": "Tail Tip",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "N/A,Tuft,Mace,Spade,Blade",
					"tags": ["", "tail tuft", "mace tail", "spade tail", "blade tail"],
					"value": 0
				},
				{
					"id": "prehensile",
					"name": "Prehensile",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Is prehensile",
					"tags": ["", "prehensile tail"],
					"tooltip": ["Tails that possess the ability to grasp, hold or otherwise control like a hand."]
				}
			]
		},
		{
			"name": "Tattoo",
			"tag": "tattoo",
			"include_standalone": true,
			"use_checkboxes": [4],
			"properties": [
				{
					"id": "glowing",
					"name": "Glowing",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Glows",
					"tags": ["", "glowing tattoo"]
				}
			]
		},
		{
			"name": "Teeth",
			"tag": "teeth",
			"include_standalone": false,
			"exclude_values": [0],
			"use_checkboxes": [8],
			"properties": [
				{
					"id": "fang_size",
					"name": "Fangs Size",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "N/A,Small,Average,Big",
					"tags": ["", "small fangs", "", "big fangs"],
					"value": 2
				},
				{
					"id": "long_fang",
					"name": "Long Fangs",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Has Long Fangs",
					"tags": ["", "long fangs"]
				}
			]
		},
		{
			"name": "Thighs",
			"tag": "thighs",
			"include_standalone": false,
			"use_checkboxes": [18],
			"properties": [
				{
					"id": "girth",
					"name": "Thickness",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Stick,Micro,Thin,Average,Thick,Huge,Hyper",
					"tags": ["stick", "micro thighs", "thin thighs", "", "thick thighs", "huge thighs", "hyper thighs"],
					"value": 3
				},
				{
					"id": "gap",
					"name": "Gap",
					"mode": TreeItem.CELL_MODE_CHECK,
					"text": "Has gap",
					"tags": ["", "thigh gap"]
				}
			]
		},
		{
			"name": "Tongue",
			"tag": "tongue",
			"include_standalone": true,
			"exclude_values": [0],
			"use_checkboxes": [9],
			"properties": [
				{
					"id": "shape",
					"name": "Shape",
					"mode": TreeItem.CELL_MODE_RANGE,
					"text": "Regular,Forked,Tapering,Segmented,Ribbed",
					"tags": ["", "forked tongue", "tapering tongue", "segmented tongue", "ribbed tongue"],
				},
			]
		},
		{
			"name": "Tuft",
			"tag": "tuft",
			"include_standalone": true,
			"exclude_values": [0]
		},
		{
			"name": "Wings",
			"tag": "wings",
			"include_standalone": true}]
	
	var origin_structured: Dictionary[String, Dictionary] = {}
	
	for bod_dict:Dictionary in BODY_TYPES:
		var properties: Dictionary[String, Dictionary]
		var bod_props: Array = bod_dict.get("properties", Arrays.EMPTY)
		for prop:Dictionary in bod_props:
			properties[prop["id"]] = prop
		origin_structured[bod_dict["tag"]] = properties
	
	var neg_id_to_val: Dictionary = get_id_to_values()
	const neg_id_to_property: Dictionary[int, String] = {
		-1 : "color",
		-2: "patterns/pattern",
		-3: "markings/shape",
		-4: "tattoo/design",
		-5: "horn/location",
		-6: "spikes/locations",
		-7: "ridges/location",
		-9: "tongue/attributes",
		-10: "markings/location",
		-11: "nipples/nipple_props",
		-12: "nipples/areola_props",
		-13: "frill/location",
		-14: "penis/texture",
		-15: "penis/traits&penis/attributes",
		-16: "anus/attributes",
		-17: "claws/location",
		-18: "thighs/attributes"}
	
	const id_changes: Dictionary[String, String] = {
		"body_fat": "weight",
		"vulva": "pussy",
		"genital slit": "genital_slit"}
	
	var property_changes: Dictionary[String, Dictionary] = {
		"height": {
			"dwarfism": "dwarf"},
		"anus": {"correct": "attribute:anatomically correct anus"},
		"balls": {"seam": "attributes:scrotal raphe"},
		"breasts": {"heavy": "attributes:top heavy"},
		"eyes": {"hetero": "chromia"},
		"feet": {"toe_count": "toes", "shape": "form"},
		"hands": {"nail_type": "nails", "type": "shape"},
		"hips": {"heavy": "bot_heavy"},
		"knot": {
			"multi": "attributes:multi knot",
			"vein": "attributes:veiny knot"},
		"markings": {"glowing": "glow"},
		"nipples": {
			"size": "nipple_size",
			"count": "nipple_count",
			"dip": "nipple_props:nipple dip"},
		"penis": {
			"is_erect": "erect",
			"correct": "attributes:anatomically correct penis",
			"pierced": "attributes:penis piercing"},
		"pussy": {
			"innie": "attributes:innie vulva",
			"gaping": "attributes:gaping vagina",
			"plump": "attributes:plump labia",
			"correct": "attributes:anatomically correct vulva"},
		"tattoo": {
			"glowing": "attributes:glowing tattoo"},
		"genital_slit": {
			"gaping": "attributes:gaping slit",
			"puffy": "attributes:puffy genital slit"}}
	
	var new_character_data: Dictionary[String, Dictionary] = {}
	
	for character_id in characters:
		var character_data: Dictionary = characters[character_id]
		var origin_properties: Dictionary = character_data.get("colors", DictUtils.EMPTY)
		var new_char_properties: Dictionary[String, Dictionary] = {}
		if characters[character_id].has("body_properties"):
			new_char_properties.assign(characters[character_id]["body_properties"])
		
		for field_id in origin_properties:
			var use_field: bool = origin_properties[field_id].get("use", false)
			if not use_field:
				continue
			var field: Dictionary = origin_properties[field_id] # Anus data
			var new_id: String = id_changes.get(field_id, field_id)
			var new_properties: Dictionary[String, Variant] = {}
			for prop_item:Dictionary in field["properties"]:
				var idx: int = prop_item["index"]
				if 0 <= idx:
					var or_prop_id: String = prop_item["id"]
					var new_prop_id: String = property_changes.get(new_id, DictUtils.EMPTY).get(or_prop_id, or_prop_id)
					if new_prop_id.contains(":"):
						var target_id: String = new_prop_id.get_slice(":", 0)
						var target_att: String = new_prop_id.get_slice(":", 1)
						if not new_properties.has(target_id):
							new_properties[target_id] = []
						new_properties[target_id].append(target_att)
						continue
					
					if not BODY_ENTRIES.has(new_id) or not BODY_ENTRIES[new_id].get("properties", DictUtils.EMPTY).has(new_prop_id):
						continue
					
					var value: Variant = prop_item["value"] # Either a float, bool or array
					var property: Dictionary = BODY_ENTRIES[new_id]["properties"][new_prop_id]
					var type: int = property["mode"]
					var val_t: int = typeof(value)
					
					match type:
						PropertyMode.DROPDOWN:
							if val_t == TYPE_INT or val_t == TYPE_FLOAT:
								# Search for the tag on the value
								var arr: Array = origin_structured.get(field_id, DictUtils.EMPTY).get(or_prop_id, DictUtils.EMPTY).get("tags", Arrays.EMPTY)
								if not arr.is_empty() and 0 <= value:
									var valid_idx: int = clampi(value, 0, arr.size() - 1)
									
									if valid_idx == int(value):
										var tag_search: String = arr[valid_idx]
										
										for option: Dictionary in property.get("options", Arrays.EMPTY):
											if option.get("tag", "") == tag_search:
												new_properties[new_prop_id] = tag_search
												break
						PropertyMode.CHECK:
							if val_t == TYPE_BOOL:
								if value:
									new_properties[new_prop_id] = true
						PropertyMode.RANGE:
							if val_t == TYPE_FLOAT or val_t == TYPE_INT:
								new_properties[new_prop_id] = int(value)
						PropertyMode.COLORS:
							if val_t == TYPE_ARRAY:
								new_properties[new_prop_id] = value
						_:
							continue
				else:
					if not neg_id_to_val.has(idx) or not neg_id_to_property.has(idx):
						continue
					
					var translation_neg: Dictionary = neg_id_to_val[idx]
					
					var paths: PackedStringArray = neg_id_to_property[idx].split("&")
					for path in paths:
						var value: Variant = prop_item["value"]
						if not path.contains("/"): # colors
							new_properties[path] = value
							continue
						
						var path_slices: PackedStringArray = path.split("/")
						var t_field: String = path_slices[0]
						var t_prop: String = path_slices[1]
						if not new_char_properties.has(t_field):
							new_char_properties[t_field] = {}
						if not new_char_properties[t_field].has(t_prop):
							new_char_properties[t_field][t_prop] = []
						
						var target: Array = new_char_properties[t_field][t_prop]
						for item in value:
							var t: String = translation_neg.get(item, item)
							target.append(t)
				
			if not new_char_properties.has(field_id):
				new_char_properties[field_id] = {}
			new_char_properties[field_id].merge(new_properties)
		
		new_character_data[character_id] = characters[character_id].duplicate(true)
		new_character_data[character_id].erase("colors")
		new_character_data[character_id]["body_properties"] = new_char_properties
	return new_character_data


static func get_id_to_values() -> Dictionary:
	const COLORS: Dictionary = {
		"black": Color(0.17, 0.17, 0.17),
		"blue": Color(0.282, 0.467, 0.741),
		"brown": Color(0.549, 0.341, 0.2),
		"green": Color(0.376, 0.714, 0.416),
		"grey": Color(0.55, 0.55, 0.55),
		"orange": Color(0.96, 0.46, 0.217),
		"pink": Color(0.969, 0.573, 0.663),
		"purple": Color(0.502, 0.365, 0.702),
		"red": Color(0.775, 0.234, 0.307),
		"tan": Color(0.946, 0.655, 0.479),
		"teal": Color(0.259, 0.877, 0.674),
		"white": Color(0.85, 0.85, 0.85),
		"yellow": Color(0.994, 0.763, 0.315)}
	
	const PATTERNS: PackedStringArray = [
		"blaze",
		"chevron",
		"circuit",
		"fingerless",
		"flame",
		"floral",
		"gloves",
		"mask",
		"muzzle",
		"ring",
		"rune",
		"socks",
		"spiral",
		"spotted",
		"stockings",
		"striped",
		"toeless",
		"tribal"]
	
	const MARKING: PackedStringArray = [
		"arrow",
		"cogweel",
		"diamond",
		"handprint",
		"heart",
		"mole",
		"moon",
		"musical note",
		"pawprint",
		"radiation symbol",
		"skull",
		"star",
		"sun",
		"tear"]
	
	const TATTOOS: PackedStringArray = [
		"anchor",
		"barcode",
		"butterfly",
		"clover",
		"dragon",
		"gender symbol",
		"heart",
		"pawprint",
		"pentagram",
		"skull",
		"star",
		"sun",
		"tramp stamp",
		"tribal",
		"womb"]
	
	const HORNS: PackedStringArray = [
		"arm",
		"back",
		"cheek",
		"chest",
		"chin",
		"ear",
		"floating",
		"forehead",
		"head",
		"jaw",
		"nose",
		"shoulder"]
	
	const SPIKES: PackedStringArray = [
		"arm",
		"back",
		"cheek",
		"chest",
		"chin",
		"ear",
		"head",
		"jaw",
		"nose",
		"shoulder"]
	
	const RIDGE: PackedStringArray = [
		"head",
		"dorsal",
		"tail"]
	
	const TONGUE_PROPS: PackedStringArray = [
		"barbed",
		"granular",
		"slippery",
		"mellow"]
	
	const PATTERN_LOCATIONS: PackedStringArray = [
		"ankle",
		"anus",
		"arm",
		"back",
		"ball",
		"belly",
		"breast",
		"butt",
		"cheek",
		"chest",
		"ear",
		"eye",
		"facial",
		"foot",
		"forehead",
		"hand",
		"hip",
		"leg",
		"neck",
		"penis",
		"sheath",
		"shoulder",
		"slit",
		"snout",
		"tail",
		"thigh",
		"vulva",
		"wing",
		"wrist",]
	
	const NIPP_PROPS: PackedStringArray = [
		"erect",
		"glistening",
		"gaping",
		"glowing",
		"inverted",
		"mottled",
		"pierced",
		"puffy"]
	
	const AREOLA_PROPS: PackedStringArray = [
		"glistening",
		"glowing",
		"mottled",
		"pierced",
		"puffy"]
	
	const FRILL_LOCATION: PackedStringArray = [
		"ear",
		"fin",
		"head",
		"neck",
		"tail"]
	
	const PENIS_PROPS: PackedStringArray = [
		"nubbed",
		"ribbed",
		"ridged",
		"scaled",
		"spiked"]
	
	var color_dict: Dictionary = {}
	var pattern_dict: Dictionary = {}
	var marking_dict: Dictionary = {}
	var tattoo_dict: Dictionary = {}
	var horn_dict: Dictionary = {}
	var spike_dict: Dictionary = {
		"chest": "chest spike",
		"abdomen": "spiked abdomen",
		"balls": "spiked balls",
		"penis": "spiked penis",
		"shell": "spiked shell",
		"tail": "spiked tail",
		"wing": "spiked wings"}
	var ridge_dict: Dictionary = {}
	var tongue_dict: Dictionary = {}
	var markings_loc: Dictionary = {
		"back of head": "occipital markings"}
	var nip: Dictionary = {}
	var are: Dictionary = {}
	var fril: Dictionary = {"back": "dorsal frill"}
	var pen: Dictionary = {"barbed": "penile spines"}
	var id_to_values: Dictionary[int, Dictionary] = {
		-1: color_dict,
		-2: pattern_dict,
		-3: marking_dict,
		-4: tattoo_dict,
		-5: horn_dict,
		-6: spike_dict,
		-7: ridge_dict,
		-8: {
			"sharp": "sharp teeth",
			"buckteeth": "buckteeth",
			"sabertooth": "sabertooth (anatomy)",
			"tusks": "tusks"},
		-9: tongue_dict,
		-10: markings_loc,
		-11: nip,
		-12: are,
		-13: fril,
		-14: pen,
		-15: {
			"hemipenes": "hemipenes",
			"knotted": "knotted penis",
			"medial ring": "medial ring",
			"mottled": "mottled penis",
			"prehensile": "prehensile penis",
			"veiny": "veiny penis",
			"pierced": "penis piercing"},
		-16: {
			"at tail base": "tail anus",
			"puffy": "puffy anus",
			"detailed": "detailed anus",
			"gaping": "gaping anus",
			"glowing": "glowing anus",
			"mottled": "mottled anus"},
		-17: {
			"toe": "toe claws",
			"finger": "finger claws",
			"heel": "heel claw"},
		-18: {
			"muscular": "muscular thighs",
			"glistening": "glistening thighs",
			"veiny": "veiny thighs",
			"toned": "toned thighs"}}
	
	for color_k in COLORS:
		color_dict[color_k] = color_k
	for pattern in PATTERNS:
		pattern_dict[pattern] = pattern + " (marking)"
	for marking in MARKING:
		marking_dict[marking] = marking + " (marking)"
	for tattoo in TATTOOS:
		tattoo_dict[tattoo] = tattoo + " tattoo"
	for horn in HORNS:
		horn_dict[horn] = horn + " horn"
	for spike in SPIKES:
		spike_dict[spike] = spike + " spikes"
	for ridge in RIDGE:
		ridge_dict[ridge] = ridge + " ridge"
	for t in TONGUE_PROPS:
		tongue_dict[t] = t + " tongue"
	for mark in PATTERN_LOCATIONS:
		markings_loc[mark] = mark + " markings"
	for n in NIPP_PROPS:
		nip[n] = n + " nipples"
	for a in AREOLA_PROPS:
		are[a] = a + " areola"
	for f in FRILL_LOCATION:
		fril[f] = f + " frill"
	for p in PENIS_PROPS:
		pen[p] = p + " penis"
	
	return id_to_values
