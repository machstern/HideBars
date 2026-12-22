-- HideBars: hides the bags bar, stance bar, pet bar and game menu (micro menu) bar.
-- /hidebars lists them; /hidebars <bags|menu|stance|pet> toggles one. Settings are per character.

local hider = CreateFrame("Frame")
hider:Hide()

local bars = {
	bags   = { name = "Bags bar",      frame = "BagsBar" },
	menu   = { name = "Game menu bar", frame = "MicroMenu" },
	stance = { name = "Stance bar",    frame = "StanceBar",    buttons = "StanceButton" },
	pet    = { name = "Pet bar",       frame = "PetActionBar", buttons = "PetActionButton" },
}
local order = { "bags", "menu", "stance", "pet" }

local db
local hooked, saved = {}, {}
local events = CreateFrame("Frame")

local function Apply(key)
	local info, hide = bars[key], db[key]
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
		print("|cff33ff99HideBars|r: /hidebars <bags|menu|stance|pet> toggles a bar")
		for _, k in ipairs(order) do
			print(format("   %s (%s): %s", bars[k].name, k, db[k] and "hidden" or "shown"))
		end
	end
end
