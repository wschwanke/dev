-- Input configuration

hl.config({
  input = {
    kb_layout = "us",
    kb_options = "",

    repeat_rate = 30,
    repeat_delay = 222,

    numlock_by_default = true,

    sensitivity = 0.5,
    accel_profile = "flat",

    touchpad = {
      natural_scroll = false,
      clickfinger_behavior = true,
      disable_while_typing = false,
      scroll_factor = 0.2,
    },
  },
})

hl.window_rule({ match = { class = "com.mitchellh.ghostty" }, scroll_touchpad = 0.2 })

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
