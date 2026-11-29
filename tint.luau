--!strict
-- Shared by both halves: the tint's shape, the one place raw kv data is validated, and
-- the CSS it becomes.

export type Tint = { h: number, s: number, l: number, a: number }

local tint = {}

local function whole(raw: number, lo: number, hi: number): number
	return math.max(lo, math.min(hi, math.floor(raw + 0.5)))
end

-- The kv boundary: anything can be on disk. A tint is four finite numbers, clamped and
-- rounded to what the page and the CSS can carry.
function tint.parse(raw: any): Tint?
	if type(raw) ~= "table" then
		return nil
	end
	for _, key in { "h", "s", "l", "a" } do
		local v = raw[key]
		if type(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then
			return nil
		end
	end
	return {
		h = whole(raw.h, 0, 359),
		s = whole(raw.s, 0, 100),
		l = whole(raw.l, 0, 100),
		a = whole(raw.a, 0, 100),
	}
end

-- The hsl() text, for the page and for CSS alike.
function tint.label(t: Tint): string
	return string.format("hsl(%d %d%% %d%% / %d%%)", t.h, t.s, t.l, t.a)
end

-- The window's sheet: the code block and tool panel tint, plus the applied swatch on the
-- settings page. Tool run bodies read `--run-bg` before `--code-bg`, so they need it named.
function tint.css(t: Tint): string
	local color = tint.label(t)
	return string.format(
		".sf-md .md .code, .sf-tool { --code-bg: %s; }\n.sf-tool [data-role='omp.run'] { --run-bg: %s; }\n.sf-main[data-surface='plugin.code-tint.settings'] { --ct-applied: %s; }\n",
		color, color, color
	)
end

return tint
