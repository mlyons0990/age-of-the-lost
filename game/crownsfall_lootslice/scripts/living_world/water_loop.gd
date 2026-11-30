extends RefCounted
## Original deterministic water noise. The loop crossfade joins the tail to its own start.

const RATE := 22050
const LENGTH := RATE * 4
const FADE := 2205

static func make(is_falls: bool) -> AudioStreamWAV:
	var random := RandomNumberGenerator.new()
	random.seed = 73211 if is_falls else 91453
	var raw := PackedFloat32Array()
	raw.resize(LENGTH + FADE)
	var slow := 0.0
	var fast := 0.0
	for index in raw.size():
		var noise := random.randf_range(-1.0, 1.0)
		slow = lerpf(slow, noise, 0.017 if is_falls else 0.044)
		fast = lerpf(fast, noise, 0.27 if is_falls else 0.45)
		var t := float(index) / RATE
		var swell := 0.88 + 0.12 * sin(TAU * t * 0.67 + sin(t * 1.8))
		raw[index] = swell * (slow * (1.12 if is_falls else 0.28) + (fast - slow) * 0.16)
		if not is_falls:
			raw[index] += (noise - fast) * (0.028 + 0.013 * sin(t * 41.0))

	var bytes := PackedByteArray()
	bytes.resize(LENGTH * 2)
	for index in LENGTH:
		var sample := raw[index + FADE]
		if index >= LENGTH - FADE:
			var offset := index - (LENGTH - FADE)
			var blend := smoothstep(0.0, 1.0, float(offset) / float(FADE - 1))
			sample = lerpf(sample, raw[offset], blend)
		bytes.encode_s16(index * 2, roundi(clampf(sample, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = LENGTH
	stream.data = bytes
	return stream
