# SFX de terceiros

Um subdiretório por pack (id do manifest). Formato preferido: OGG; WAV é aceito e reamostrado
para 22 kHz se preciso.

O `AudioDirector` mantém a síntese procedural como fallback: se o arquivo de um cue não
existir, o jogo continua soando. Cues usados: `slash`, `hit`, `death`, `chest`, `door`,
`trap`, `altar`, `boss`, `level`, `secret`.
