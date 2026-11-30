-- Border colours from the shared TV theme (~/.config/hyprtv/theme.json), opt-in: see docs/theme.md.
-- bin/hyprtv-theme-sync turns the theme into ~/.config/hypr/generated/theme-borders.lua, a table of data.
-- It is loaded here in an empty environment (it can't call anything) and every value is checked.
-- No file, no io library or a bad value: nothing is set, so modules/general.lua's colours stay.
-- Must be required after modules.general.

local function read_generated()
    if type(io) ~= "table" or type(io.open) ~= "function" then
        return nil
    end
    local base = os.getenv("XDG_CONFIG_HOME")
    if base == nil or base == "" then
        base = (os.getenv("HOME") or "") .. "/.config"
    end
    local path = base .. "/hypr/generated/theme-borders.lua"
    local f = io.open(path, "r")
    if not f then
        return nil
    end
    local src = f:read("a")
    f:close()
    local chunk = load(src, "@" .. path, "t", {})
    if not chunk then
        return nil
    end
    local ok, t = pcall(chunk)
    if ok and type(t) == "table" then
        return t
    end
    return nil
end

local function valid(c)
    return type(c) == "string" and c:match("^rgba%(%x%x%x%x%x%x%x%x%)$") ~= nil
end

local t = read_generated()
if t then
    local col = {}
    if valid(t.active_border) then col.active_border = t.active_border end
    if valid(t.inactive_border) then col.inactive_border = t.inactive_border end
    if next(col) ~= nil then
        hl.config({ general = { col = col } })
    end
end
