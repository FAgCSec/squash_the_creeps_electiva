# Nuevas Funcionalidades - Squash the Creeps



## Índice
1. [Sistema de Salud y Vidas](#1-sistema-de-salud-y-vidas)
2. [Modo Rage (Furia)](#2-modo-rage-furia)
3. [Doble Salto (Power-Up)](#3-doble-salto-power-up)
4. [Enemigos Especiales (Special Mob)](#4-enemigos-especiales-special-mob)
5. [Sistema de Sonido](#5-sistema-de-sonido)
6. [Efectos Visuales Avanzados](#6-efectos-visuales-avanzados)
7. [Menú de Pausa](#7-menú-de-pausa)
8. [Interfaz de Usuario Mejorada](#8-interfaz-de-usuario-mejorada)
9. [Sistema de Invulnerabilidad](#9-sistema-de-invulnerabilidad)

---

## 1. Sistema de Salud y Vidas

### Descripción
El jugador ahora tiene **3 vidas** en lugar de morir al primer contacto con un enemigo el sistema permite recibir daño.

### Características Principales
- **3 vidas máximas** configurables
- **Invulnerabilidad temporal** de 1 segundo después de recibir daño
- **Feedback visual** con cambio de color del personaje (rojo claro)

### Archivos Relacionados
- `Player.gd` - Variables: `max_health`, `current_health`, `is_invulnerable`, `invulnerability_timer`
- `HealthBar.gd` - Muestra corazones visuales (llenos/vacíos)
- `LivesLabel.gd` - Etiqueta de texto "Lives: X"

### Funcionamiento
```gdscript
func take_damage():
    if is_invulnerable or is_rage_mode:
        return
    
    current_health -= 1
    health_changed.emit(current_health)
    
    if current_health <= 0:
        die()
    else:
        is_invulnerable = true
        invulnerability_timer = 1.0
```

---

## 2. Modo Rage (Furia)

### Descripción
Un **power-up especial** que se activa automáticamente cada **5 enemigos eliminados**. Durante este modo, el jugador se vuelve invulnerable y puede matar enemigos con solo tocarlos.

### Características Principales
- **Duración:** 5 segundos
- **Cooldown:** 20 segundos después de usarse
- **Invulnerabilidad total** durante el modo
- **Destrucción por contacto** - no requiere saltar sobre enemigos
- **Color característico:** Naranja/rojo (Color(1, 0.2, 0, 1))
- **Efectos de partículas y luz** (`RageModeParticles`, `RageModeLight`)

### Archivos Relacionados
- `Player.gd` - Función `activate_rage_mode(duration: float)`
- `Main.gd` - Función `_on_powerup_earned()`
- `ScoreLabel.gd` - Sistema de conteo de kills y cooldown
- `RageModeVignette.gd` - Efecto de viñeta roja en bordes de pantalla

### Funcionamiento
```gdscript
func activate_rage_mode(duration: float):
    is_rage_mode = true
    is_invulnerable = true
    rage_timer = duration
    rage_mode_changed.emit(true)
    _set_character_color(Color(1, 0.2, 0, 1))
```

### Sistema de Contador
- Cada 5 enemigos eliminados → activa Rage Mode
- Se muestra en `ScoreLabel`: "RAGE MODE: X.Xs"
- Después del uso hay cooldown: "Cooldown: X.Xs"

---

## 3. Doble Salto (Power-Up)

### Descripción
Power-up que aparece cada **30 segundos** en el mapa. Permite al jugador realizar un **segundo salto en el aire**.

### Características Principales
- **Duración:** 15 segundos
- **Aparición automática:** cada 30 segundos
- **Visual:** Esfera celeste brillante
- **Color característico:** celeste (Color(0, 1, 1, 1))
- **Animación flotante** con rotación continua
- **desaparece** después de 10 segundos si no se recoge

### Archivos Relacionados
- `PowerUp.gd` - Script del power-up
- `Player.gd` - Variables: `has_double_jump`, `double_jump_timer`, `has_jumped`
- `Main.gd` - Función `spawn_double_jump_powerup()`
- `ScoreLabel.gd` - Muestra temporizador "DOUBLE JUMP: X.Xs"

### Funcionamiento
```gdscript
# En Player.gd
if Input.is_action_just_pressed(&"jump"):
    if is_on_floor():
        velocity.y += jump_impulse
        has_jumped = true
    elif has_double_jump and has_jumped and not is_on_floor():
        velocity.y = jump_impulse  # Segundo salto
        has_jumped = false  # Prevenir triple salto
```

### Sistema de Spawn
- Timer en `Main._process(delta)` cuenta hasta 30 segundos
- Se crea dinámicamente un `Area3D` con esfera visual
- Posición aleatoria en el `SpawnPath`
- Material emisivo cian muy brillante (emission_energy: 3.0)

---

## 4. Enemigos Especiales (Special Mob)

### Descripción
Enemigos **con un punto blanco** con comportamiento diferente que aparecen cada **5 enemigos normales eliminados**. Tienen patrones de movimiento randoms y otorgan **3 puntos** al ser eliminados.

### Características Principales
- **Puntos:** 3 (triple que enemigos normales)
- **Color:** Dorado brillante con material emisivo
- **Tiempo de vida:** 15 segundos, luego desaparecen
- **6 patrones de movimiento aleatorios**
- **Permanecen en área de juego** con sistema de rebote en límites
- **No desaparecen al salir de pantalla**

### Patrones de Movimiento
1. **Patrón 0:** Movimiento recto hacia adelante
2. **Patrón 1:** Giro de 90° a la izquierda
3. **Patrón 2:** Giro de 90° a la derecha
4. **Patrón 3:** Zigzag (giro de 45° aleatorio)
5. **Patrón 4:** Parada + giro 180° + aceleración
6. **Patrón 5:** Giro aleatorio amplio + velocidad aumentada

### Archivos Relacionados
- `Mob.gd` - Variables: `is_special_mob`, `pattern_time`, `current_pattern`, `lifetime`
- `SpecialMob.gd` - Script alternativo (puede o no usarse)
- `Main.gd` - Función `spawn_special_mob()`
- `ScoreLabel.gd` - Distinción entre mobs normales y especiales

### Funcionamiento
```gdscript
func initialize_as_special(start_position):
    is_special_mob = true
    position = start_position
    _apply_special_material($Pivot)
    _apply_random_pattern()

func _clamp_to_play_area():
    # Rebote en límites X: -12 a 13
    # Rebote en límites Z: -14 a 15
    if position.x < min_x:
        rotate_y(deg_to_rad(90))
        velocity = Vector3.FORWARD.rotated(Vector3.UP, rotation.y) * 12
```

---

## 5. Sistema de Sonido

### Descripción
**SoundManager** autoload que genera sonidos procedurales para todas las acciones del juego usando `AudioStreamWAV`.

### Sonidos Implementados
1. **Jump Sound** (Salto)
   - Frecuencia: 400 Hz → 600 Hz
   - Duración: 0.15s
   - Volumen: -8 dB
   - Descripción: "Woosh" ascendente

2. **Damage Sound** (Daño)
   - Frecuencia: 300 Hz → 100 Hz
   - Duración: 0.25s
   - Volumen: -5 dB
   - Descripción: "Crash" descendente

3. **Squash Sound** (Aplastar)
   - Frecuencia: 150 Hz → 80 Hz
   - Duración: 0.12s
   - Volumen: -8 dB
   - Descripción: Golpe seco bajo

4. **PowerUp Sound** (Power-up)
   - Frecuencia: 800 Hz → 1000 Hz
   - Duración: 0.3s
   - Volumen: -5 dB
   - Descripción: "Ding" alegre

### Archivos Relacionados
- `SoundManager.gd` - Autoload singleton con generación procedural
- Integrado en: `Player.gd`, eventos de colisión y power-ups

### Características Técnicas
- **Sample rate:** 22050 Hz
- **Formato:** 16-bit WAV mono
- **Envelope:** Fade in rápido (10%) + fade out suave (30%)
- **Generación:** Ondas seno con barrido de frecuencia

### Uso
```gdscript
if has_node("/root/SoundManager"):
    get_node("/root/SoundManager").play_jump()
    get_node("/root/SoundManager").play_damage()
    get_node("/root/SoundManager").play_squash()
    get_node("/root/SoundManager").play_powerup()
```

---

## 6. Efectos Visuales Avanzados

### 6.1 Camera Shake (Sacudida de Cámara)

**Descripción:** Efecto de sacudida cuando el jugador recibe daño.

**Características:**
- Intensidad configurable (default: 0.05)
- Duración configurable (default: 0.3s)
- Decay exponencial suave
- Se aplica a rotación X y Z del pivot de cámara

**Archivo:** `CameraShake.gd`

```gdscript
func shake(intensity: float = 0.3, duration: float = 0.5):
    shake_intensity = intensity
    shake_decay = 1.0 / duration
```


## 7. Menú de Pausa

### Descripción
Sistema de pausa con opciones de configuración, accesible con la tecla **ESC**.

### Características Principales
- **Pausa real del juego:** `get_tree().paused = true`
- **Process mode:** `PROCESS_MODE_ALWAYS` para funcionar durante pausa
- **Tecla:** ESC (acción `ui_cancel`)

### Opciones del Menú

#### Menú Principal
1. **Resume** - Continuar juego
2. **Options** - Ir a configuración
3. **Restart** - Reiniciar nivel

#### Menú de Opciones
1. **Volume Slider** - Control de volumen maestro (0-100%)
2. **Volume Display** - Muestra porcentaje actual
3. **Back** - Volver al menú principal

### Archivos Relacionados
- `PauseMenu.gd` - Lógica del menú
- Señales: `resume_pressed`, `restart_pressed`

### Funcionamiento del Volumen
```gdscript
func _on_master_volume_changed(value: float):
    var db = linear_to_db(value / 100.0)
    AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), db)
```

**Volumen inicial:** 5% (-26 dB aproximadamente)

---

## 8. Interfaz de Usuario Mejorada

### 8.1 ScoreLabel Expandido

**Información mostrada:**
- **Vidas** (corazones llenos/vacíos)
- **Puntuación actual**
- **Timer de Rage Mode** (cuando está activo)
- **Cooldown de Rage** (después de usar)
- **Timer de Double Jump** (cuando está activo)

**Formato:**
```
 | Score: 15 | RAGE MODE: 3.5s
 | Score: 8  | Cooldown: 12.3s
 | Score: 20 | DOUBLE JUMP: 8.2s
```

**Archivo:** `ScoreLabel.gd`

### 8.2 HealthBar

**Características:**
- Contenedor HBox con label + 3 íconos de corazón
- `TextureRect` para cada corazón
- Opacidad reducida (0.3) para corazones perdidos
- Tamaño: 40x40 píxeles por corazón
- Label: "Lives: X"

**Archivo:** `HealthBar.gd`

### 8.3 LivesLabel

**Descripción:** Label simple que muestra "Lives: X"

**Archivo:** `LivesLabel.gd`

### 8.4 PowerUpLabel

**Descripción:** Label temporal que muestra power-ups activos con countdown.

**Mensajes:**
- "Invulnerability: X.Xs"
- "RAGE MODE!: X.Xs"
- "DOUBLE JUMP!: X.Xs"

**Archivo:** `PowerUpLabel.gd`

---

## 9. Sistema de Invulnerabilidad

### Descripción
Sistema que previene recibir daño bajo ciertas condiciones.

### Condiciones de Invulnerabilidad

1. **Post-daño (1 segundo)**
   - Activada automáticamente al recibir daño
   - Color: Rojo claro
   - Duración: 1.0s

2. **Rage Mode (5 segundos)**
   - Activada durante power-up de Rage
   - Color: Naranja intenso
   - Duración: 5.0s

3. **Power-up manual (configurable)**
   - Puede activarse con función `activate_invulnerability(duration)`
   - Color: Amarillo
   - Duración variable

### Variables Relacionadas
```gdscript
var is_invulnerable = false
var invulnerability_timer = 0.0
var is_rage_mode = false  # Rage mode implica invulnerabilidad
```

### Interacción con Enemigos
```gdscript
func _on_MobDetector_body_entered(body):
    if is_rage_mode and body.is_in_group(&"mob"):
        body.squash()  # Destruir enemigo
        return
    
    take_damage()  # Solo si no es invulnerable
```

---


## Flujo de Juego

1. **Inicio:** Jugador con 3 vidas
2. **Gameplay normal:** Saltar sobre enemigos (+1 punto)
3. **Cada 5 kills:** Se activa Rage Mode automático (5s)
4. **Cada 30s:** Aparece power-up de Double Jump (dura 15s)
5. **Cada 5 kills (normal):** Aparece enemigo especial dorado (+3 puntos)
6. **Al recibir daño:** -1 vida, 1s invulnerabilidad, camera shake
7. **0 vidas:** Game Over
8. **ESC:** Menú de pausa con opciones

---
