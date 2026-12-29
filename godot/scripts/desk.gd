class_name Desk
extends RefCounted
## What the game may ask of the computer it runs on. As a program on a desktop it draws with a real graphics card:
## finer greys, finer shadows, smoother rims. In a browser it stays as light as before.

static var rich: bool = OS.has_feature("windows") or "--rich" in OS.get_cmdline_user_args()

static func rims() -> Viewport.MSAA: return Viewport.MSAA_8X if rich else Viewport.MSAA_4X
static func shadows() -> int: return 8192 if rich else 4096
static func most() -> int: return 2160 if rich else 1440      # the grey picture is never taller than this, unless the screen is
static func page() -> float: return 2.0 if rich else 1.5      # the printed page, drawn so much finer than it is measured
static func start() -> void: if rich: RenderingServer.directional_shadow_atlas_set_size(8192, false)

static func whole() -> bool: return DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
static func turn_whole() -> void: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED if whole() else DisplayServer.WINDOW_MODE_FULLSCREEN)
