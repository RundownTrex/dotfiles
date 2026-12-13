-- Minimal lockscreen clock & date overlay for mpvpaper (DepartureMono Nerd Font)
local overlay = mp.create_osd_overlay("ass-events")
overlay.res_x = 0
overlay.res_y = 1080

-- Nerd Font lock glyph (U+F023, verified present in DepartureMono Nerd Font)
local LOCK_ICON = "\239\128\163"

local function update_clock()
    local time_str = os.date("%I:%M %p")
    local date_str = os.date("%A, %d %B %Y")

    -- ASS colors are &HBBGGRR&:
    -- #E0744C -> &H4C74E0& (warm terracotta accent)
    -- #FFFFFF -> &HFFFFFF&
    -- #C8CDD6 -> &HD6CDC8& (soft off-white)
    -- #1B1D24 -> &H241D1B& (soft dark halo for contrast over moving lines)
    local badge = "{\\an7\\pos(52,36)\\fnDepartureMono Nerd Font\\fs19\\fsp2\\bord1.5\\blur1.5\\shad2\\1c&H4C74E0&\\3c&H241D1B&\\3a&H50&\\4c&H000000&\\4a&H45&}"
        .. LOCK_ICON .. "  LOCKED"
    local clock = "{\\an7\\pos(48,64)\\fnDepartureMono Nerd Font\\fs76\\bord2\\blur2\\shad3\\1c&HFFFFFF&\\3c&H241D1B&\\3a&H55&\\4c&H000000&\\4a&H30&}"
        .. time_str
    local date = "{\\an7\\pos(52,150)\\fnDepartureMono Nerd Font\\fs22\\bord1.5\\blur1.5\\shad2\\1c&HD6CDC8&\\3c&H241D1B&\\3a&H50&\\4c&H000000&\\4a&H40&}"
        .. date_str

    overlay.data = badge .. "\n" .. clock .. "\n" .. date
    overlay:update()
end

update_clock()

local timer = mp.add_periodic_timer(1, update_clock)

mp.register_event("shutdown", function()
    if timer then
        timer:kill()
    end
    overlay:remove()
end)
