-- HideBars: hides the bags bar, game menu (micro menu) bar, stance bar, pet bar and XP bar.
-- /hidebars lists them; /hidebars <bags|menu|stance|pet|xp> toggles one. Settings are per character.

local hider = CreateFrame("Frame")
hider:Hide()

local db
local hooked, saved = {}, {}
local events = CreateFrame("Frame")

-- XP bar: its container also shows reputation and sits in Edit Mode's layout next to the
-- secure action bars, so the bar is made invisible and unclickable instead of hidden.
local function UpdateXPBar(container)
	local xp = StatusTrackingBarInfo.BarsEnum.Experience
	local hide = db.xp
	local bar = container.bars and container.bars[xp]
	if bar then
		bar:SetAlpha(hide and 0 or 1)
		bar:EnableMouse(not hide)
		if bar.ExhaustionTick then bar.ExhaustionTick:EnableMouse(not hide) end
	end
	-- The border art goes too, but only while this container is the one showing XP.
	local art = (hide and container.shownBarIndex == xp) and 0 or 1
	if container.BarFrameTexture then container.BarFrameTexture:SetAlpha(art) end
	if container.HorizontalDividersPool then
		for divider in container.HorizontalDividersPool:EnumerateActive() do
			divider:SetAlpha(art)
		end
	end
end

local function ApplyXP(hide)
	local manager = StatusTrackingBarManager
	if not (manager and manager.barContainers and StatusTrackingBarInfo) then return end
	if not hide and not saved.xp then return end
	if not hooked[manager] then
		hooked[manager] = true
		for _, container in ipairs(manager.barContainers) do
			local function update() if db.xp then UpdateXPBar(container) end end
			for _, method in ipairs({ "ApplyPendingBarToShow", "UpdateDividers" }) do
				if container[method] then hooksecurefunc(container, method, update) end
			end
			if container.FadeInAnimation then
				container.FadeInAnimation:HookScript("OnFinished", function() C_Timer.After(0, update) end)
			end
		end
	end
	for _, container in ipairs(manager.barContainers) do
		UpdateXPBar(container)
	end
	saved.xp = hide or nil
end

local bars = {
	bags   = { name = "Bags bar",      frame = "BagsBar" },
	menu   = { name = "Game menu bar", frame = "MicroMenu" },
	stance = { name = "Stance bar",    frame = "StanceBar",    buttons = "StanceButton" },
	pet    = { name = "Pet bar",       frame = "PetActionBar", buttons = "PetActionButton" },
	xp     = { name = "XP bar",        apply = ApplyXP },
}
local order = { "bags", "menu", "stance", "pet", "xp" }

local function Apply(key)
	local info, hide = bars[key], db[key]
	if info.apply then return info.apply(hide) end
	local bar = _G[info.frame]
	if not bar then return end

	if info.buttons then
		-- Stance and pet bars hold secure buttons. Moving the buttons into a hidden frame
		-- hides them without fighting Edit Mode over the bar, and their keybinds still work.
		if hide and not saved[key] then
			local s = { mouse = bar:IsMouseEnabled(), alpha = bar:GetAlpha(), parents = {} }
			for i = 1, 10 do
				local button = _G[info.buttons .. i]
				if button then
					s.parents[button] = button:GetParent()
					button:SetParent(hider)
				end
			end
			bar:EnableMouse(false)
			bar:SetAlpha(0)
			saved[key] = s
		elseif not hide and saved[key] then
			local s = saved[key]
			for button, parent in pairs(s.parents) do
				button:SetParent(parent)
			end
			bar:EnableMouse(s.mouse)
			bar:SetAlpha(s.alpha)
			saved[key] = nil
		end
	elseif hide then
		-- Bags bar and micro menu: hide them, and hide them again whenever the game shows them.
		if not hooked[bar] then
			hooked[bar] = true
			bar:HookScript("OnShow", function(self)
				if not db[key] then return end
				if InCombatLockdown() and self:IsProtected() then
					events:RegisterEvent("PLAYER_REGEN_ENABLED")
				else
					self:Hide()
				end
			end)
		end
		bar:Hide()
		saved[key] = true
	elseif saved[key] then
		bar:Show()
		saved[key] = nil
	end
end

-- Returns false when in combat; the change is then made once combat ends.
local function Refresh()
	if InCombatLockdown() then
		events:RegisterEvent("PLAYER_REGEN_ENABLED")
		return false
	end
	for _, key in ipairs(order) do
		Apply(key)
	end
	return true
end

events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(self, event)
	if event == "PLAYER_LOGIN" then
		HideBarsDB = HideBarsDB or {}
		db = HideBarsDB
		for key in pairs(bars) do
			if db[key] == nil then db[key] = true end
		end
	else
		self:UnregisterEvent("PLAYER_REGEN_ENABLED")
	end
	Refresh()
end)

SLASH_HIDEBARS1 = "/hidebars"
SLASH_HIDEBARS2 = "/hbars"
SlashCmdList.HIDEBARS = function(msg)
	if not db then return end
	local key = strlower(strtrim(msg or ""))
	if bars[key] then
		db[key] = not db[key]
		local now = Refresh()
		print(format("|cff33ff99HideBars|r: %s %s%s", bars[key].name,
			db[key] and "hidden" or "shown", now and "" or " after combat"))
	else
		print("|cff33ff99HideBars|r: /hidebars <bags|menu|stance|pet|xp> toggles a bar")
		for _, k in ipairs(order) do
			print(format("   %s (%s): %s", bars[k].name, k, db[k] and "hidden" or "shown"))
		end
	end
end
