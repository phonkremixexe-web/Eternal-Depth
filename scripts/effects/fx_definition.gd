extends Resource
class_name FxDefinition

## Definição de um efeito visual one-shot tocado pelo autoload `Fx`.
## Spritesheets de terceiros viram `SpriteFrames` e cada `.tres` em `resources/fx/`
## descreve como o efeito aparece, gira e escala no mundo.

@export var id: String = ""
@export var frames: SpriteFrames
## Animação a tocar dentro do SpriteFrames (vazio usa a primeira, "default" se houver).
@export var animation: String = ""
@export var frame_scale: Vector2 = Vector2.ONE
@export var offset: Vector2 = Vector2.ZERO
## Efeitos direcionais (arco, projétil) giram para a direção do golpe.
@export var rotate_to_direction: bool = true
## Efeitos radiais (impacto, morte) ficam sempre na orientação original.
@export var z_index: int = 6
## Cue de áudio opcional; vazio significa que o chamador já cuida do som.
@export var sound_cue: String = ""
## VFX presos ao chão (poeira, decal) não devem pairar sobre o HUD.
@export var negative_z: bool = false
