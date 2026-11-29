class_name Fruit

enum Type { APPLE, ORANGE, WATERMELON, BLUEBERRY }

enum Size { NORMAL, BIG, SMALL }

const NAMES := {
	Type.APPLE: "Pomme",
	Type.ORANGE: "Orange",
	Type.WATERMELON: "Pastèque",
	Type.BLUEBERRY: "Myrtille",
}

const SIZE_OF := {
	Type.APPLE: Size.NORMAL,
	Type.ORANGE: Size.NORMAL,
	Type.WATERMELON: Size.BIG,
	Type.BLUEBERRY: Size.SMALL,
}

const TEXTURES := {
	Type.APPLE: preload("res://assets/sprites/fruits/Apple.png"),
	Type.ORANGE: preload("res://assets/sprites/fruits/Orange.png"),
	Type.WATERMELON: preload("res://assets/sprites/fruits/Watermelon.png"),
	Type.BLUEBERRY: preload("res://assets/sprites/fruits/Blueberry.png"),
}

const DESCRIPTIONS := {
	Type.APPLE: "Te fige sur place, même en plein saut. Ton partenaire peut alors bouger, et même monter sur toi pour aller plus haut.",
	Type.ORANGE: "Figé, tu tombes et tu deviens un trampoline. Si ton partenaire te tombe dessus, il rebondit presque aussi haut que d'où il est parti.",
	Type.WATERMELON: "Tu deviens géant : lent et incapable de sauter, mais assez lourd pour activer les gros boutons.",
	Type.BLUEBERRY: "Tu deviens tout petit : plus rapide, tu sautes moins haut et tu passes dans les fentes. Attention, tu ne pèses rien sur les boutons.",
}
