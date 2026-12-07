extends RefCounted

## Efeitos de status aplicados a inimigos (Marco 0.50).
## O inimigo guarda os status ativos e este script centraliza os números:
## dano por segundo, multiplicador de velocidade e atordoamento.

const DEFINITIONS := {
	"poison": {"label": "Veneno", "dot": 2, "speed": 1.0, "stun": false, "color": Color("#7fd36b")},
	"burn": {"label": "Queimadura", "dot": 3, "speed": 1.0, "stun": false, "color": Color("#ff8a4c")},
	"slow": {"label": "Lentidão", "dot": 0, "speed": 0.55, "stun": false, "color": Color("#7fb6ff")},
	"stun": {"label": "Atordoamento", "dot": 0, "speed": 0.0, "stun": true, "color": Color("#f2d98a")},
}

## Intervalo entre os ticks de dano contínuo (veneno/queimadura).
const TICK_SECONDS := 1.0

static func has(status_id: String) -> bool:
	return DEFINITIONS.has(status_id)

static func label(status_id: String) -> String:
	return str(DEFINITIONS.get(status_id, {}).get("label", status_id))

static func color(status_id: String) -> Color:
	return DEFINITIONS.get(status_id, {}).get("color", Color.WHITE) as Color

## Dano aplicado a cada tick; `power` é a intensidade extra vinda da habilidade.
static func damage_per_tick(status_id: String, power: int) -> int:
	var base := int(DEFINITIONS.get(status_id, {}).get("dot", 0))
	return maxi(base + maxi(power, 0), 0)

static func speed_multiplier(status_id: String) -> float:
	return float(DEFINITIONS.get(status_id, {}).get("speed", 1.0))

static func is_stun(status_id: String) -> bool:
	return bool(DEFINITIONS.get(status_id, {}).get("stun", false))
