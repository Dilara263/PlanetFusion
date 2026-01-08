extends Node

enum Level { EASY, HARD }
var current_difficulty = Level.EASY

var background_textures = {
	Level.EASY: "res://SpaceBackground3.png",
	Level.HARD: "res://SpaceBackground4.png"
}
