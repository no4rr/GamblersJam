extends Node

var playerCanMove = true

signal paddleHit(count)

var timesPaddleHit: int = 0:
	set(value):
		timesPaddleHit = value
		paddleHit.emit(value)
