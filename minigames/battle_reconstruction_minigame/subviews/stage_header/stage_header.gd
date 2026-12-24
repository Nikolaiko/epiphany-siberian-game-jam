@tool
extends Control

const Stage = BattleReconstructionScene.ReconstructionStage
const TITLES := {
    Stage.POSITIONS: "Расстановка отрядов",
    Stage.FORMATION: "Строй противника",
    Stage.ATTACK: "Ход сражения",
    Stage.SCALE: "Масштаб битвы",
}

@export var active_texture: Texture2D
@export var done_texture: Texture2D
@export var pending_texture: Texture2D

var stage: Stage = Stage.POSITIONS:
    set(value):
        stage = value
        if is_node_ready():
            _update_header()

@onready var _steps: HBoxContainer = %Steps


func _ready() -> void:
    _update_header()


func _update_header() -> void:
    %Title.text = TITLES[stage]
    for step: TextureRect in _steps.get_children():
        var index := step.get_index()
        if index < stage:
            step.texture = done_texture
        elif index == stage:
            step.texture = active_texture
        else:
            step.texture = pending_texture
