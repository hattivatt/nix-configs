local options = require("mp.options")

local opts = {
    hover_zone_ratio = 0.2,
    default_mode = "hover",
}
options.read_options(opts, "secondary_sub_hover")

local modes = { "hover", "always", "off" }
local mode_index = 1
for i, name in ipairs(modes) do
    if name == opts.default_mode then
        mode_index = i
        break
    end
end

local last_visible = nil
local osd_height = 0

local function set_visible(visible)
    if last_visible == visible then
        return
    end
    last_visible = visible
    mp.set_property_bool("secondary-sub-visibility", visible)
end

local function update(mouse)
    local mode = modes[mode_index]
    if mode ~= "hover" then
        set_visible(mode == "always")
        return
    end
    local in_zone = mouse ~= nil
        and mouse.hover == true
        and osd_height > 0
        and (mouse.y / osd_height) <= opts.hover_zone_ratio
    set_visible(in_zone)
end

mp.observe_property("osd-height", "number", function(_, val)
    osd_height = val or 0
    update(mp.get_property_native("mouse-pos"))
end)

mp.observe_property("mouse-pos", "native", function(_, mouse)
    update(mouse)
end)

mp.register_event("file-loaded", function()
    last_visible = nil
    update(mp.get_property_native("mouse-pos"))
end)

mp.add_key_binding(nil, "toggle-mode", function()
    mode_index = (mode_index % #modes) + 1
    last_visible = nil
    update(mp.get_property_native("mouse-pos"))
    mp.osd_message("Secondary subs: " .. modes[mode_index])
end)

set_visible(modes[mode_index] == "always")
