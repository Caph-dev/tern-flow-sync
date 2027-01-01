-- Styles tabs with an unseen finished alert by live position.
-- Waiting/failed/bell alerts have their own data-st icon marks, so the
-- :not(:has([data-st])) guard leaves only a finished alert for this look.
-- Note: the working spinner rotation is driven by pure CSS @keyframes in
-- light-glacier-type.css instead of updating :root via tern.css() every 16ms,
-- which previously invalidated styles across the entire document every frame.
local POLL_MS = 500

local last_finished = nil

local function build_finished(cx)
	if not cx or not cx.session then
		return ""
	end

	local current = nil
	for _, s in ipairs(cx.session:sessions()) do
		if s.current then
			current = s.id
			break
		end
	end
	if current == nil then
		return ""
	end

	local alerted = {}
	for _, p in ipairs(cx.session:panes()) do
		if p.alert and p.tab ~= nil then
			alerted[p.tab] = true
		end
	end

	local positions = {}
	for _, t in ipairs(cx.session:tabs()) do
		if t.session == current and alerted[t.id] and t.position then
			positions[#positions + 1] = t.position
		end
	end
	if #positions == 0 then
		return ""
	end
	table.sort(positions)

	local list = {}
	local onlist = {}
	for _, pos in ipairs(positions) do
		list[#list + 1] = string.format(
			".lay-rail #tabbar .tt:nth-child(%d):not(.working):not(:has(.tn-dk-c[data-st]))",
			pos
		)
		onlist[#onlist + 1] = string.format(
			".lay-rail #tabbar .tt:nth-child(%d).on:not(.working):not(:has(.tn-dk-c[data-st]))",
			pos
		)
	end
	local sel = ":is(" .. table.concat(list, ", ") .. ")"
	local onsel = ":is(" .. table.concat(onlist, ", ") .. ")"

	return table.concat({
		sel .. " {",
		"\tbackground: color-mix(in oklab, var(--ok) 8%, var(--tt-on));",
		"\tbox-shadow:",
		"\t\tinset 0 0 0 1px var(--l2),",
		"\t\t0 1px 2px light-dark(rgb(0 0 0 / 7%), transparent);",
		"\tcolor: var(--tt-ink-on);",
		"}",
		onsel .. " { background: var(--tt-on); }",
		sel .. " .sub { color: var(--ok-ink); font-weight: 600; }",
		sel .. " .sub::before { content: '已完成 · '; }",
	}, "\n")
end

local function update_finished(cx)
	local css = ""
	local ok = pcall(function()
		css = build_finished(cx)
	end)
	if not ok then
		css = ""
	end
	if css ~= last_finished then
		last_finished = css
		tern.css("finished-tabs", css)
	end
end

for _, ev in ipairs({
	"focus",
	"tab_created",
	"tab_closed",
	"pane_created",
	"pane_closed",
	"agent_finished",
	"agent_state",
	"command_finished",
}) do
	tern.on(ev, function(_, cx)
		update_finished(cx)
	end)
end

local function tick(cx)
	update_finished(cx)
	tern.timer(POLL_MS, tick)
end

tern.timer(10, tick)
