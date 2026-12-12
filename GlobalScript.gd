extends Node

var canShoot = false
var playerCanMove = true
var dead = false
var max_hp := 3

signal paddleHit(count)

var timesPaddleHit: int = 3:
	set(value):
		timesPaddleHit = value
		paddleHit.emit(value)
