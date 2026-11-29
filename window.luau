-- Window half: turns the tint stored in tern.kv into the sheet that paints fenced code
-- blocks. Every window runs this, so an Apply reaches all of them at once.

local tint = require("./tint")

local last = nil

local function apply()
	local raw = tern.kv.get("tint")
	-- One signature covers the whole value, so a change to any field or a delete installs
	-- the sheet again, and an unchanged tint costs no CSS work.
	local sig = tern.json.encode(raw or false)
	if sig == last then
		return
	end
	last = sig
	local t = tint.parse(raw)
	-- Sheet names take letters, digits, _ and - only; Tern prefixes the plugin id itself.
	tern.css("tint", if t then tint.css(t) else "")
end

local function poll()
	-- Schedule first: an error in one pass must not end the loop.
	tern.timer(300, poll)
	apply()
end
tern.timer(0, poll)

tern.command({
	id = "settings",
	title = "Code Tint: Settings",
	group = "tern-code-tint",
	icon = "palette",
	run = function(cx)
		-- One settings pane: focus it if it's already open.
		for _, p in cx.session:panes() do
			if p.block == "code-tint.settings" then
				cx.layout:focus(p.pane)
				return
			end
		end
		if cx:new_block("code-tint.settings", nil, "beside") == nil then
			cx:toast("error", "Code Tint settings unavailable",
				"The plugin's host half isn't loaded. Try: tern plugin reload")
		end
	end,
})
