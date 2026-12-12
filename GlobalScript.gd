extends Node

var canShoot = false
var playerCanMove = true
var dead = false

signal paddleHit(count)

var timesPaddleHit: int = 3:
	set(value):
		timesPaddleHit = value
		paddleHit.emit(value)
