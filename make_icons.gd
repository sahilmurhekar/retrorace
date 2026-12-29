@tool
extends EditorScript

const BACK := """<rect width="432" height="432" fill="#1b1147"/>
<rect y="86" width="432" height="346" fill="#3b1a66"/>
<rect y="134" width="432" height="298" fill="#71237a"/>
<rect y="180" width="432" height="252" fill="#b5336f"/>
<circle cx="216" cy="180" r="106" fill="#ffb13d"/>
<rect x="100" y="186" width="232" height="6" fill="#b5336f"/>
<rect x="100" y="204" width="232" height="8" fill="#b5336f"/>
<rect x="100" y="224" width="232" height="10" fill="#b5336f"/>
<rect y="250" width="432" height="182" fill="#170d33"/>
<path d="M186 250H246L492 432H-60Z" fill="#24232f"/>
<path d="M186 250H181L-90 432H-46Z" fill="#ff2f74"/>
<path d="M246 250H251L522 432H478Z" fill="#2fd2ff"/>
<path d="M207 332H225L230 372H202Z" fill="#fff3e0"/>
<path d="M200 392H232L238 432H194Z" fill="#fff3e0"/>"""

const FRONT := """<ellipse cx="216" cy="306" rx="96" ry="10" fill="#0a0716"/>
<rect x="134" y="274" width="38" height="34" rx="8" fill="#0a0716"/>
<rect x="260" y="274" width="38" height="34" rx="8" fill="#0a0716"/>
<path d="M164 232L184 190Q188 182 198 182H234Q244 182 248 190L268 232Z" fill="#c4122a"/>
<path d="M177 230L192 197Q194 192 200 192H232Q238 192 240 197L255 230Z" fill="#0f1338"/>
<path d="M186 222L197 198H214L203 222Z" fill="#3a4a9c"/>
<path d="M130 252Q130 226 156 224H276Q302 226 302 252V278Q302 292 288 292H144Q130 292 130 278Z" fill="#f0202f"/>
<path d="M130 268H302V278Q302 292 288 292H144Q130 292 130 278Z" fill="#b30f24"/>
<rect x="126" y="210" width="180" height="9" rx="4" fill="#14131c"/>
<rect x="160" y="216" width="8" height="12" fill="#14131c"/>
<rect x="264" y="216" width="8" height="12" fill="#14131c"/>
<rect x="140" y="238" width="152" height="22" rx="8" fill="#1d0a18"/>
<rect x="146" y="243" width="140" height="12" rx="6" fill="#ff5468"/>
<rect x="152" y="247" width="128" height="4" rx="2" fill="#ffffff"/>
<rect x="164" y="276" width="104" height="18" rx="6" fill="#14131c"/>
<circle cx="184" cy="285" r="8" fill="#2fd2ff"/>
<circle cx="184" cy="285" r="4" fill="#ffffff"/>
<circle cx="248" cy="285" r="8" fill="#2fd2ff"/>
<circle cx="248" cy="285" r="4" fill="#ffffff"/>"""

func _run() -> void:
	var close := "48 48 336 336"   # cropped in, so the car fills the icon
	var full := "0 0 432 432"      # Android trims the edges of these itself
	_save("icon_play_store.png", 512, close, BACK + FRONT)
	_save("icon_192.png", 192, close, BACK + FRONT)
	_save("icon_foreground.png", 432, full, FRONT)
	_save("icon_background.png", 432, full, BACK)
	EditorInterface.get_resource_filesystem().scan()

func _save(file: String, size: int, view: String, art: String) -> void:
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="%s">' % [size, size, view]
	svg += art + "</svg>"
	var image := Image.new()
	var error := image.load_svg_from_string(svg)
	if error == OK:
		error = image.save_png("res://" + file)
	print(file, ": ", "saved" if error == OK else error_string(error))
