-- Tokyo Night Swayimg (v5+) Lua configuration
swayimg.mode = "viewer"
swayimg.antialiasing = true
swayimg.decoration = true
swayimg.overlay = false
swayimg.exif_orientation = true

-- Viewer window & transparency background (Tokyo Night #1a1b26)
swayimg.viewer.set_window_background(0xff1a1b26)
swayimg.viewer.set_image_background(0xff1a1b26)
swayimg.viewer.set_default_scale("optimal")

-- Info overlay text
swayimg.text.size = 16
swayimg.text.color = 0xffc0caf5

-- Convenient navigation & exit keys
swayimg.viewer.on_key("Escape", function()
    swayimg.exit()
end)

swayimg.viewer.on_key("q", function()
    swayimg.exit()
end)
