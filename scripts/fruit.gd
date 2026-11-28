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
