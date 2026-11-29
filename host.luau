-- Host half: the Code Tint settings page. It edits a draft tint and writes it to the
-- plugin's kv store on Apply; window.luau turns the stored tint into the sheet that paints
-- fenced code blocks, so every window applies it on its own.

local ui = tern.ui
local tint = require("./tint")

-- Starting point when kv has no tint. It stands in for the theme-accent default that
-- code-tint.css paints, so Reset has a concrete value to show.
local DEFAULT = { h = 222, s = 35, l = 14, a = 74 }

local function copy(t)
	return { h = t.h, s = t.s, l = t.l, a = t.a }
end

-- 24 dots, 15 degrees apart. The selected dot's z-index lifts it above its neighbours.
local function wheel(s)
	local dots = {}
	for i = 0, 23 do
		local degree = i * 15
		table.insert(dots, ui.el("div", {
			class = "ct-dot h" .. i .. (s.draft.h == degree and " on" or ""),
			title = degree .. "°",
			aria = "Hue " .. degree .. " degrees",
			attrs = { role = "button" },
			actions = { click = "hue=" .. degree },
		}))
	end
	-- The hue stepper rarely lands on a dot's multiple of 15; the hub names the exact hue.
	table.insert(dots, ui.el("div", { class = "ct-wheel-hub", text = s.draft.h .. "°" }))
	return ui.el("div", { class = "ct-wheel" }, dots)
end

local function view(s)
	local extra = {
		ui.text({ ui.span("Hue wheel", "strong") }),
		wheel(s),
		ui.text({ ui.span(tint.label(s.draft), "code") }),
	}
	if s.applied ~= nil then
		table.insert(extra, ui.el("div", { class = "ct-applied-row" }, {
			ui.el("div", { class = "ct-applied" }),
			ui.text({ ui.span("Applied ", "muted"), ui.span(tint.label(s.applied), "code") }),
		}))
	end

	return {
		main = ui.col({
			ui.node("prefs", {
				title = "Code Tint",
				pages = { { id = "tint", label = "Tint", icon = "palette" } },
				page = s.page,
				lead = "Recolors the background of Markdown fenced code blocks and tool panels. The terminal and inline code keep their own colors.",
				sections = {
					{ id = "color", title = "Color", rows = {
						{ id = "hue", label = "Hue", hint = "Pick a dot on the wheel, or step by 15 degrees.",
							changed = s.draft.h ~= DEFAULT.h, defaultLabel = DEFAULT.h .. "°",
							control = { k = "number", value = s.draft.h, min = 0, max = 359, step = 15, unit = "°" } },
						{ id = "saturation", label = "Saturation", hint = "How vivid the tint is.",
							changed = s.draft.s ~= DEFAULT.s, defaultLabel = DEFAULT.s .. "%",
							control = { k = "number", value = s.draft.s, min = 0, max = 100, step = 5, unit = "%" } },
						{ id = "lightness", label = "Lightness", hint = "How bright the block goes.",
							changed = s.draft.l ~= DEFAULT.l, defaultLabel = DEFAULT.l .. "%",
							control = { k = "number", value = s.draft.l, min = 0, max = 100, step = 5, unit = "%" } },
						{ id = "opacity", label = "Opacity", hint = "How much of the page shows through.",
							changed = s.draft.a ~= DEFAULT.a, defaultLabel = DEFAULT.a .. "%",
							control = { k = "number", value = s.draft.a, min = 0, max = 100, step = 5, unit = "%" } },
					} },
					{ id = "apply", title = "Apply", rows = {
						{ id = "apply", label = "Apply to all windows",
							hint = s.status or "Updates every fenced code block and tool panel in every window.",
							control = { k = "action", act = "apply", label = "Apply" } },
						{ id = "reset", label = "Theme default",
							hint = "Use the plugin's theme-accent tint again.",
							control = { k = "action", act = "reset", label = "Reset" } },
					} },
				},
			}, { ui.col(extra) }),
		}),
	}
end

tern.block.define("settings", {
	init = function(_cx, _args, saved)
		local applied = tint.parse(tern.kv.get("tint"))
		return {
			page = (saved and saved.page) or "tint",
			draft = applied and copy(applied) or copy(DEFAULT),
			applied = applied,
			status = nil,
			closed = false,
		}
	end,
	title = function()
		return "Code Tint"
	end,
	view = view,
	save = function(s)
		return { page = s.page }
	end,
	event = function(s, ev, cx)
		if ev.ev == "change" then
			local field = ({ hue = "h", saturation = "s", lightness = "l", opacity = "a" })[ev.item]
			if field then
				s.draft[field] = if ev.value == nil then DEFAULT[field] else ev.value
				s.status = nil
			end
			return
		end
		if ev.ev ~= "action" then
			return
		end
		if ev.act == "page" then
			s.page = ev.value
		elseif ev.act == "hue" then
			s.draft.h = tonumber(ev.value) or s.draft.h
			s.status = nil
		elseif ev.act == "apply" then
			tern.kv.set("tint", { h = s.draft.h, s = s.draft.s, l = s.draft.l, a = s.draft.a })
			s.applied = copy(s.draft)
			s.status = "Applied " .. tint.label(s.draft) .. "."
		elseif ev.act == "reset" then
			tern.kv.set("tint", nil)
			s.applied = nil
			s.draft = copy(DEFAULT)
			s.status = "Reset to the theme-accent default."
		elseif ev.act == "close" and ev.value == nil then
			s.closed = true
			cx:exit(0)
		end
	end,
	key = function(s, k, cx)
		if k.name == "escape" then
			s.closed = true
			cx:exit(0)
			return true
		end
		return false
	end,
})
