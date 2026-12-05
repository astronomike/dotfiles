local config_dir = os.getenv("XDG_CONFIG_HOME").."/"

local qs = require("quicksettings")

local noctalia_ipc = "noctalia msg "
local screenshot_command = 'sh -c \'if pgrep -f "noctalia" >/dev/null; then noctalia msg screenshot-annotate; else grim -g "$(slurp)" - | wl-copy; fi\''

local ws
local ws_alt
local ws_plus
local ws_minus
if qs.workspace_orientation == "vertical" then
    ws = "vertical"
    ws_alt = "horizontal"
    ws_plus = "DOWN"
    ws_minus = "UP"
else
    ws = "horizontal"
    ws_alt = "vertical"
    ws_plus = "UP"
    ws_minus = "DOWN"
end

-- -----------------------
-- GESTURES
-- -----------------------
hl.gesture({ fingers = 3, direction = ws, action = "workspace" })
hl.gesture({ fingers = 3, direction = ws_alt, action = "scroll_move" })
hl.gesture({ fingers = 3, direction = "pinch", action = "fullscreen" }) 
hl.gesture({ fingers = 4, direction = "up", action = function ()
    hl.dispatch(hl.dsp.send_shortcut({mods = "CTRL", key = "T", window = "activewindow"}))
end 
})
hl.gesture({ fingers = 4, direction = "down", action = function ()
    hl.dispatch(hl.dsp.send_shortcut({mods = "CTRL", key = "W", window = "activewindow"}))
end
})
hl.gesture({ fingers = 4, direction = "left", action = function ()
    hl.dispatch(hl.dsp.send_shortcut({mods = "CTRL", key = "TAB", window = "activewindow"}))
end
})
hl.gesture({ fingers = 4, direction = "right", action = function ()
    hl.dispatch(hl.dsp.send_shortcut({mods = "CTRL + SHIFT", key = "TAB", window = "activewindow"}))
end
})

-- -----------------------
-- KEYBINDINGS
-- -----------------------
hl.bind(qs.mainMod .. " + CTRL + R", hl.dsp.exec_cmd("hyprctl reload"))
hl.bind(qs.mainMod .. " + Q", hl.dsp.window.close())
hl.bind(qs.mainMod .. " + T", hl.dsp.window.float({ action = "toggle" }))
--hl.bind(qs.mainMod .. " + CTRL + T", hl.dsp.workspaceopt("allfloat"))
hl.bind(qs.mainMod .. " + CTRL + P", function()
    local layouts = { "scrolling", "dwindle" }
    local ws = hl.get_active_special_workspace() or hl.get_active_workspace()
    if not ws then return end

    local next_layout = "dwindle"
    for i, l in ipairs(layouts) do
        if l == ws.tiled_layout then
            next_layout = layouts[i % #layouts + 1]
            break
        end
    end

    -- numeric ID for normal workspaces (avoids matching on icon names), full name for specials
    local selector = ws.special and ws.name or tostring(ws.id)
    hl.workspace_rule({ workspace = selector, layout = next_layout })

    hl.exec_cmd(string.format("notify-send -a hyprconfig 'Layout' '%s: %s -> %s'", selector, tostring(ws.tiled_layout), next_layout))
end)
hl.bind(qs.mainMod .. " + S", hl.dsp.workspace.toggle_special("sysmonitor"))
hl.bind(qs.mainMod .. " + C", hl.dsp.workspace.toggle_special("calculator"))
-- hl.bind(qs.mainMod .. " + SHIFT + C", hl.dsp.workspace.toggle_special("calendar"))

-- Launchers
hl.bind(qs.mainMod .. " + Return", hl.dsp.exec_cmd(qs.terminal))
hl.bind(qs.mainMod .. " + B", hl.dsp.exec_cmd("firefox"))
hl.bind(qs.mainMod .. " + D", hl.dsp.exec_cmd(qs.fileManager))
hl.bind(qs.mainMod .. " + E", hl.dsp.exec_cmd("emacsclient -c -a ''"))
hl.bind(qs.mainMod .. " + I", hl.dsp.exec_cmd("copyq toggle"))
hl.bind(qs.mainMod .. " + W", hl.dsp.exec_cmd("wayscriber --daemon-toggle"))

-- Rofi
hl.bind(qs.mainMod .. " + R", hl.dsp.exec_cmd(config_dir.."rofi/run/run.sh"))
hl.bind(qs.mainMod .. " + P", hl.dsp.exec_cmd(config_dir.."rofi/powermenu/powermenu.sh"))
hl.bind(qs.mainMod .. " + O", hl.dsp.exec_cmd(config_dir.."rofi/filebrowser/filebrowser.sh"))
-- hl.bind(qs.mainMod .. " + A", hl.dsp.exec_cmd("sh "..config_dir.."rofi/apps/apps.sh"))
-- hl.bind("ALT + TAB", hl.dsp.exec_cmd("sh "..config_dir.."rofi/window/window.sh"))

-- Noctalia
hl.bind(qs.mainMod .. " + A", hl.dsp.exec_cmd(noctalia_ipc .. "panel-toggle launcher"))
hl.bind("ALT + TAB", hl.dsp.exec_cmd(noctalia_ipc .. "window-switcher"))

-- Window actions
-- hl.bind(qs.mainMod .. " + M", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(qs.mainMod .. " + M", function()
	hl.dispatch(hl.dsp.layout("colresize +conf"))
end, { description = "Toggle active window to maximized (scrolling) workaround until maximize toggle works" })
hl.bind(qs.mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))

-- Special
hl.bind(qs.mainMod .. " + X", hl.dsp.window.move({ workspace = "special:hidden", follow = false }))
hl.bind(qs.mainMod .. " + SHIFT + X", hl.dsp.workspace.toggle_special("hidden"))

-- Move/Resize
hl.bind(qs.mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(qs.mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind(qs.mainMod .. " + CTRL + H", hl.dsp.window.resize({ x = -20, y = 0, relative = true }))
hl.bind(qs.mainMod .. " + CTRL + L", hl.dsp.window.resize({ x = 20, y = 0, relative = true }))
hl.bind(qs.mainMod .. " + CTRL + J", hl.dsp.window.resize({ x = 0, y = 20, relative = true }))
hl.bind(qs.mainMod .. " + CTRL + K", hl.dsp.window.resize({ x = 0, y = -20, relative = true }))

-- Inter-workspace Nav
-- for i = 1, 10 do
--     local key = i % 10
--     hl.bind(qs.mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
--     hl.bind(qs.mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
-- end

-- hl.bind(qs.mainMod .. " + " .. "MINUS", hl.dsp.focus({ workspace = "11" }))
-- hl.bind(qs.mainMod .. " + SHIFT + " .. "MINUS", hl.dsp.window.move({ workspace = "11" }))
-- hl.bind(qs.mainMod .. " + " .. "EQUAL", hl.dsp.focus({ workspace = "12" }))
-- hl.bind(qs.mainMod .. " + SHIFT + " .. "EQUAL", hl.dsp.window.move({ workspace = "12" }))
hl.bind(qs.mainMod .. " + " .. ws_plus, hl.dsp.focus({ workspace = "r+1" }))
hl.bind(qs.mainMod .. " + " .. ws_minus, hl.dsp.focus({ workspace = "r-1" }))
hl.bind(qs.mainMod .. " + SHIFT + " .. ws_plus, hl.dsp.window.move({ workspace = "r+1" }))
hl.bind(qs.mainMod .. " + SHIFT + " .. ws_minus, hl.dsp.window.move({ workspace = "r-1" }))
hl.bind(qs.mainMod .. " + CTRL + " .. ws_plus, hl.dsp.focus({ workspace = "m+1" }))
hl.bind(qs.mainMod .. " + CTRL + " .. ws_minus, hl.dsp.focus({ workspace = "m-1" }))
hl.bind(qs.mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "m-1" }))
hl.bind(qs.mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "m+1" }))

-- Intra-workspace Nav + Window Focus 
hl.bind(qs.mainMod .. " + TAB", hl.dsp.focus({ workspace = "previous_per_monitor" }))
hl.bind(qs.mainMod .. " + LEFT", hl.dsp.layout("focus l"))
hl.bind(qs.mainMod .. " + RIGHT", hl.dsp.layout("focus r"))
hl.bind(qs.mainMod .. " + H", hl.dsp.focus({ direction = "l"}))
hl.bind(qs.mainMod .. " + J", hl.dsp.focus({ direction = "d"}))
hl.bind(qs.mainMod .. " + K", hl.dsp.focus({ direction = "u"}))
hl.bind(qs.mainMod .. " + L", hl.dsp.focus({ direction = "r"}))
hl.bind(qs.mainMod .. " + SHIFT + LEFT", hl.dsp.window.move({ direction = "left" }))
hl.bind(qs.mainMod .. " + SHIFT + RIGHT", hl.dsp.window.move({ direction = "right" }))
hl.bind(qs.mainMod .. " + SHIFT + H", hl.dsp.window.move({ direction = "left" }))
hl.bind(qs.mainMod .. " + SHIFT + L", hl.dsp.window.move({ direction = "right" }))
hl.bind(qs.mainMod .. " + SHIFT + J", hl.dsp.window.move({ direction = "down" }))
hl.bind(qs.mainMod .. " + SHIFT + K", hl.dsp.window.move({ direction = "up" }))
hl.bind(qs.mainMod .. " + SHIFT + mouse_up", hl.dsp.focus({ direction = "l"}))
hl.bind(qs.mainMod .. " + SHIFT + mouse_down", hl.dsp.focus({ direction = "r"}))
hl.bind(qs.mainMod .. " + space", hl.dsp.window.cycle_next({ }))
hl.bind(qs.mainMod .. " + space", hl.dsp.window.alter_zorder({ mode = "top" }))
hl.bind(
    qs.mainMod .. " + GRAVE",
    function()
        local cmp = function(a,b) return a.focus_history_id < b.focus_history_id end
        local windows_in_ws = hl.get_windows({workspace=hl.get_active_workspace()})
        table.sort( windows_in_ws, cmp )
        if #windows_in_ws > 1 then
            hl.dispatch ( hl.dsp.focus({ window = windows_in_ws[2]}) )
        end
    end, 
	{ description = "Change to most previously focused window inside this workspace" }
)

-- Window "bookmarks", for quick setting and switching 
local bookmarked_win = nil
hl.bind("SUPER + CTRL + B", function()
	local active_win = hl.get_active_window()
	bookmarked_win = active_win and active_win.address or nil
end)

hl.bind("SUPER + CTRL + G", function()
	if bookmarked_win then
		hl.dispatch(hl.dsp.focus({ window = "address:" .. bookmarked_win }))
	end
end)

-- -- Monitors
hl.bind("CTRL + ALT + LEFT", hl.dsp.workspace.move({ monitor = "l" }))
hl.bind("CTRL + ALT + RIGHT", hl.dsp.workspace.move({ monitor = "r" }))
hl.bind(qs.mainMod .. " + comma", hl.dsp.focus({ monitor = "-1" }))
hl.bind(qs.mainMod .. " + period", hl.dsp.focus({ monitor = "+1" }))
-- hl.bind(qs.mainMod .. " + CTRL + M", hl.dsp.exec_cmd('hyprctl keyword monitor "eDP-2,disable"'))
-- hl.bind(qs.mainMod .. " + CTRL + SHIFT + M", hl.dsp.exec_cmd('hyprctl keyword monitor "eDP-2,enable"'))

-- Groups
hl.bind(qs.mainMod .. " + G", hl.dsp.group.toggle())
-- hl.bind(qs.mainMod .. " + SHIFT + G", hl.dsp.group.next())

-- Waybar
-- hl.bind(qs.mainMod .. " + Z", hl.dsp.exec_cmd("killall -SIGUSR1 waybar"))
-- hl.bind(qs.mainMod .. " + Z", hl.dsp.exec_cmd("qs ipc call barvert toggleVisible"))
hl.bind(qs.mainMod .. " + Z", hl.dsp.exec_cmd(noctalia_ipc.."bar-toggle"))
-- hl.bind(qs.mainMod .. " + SHIFT + Z", hl.dsp.exec_cmd("killall -SIGUSR2 waybar"))

-- -- Utilities
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e1 set +10%"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e1 set 10%-"), { locked = true, repeating = true })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("pamixer -i 5"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("pamixer -d 5"), { locked = true, repeating = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
-- hl.bind("Print", hl.dsp.exec_cmd("sh ~/.local/scripts/wayland-screenshot.sh"))
hl.bind("Print", function() hl.dispatch(hl.dsp.exec_cmd(screenshot_command)) end)

-- -- Power
-- hl.bind(qs.mainMod .. " + F12", hl.dsp.exec_cmd("hyprlock"))
-- hl.bind("switch:Lid Switch", hl.dsp.exec_cmd("hyprlock"))
-- hl.bind(qs.mainMod .. " + SHIFT + F12", hl.dsp.exec_cmd("sleep 1 && hyprctl dispatch dpms toggle"))

-- -- Exit
-- --hl.bind(qs.mainMod .. " + SHIFT + Q", hl.dsp.exec_cmd("sh ~/.local/scripts/logout.sh"))
-- --hl.bind(qs.mainMod .. " + SHIFT + Q", hl.dsp.exit())

hl.bind(qs.mainMod .. " + V", hl.dsp.submap("passthrough"),
    { description = "Submap for virtual machine keyboard passthrough." })
    hl.define_submap("passthrough", function()
    hl.bind(qs.mainMod .. " + escape", hl.dsp.submap("reset"))
end)

-- Toggle gaps
hl.bind(qs.mainMod .. " + SHIFT + G", function()
    local gaps_out_current = hl.get_config("general.gaps_out")

    if gaps_out_current.top == qs.gaps_out then
        hl.config({
            general = {gaps_out = 0, gaps_in = 0,}
        })
    else
        hl.config({
            general = {gaps_out = qs.gaps_out, gaps_in = qs.gaps_in}
        })
    end
end)

-- Gamemode
local is_gamemode_active = false
local function toggle_gamemode()
    is_gamemode_active = not is_gamemode_active

    if is_gamemode_active then
        -- Disable eye candy
        hl.config({
            animations = { enabled = false },
            decoration = {
                rounding = 0,
                blur = { enabled = false },
                shadow = { enabled = false }
            },
            general = {
                gaps_in = 0,
                gaps_out = 0,
                border_size = 0,
            }
        })
        hl.exec_cmd("notify-send -a hyprconfig 'Gamemode On'")
    else
        -- Restore default settings
        hl.config({
            animations = { enabled = true },
            decoration = {
                rounding = qs.rounding,
                blur = { enabled = true },
                shadow = { enabled = true }
            },
            general = {
                gaps_in = qs.gaps_in,
                gaps_out = qs.gaps_out,
                border_size = qs.border_size,
            }
        })
        hl.exec_cmd("notify-send -a hyprconfig 'Gamemode Off'")
    end
end

hl.bind(qs.mainMod.." + F1", toggle_gamemode)

-- Persistent workspaces that follow you between monitors until they hold windows
local function is_free(id)
    local w = hl.get_workspace(id)
    -- if the workspace doesn't exist yet, Hyprland creates it on the current monitor anyway
    return w ~= nil and w.windows == 0 and not w.visible
end

local function goto_ws(id)
    return function()
        hl.dispatch(hl.dsp.focus({ workspace = id, on_current_monitor = is_free(id) }))
    end
end

local function move_to_ws(id)
    return function()
        if is_free(id) then
            local mon = hl.get_active_monitor()
            if mon then
                hl.dispatch(hl.dsp.workspace.move({ workspace = id, monitor = mon.name }))
            end
        end
        hl.dispatch(hl.dsp.window.move({ workspace = id }))
    end
end

local extra_keys = { [11] = "MINUS", [12] = "EQUAL" }
for i = 1, 12 do
    local key = extra_keys[i] or tostring(i % 10)
    hl.bind(qs.mainMod .. " + " .. key, goto_ws(i))
    hl.bind(qs.mainMod .. " + SHIFT + " .. key, move_to_ws(i))
end
