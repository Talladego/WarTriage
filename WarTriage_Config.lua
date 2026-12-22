----------------------------------------------------------------
-- WarTriage_Config
-- Native settings window, CustomUI / stock EA chrome.
----------------------------------------------------------------

WarTriage_Config = {}

local c_WIN = "WarTriageConfig"
local c_INFO = "WarTriageConfigInfo"
local c_SETTINGS = "WarTriageConfigSettings"
local c_TRIAGE = "WarTriageConfigTriage"

local DEFAULT_REZ_SAFETY_THRESHOLD = 90

local currentTab = "Settings"

local function EnsureSettings()
	WarTriage.Settings = WarTriage.Settings or {}
	return WarTriage.Settings
end

local function trimInput(input)
	if input == nil then
		return ""
	end
	local normalized = tostring(input)
	normalized = string.gsub(normalized, "^%s+", "")
	normalized = string.gsub(normalized, "%s+$", "")
	return normalized
end

local function ReadNumber(windowName, fallback)
	if not DoesWindowExist(windowName) then
		return fallback
	end
	local text = TextEditBoxGetText(windowName)
	local n = tonumber(text)
	if n == nil and type(text) == "wstring" then
		if type(WStringToString) == "function" then
			n = tonumber(WStringToString(text))
		else
			n = tonumber(tostring(text))
		end
	end
	if n == nil then
		return fallback
	end
	return n
end

local function FillNumber(windowName, value)
	if DoesWindowExist(windowName) then
		TextEditBoxSetText(windowName, towstring(tostring(value)))
	end
end

local function clampNumber(value, minVal, maxVal, fallback)
	value = tonumber(value)
	if value == nil then
		return fallback
	end
	if value < minVal then
		return minVal
	end
	if value > maxVal then
		return maxVal
	end
	return value
end

local function getInfoTabText()
	return table.concat({
		"WarTriage helps healers decide who to target next, reducing target switching without replacing judgement.",
		"",
		"It creates a macro for your hotbar. Clicking it targets the player most in need of heals.",
		"Auto-Target Self / Own Party optionally uses direct target events for yourself and party members, which can remove the need for the macro during normal party play.",
		"",
		"The macro icon glows when a new player needs attention. Lower health produces a stronger glow level.",
		"Ctrl+click the WarTriage macro on your hotbar to enable or disable the addon.",
		"",
		"Only players within healing range are considered, and a limited line-of-sight check is performed.",
		"Direct auto-targeting does not apply to non-party warband or scenario players; those still use the macro path.",
		"",
		"The Settings tab enables or disables features. The Triage tab sets the hurt threshold and rez safety threshold, and shows the current smart recommendation.",
		"WarTriage picks the ally with the greatest healing need from health, recent damage, projected health, and recovery. Role is only a last-resort tiebreak.",
		"Manual Target Lock still holds a player you selected, including during emergencies.",
	}, "\n")
end

local function copySettingsTable(source, destination)
	for key in pairs(destination) do
		if source[key] == nil then
			destination[key] = nil
		end
	end

	for key, value in pairs(source) do
		if type(value) == "table" then
			local target = destination[key]
			if type(target) ~= "table" then
				target = {}
				destination[key] = target
			end
			copySettingsTable(value, target)
		else
			destination[key] = value
		end
	end
end

function WarTriage_Config.RefreshTriageDisplay()
	if not DoesWindowExist(c_TRIAGE) then
		return
	end
	local status = nil
	if WarTriage and type(WarTriage.GetTriageStatus) == "function" then
		status = WarTriage.GetTriageStatus()
	end
	status = status or {}
	local recommended = status.name or "None"
	if status.archeType and status.archeType ~= "" and recommended ~= "None" then
		recommended = recommended .. " (" .. status.archeType .. ")"
	end
	LabelSetText(c_TRIAGE .. "RecommendedValue", towstring(recommended))
	LabelSetText(c_TRIAGE .. "HealthValue", towstring(status.health or "-"))
	LabelSetText(c_TRIAGE .. "ProjectedValue", towstring(status.projected or "-"))
	LabelSetText(c_TRIAGE .. "ConditionValue", towstring(status.condition or "Idle"))
	LabelSetText(c_TRIAGE .. "ReasonValue", towstring(status.reason or "Waiting for a recommendation"))
	LabelSetText(c_TRIAGE .. "RezValue", towstring(status.rezStatus or "None"))
end

local function ShowTab(tabName)
	currentTab = tabName
	if DoesWindowExist(c_INFO) then
		WindowSetShowing(c_INFO, tabName == "Info")
	end
	if DoesWindowExist(c_SETTINGS) then
		WindowSetShowing(c_SETTINGS, tabName == "Settings")
	end
	if DoesWindowExist(c_TRIAGE) then
		WindowSetShowing(c_TRIAGE, tabName == "Triage")
	end
	if DoesWindowExist(c_WIN .. "TabButtonsInfo") then
		ButtonSetPressedFlag(c_WIN .. "TabButtonsInfo", tabName == "Info")
		ButtonSetPressedFlag(c_WIN .. "TabButtonsSettings", tabName == "Settings")
		ButtonSetPressedFlag(c_WIN .. "TabButtonsTriage", tabName == "Triage")
	end
end

function WarTriage_Config.UpdateFromSettings()
	local s = EnsureSettings()
	if WarTriage.NormalizeSettings then
		WarTriage.NormalizeSettings()
		s = WarTriage.Settings
	end
	ButtonSetPressedFlag(c_SETTINGS .. "EnabledButton", s.enabled == true)
	ButtonSetPressedFlag(c_SETTINGS .. "LosCheckButton", s.losCheck == true)
	ButtonSetPressedFlag(c_SETTINGS .. "RangeCheckButton", s.rangeCheck == true)
	ButtonSetPressedFlag(c_SETTINGS .. "OwnPartyOnlyButton", s.ownPartyOnly == true)
	ButtonSetPressedFlag(c_SETTINGS .. "IgnoreDeadButton", s.ignoreDead == true)
	ButtonSetPressedFlag(c_SETTINGS .. "IgnoreIgnoredPlayersButton", s.ignoreIgnoredPlayers == true)
	ButtonSetPressedFlag(c_SETTINGS .. "FavorFriendsButton", s.favorFriends == true)
	ButtonSetPressedFlag(c_SETTINGS .. "GlowEffectsButton", s.glowEffects == true)
	ButtonSetPressedFlag(c_SETTINGS .. "AutoTargetOwnPartyButton", s.autoTargetOwnParty == true)
	ButtonSetPressedFlag(c_SETTINGS .. "ManualLockButton", s.manualOverride == true)
	FillNumber(c_SETTINGS .. "ManualLockDurationEdit", s.manualOverrideDuration)

	FillNumber(c_TRIAGE .. "HurtThresholdEdit", s.hurtThreshold)
	FillNumber(c_TRIAGE .. "RezSafetyEdit", s.rezSafetyThreshold)
	WarTriage_Config.RefreshTriageDisplay()
end

function WarTriage_Config.ApplyCurrent()
	local s = EnsureSettings()
	s.enabled = ButtonGetPressedFlag(c_SETTINGS .. "EnabledButton") == true
	s.losCheck = ButtonGetPressedFlag(c_SETTINGS .. "LosCheckButton") == true
	s.rangeCheck = ButtonGetPressedFlag(c_SETTINGS .. "RangeCheckButton") == true
	s.ownPartyOnly = ButtonGetPressedFlag(c_SETTINGS .. "OwnPartyOnlyButton") == true
	s.ignoreDead = ButtonGetPressedFlag(c_SETTINGS .. "IgnoreDeadButton") == true
	s.ignoreIgnoredPlayers = ButtonGetPressedFlag(c_SETTINGS .. "IgnoreIgnoredPlayersButton") == true
	s.favorFriends = ButtonGetPressedFlag(c_SETTINGS .. "FavorFriendsButton") == true
	s.glowEffects = ButtonGetPressedFlag(c_SETTINGS .. "GlowEffectsButton") == true
	s.autoTargetOwnParty = ButtonGetPressedFlag(c_SETTINGS .. "AutoTargetOwnPartyButton") == true
	s.manualOverride = ButtonGetPressedFlag(c_SETTINGS .. "ManualLockButton") == true
	s.manualOverrideDuration = clampNumber(
		ReadNumber(c_SETTINGS .. "ManualLockDurationEdit", s.manualOverrideDuration),
		0,
		600,
		tonumber(s.manualOverrideDuration) or 4
	)
	s.hurtThreshold = clampNumber(
		ReadNumber(c_TRIAGE .. "HurtThresholdEdit", s.hurtThreshold),
		1,
		100,
		tonumber(s.hurtThreshold) or 100
	)
	s.rezSafetyThreshold = clampNumber(
		ReadNumber(c_TRIAGE .. "RezSafetyEdit", s.rezSafetyThreshold),
		0,
		100,
		tonumber(s.rezSafetyThreshold) or DEFAULT_REZ_SAFETY_THRESHOLD
	)

	if WarTriage.NormalizeSettings then
		WarTriage.NormalizeSettings()
	end
	WarTriage.CheckCareer()
	WarTriage.RegisterEventHandlers(WarTriage.Settings.enabled)
	if WarTriage.RefreshState then
		WarTriage.RefreshState.playersDirty = true
		WarTriage.RefreshState.transientDirty = true
		WarTriage.RefreshState.targetDirty = true
		WarTriage.RefreshState.nextPlayersSnapshotTime = 0
		WarTriage.RefreshState.nextTransientRefreshTime = 0
		WarTriage.RefreshState.nextTargetRefreshTime = 0
	end
	WarTriage.RefreshMacroButtonAppearance()
end

function WarTriage_Config.ResetToDefaults()
	if not WarTriage.Settings then
		WarTriage.Settings = {}
	end

	copySettingsTable(WarTriage.DefaultSettings, WarTriage.Settings)
	WarTriage.CheckCareer()
	WarTriage.RegisterEventHandlers(WarTriage.Settings.enabled)
	WarTriage.RefreshMacroButtonAppearance()

	if WarTriage.RefreshState then
		WarTriage.RefreshState.playersDirty = true
		WarTriage.RefreshState.transientDirty = true
		WarTriage.RefreshState.targetDirty = true
		WarTriage.RefreshState.nextPlayersSnapshotTime = 0
		WarTriage.RefreshState.nextTransientRefreshTime = 0
		WarTriage.RefreshState.nextTargetRefreshTime = 0
	end

	WarTriage_Config.UpdateFromSettings()
	WarTriage.Print("Settings reset to defaults.")
end

function WarTriage_Config.Initialize()
	local version = (WarTriage.Settings and WarTriage.Settings.version) or "3.11"
	LabelSetText(c_WIN .. "TitleBarText", L"WarTriage v" .. towstring(string.format("%.2f", tonumber(version) or 3.11)))

	ButtonSetText(c_WIN .. "TabButtonsInfo", L"Info")
	ButtonSetText(c_WIN .. "TabButtonsSettings", L"Settings")
	ButtonSetText(c_WIN .. "TabButtonsTriage", L"Triage")

	LabelSetText(c_INFO .. "Title", L"Info")
	LabelSetText(c_INFO .. "Body", towstring(getInfoTabText()))

	LabelSetText(c_SETTINGS .. "Title", L"Settings")
	LabelSetText(c_SETTINGS .. "EnabledLabel", L"Enabled")
	LabelSetText(c_SETTINGS .. "LosCheckLabel", L"Check Line-of-Sight")
	LabelSetText(c_SETTINGS .. "RangeCheckLabel", L"Check Range")
	LabelSetText(c_SETTINGS .. "OwnPartyOnlyLabel", L"Own Party Only")
	LabelSetText(c_SETTINGS .. "IgnoreDeadLabel", L"Ignore Dead")
	LabelSetText(c_SETTINGS .. "IgnoreIgnoredPlayersLabel", L"Skip Ignored Players")
	LabelSetText(c_SETTINGS .. "FavorFriendsLabel", L"Favor Friends (25% HP Bias)")
	LabelSetText(c_SETTINGS .. "GlowEffectsLabel", L"Glow Effects")
	LabelSetText(c_SETTINGS .. "AutoTargetOwnPartyLabel", L"Auto-Target Self / Own Party")
	LabelSetText(c_SETTINGS .. "ManualLockLabel", L"Manual Target Lock")
	LabelSetText(c_SETTINGS .. "ManualLockDurationLabel", L"Manual lock duration (seconds)")
	ButtonSetCheckButtonFlag(c_SETTINGS .. "EnabledButton", true)
	ButtonSetCheckButtonFlag(c_SETTINGS .. "LosCheckButton", true)
	ButtonSetCheckButtonFlag(c_SETTINGS .. "RangeCheckButton", true)
	ButtonSetCheckButtonFlag(c_SETTINGS .. "OwnPartyOnlyButton", true)
	ButtonSetCheckButtonFlag(c_SETTINGS .. "IgnoreDeadButton", true)
	ButtonSetCheckButtonFlag(c_SETTINGS .. "IgnoreIgnoredPlayersButton", true)
	ButtonSetCheckButtonFlag(c_SETTINGS .. "FavorFriendsButton", true)
	ButtonSetCheckButtonFlag(c_SETTINGS .. "GlowEffectsButton", true)
	ButtonSetCheckButtonFlag(c_SETTINGS .. "AutoTargetOwnPartyButton", true)
	ButtonSetCheckButtonFlag(c_SETTINGS .. "ManualLockButton", true)

	LabelSetText(c_TRIAGE .. "Title", L"Triage")
	LabelSetText(c_TRIAGE .. "Info", L"Smart triage chooses the ally with the greatest healing need. Current Triage is read-only.")
	LabelSetText(c_TRIAGE .. "HurtThresholdLabel", L"Only target players below this health %")
	LabelSetText(c_TRIAGE .. "RezSafetyLabel", L"Rez safety threshold (%)")
	LabelSetText(c_TRIAGE .. "CurrentTitle", L"Current Triage")
	LabelSetText(c_TRIAGE .. "RecommendedLabel", L"Recommended")
	LabelSetText(c_TRIAGE .. "HealthLabel", L"Health")
	LabelSetText(c_TRIAGE .. "ProjectedLabel", L"Projected")
	LabelSetText(c_TRIAGE .. "ConditionLabel", L"Condition")
	LabelSetText(c_TRIAGE .. "ReasonLabel", L"Reason")
	LabelSetText(c_TRIAGE .. "RezLabel", L"Resurrection")
	WarTriage_Config.RefreshTriageDisplay()

	ButtonSetText(c_WIN .. "ResetButton", L"Reset Defaults")
	ButtonSetText(c_WIN .. "OkayButton", L"Okay")
	ButtonSetText(c_WIN .. "ApplyButton", L"Apply")
	ButtonSetText(c_WIN .. "CancelButton", L"Cancel")

	ShowTab(currentTab)
	WarTriage_Config.UpdateFromSettings()
end

function WarTriage_Config.OnShown()
	if type(WindowUtils) == "table" and type(WindowUtils.OnShown) == "function" then
		WindowUtils.OnShown()
	end
	ShowTab(currentTab)
	WarTriage_Config.UpdateFromSettings()
end

local function EnsureConfigWindow()
	if type(DoesWindowExist) ~= "function" or not DoesWindowExist(c_WIN) then
		if type(CreateWindow) == "function" then
			CreateWindow(c_WIN, false)
		end
	end
	if type(DoesWindowExist) ~= "function" or not DoesWindowExist(c_WIN) then
		if WarTriage.Print then
			WarTriage.Print(L"Config window is not available.")
		end
		return false
	end
	return true
end

function WarTriage_Config.Open()
	if not EnsureConfigWindow() then
		return
	end
	WindowSetShowing(c_WIN, true)
	ShowTab(currentTab)
	WarTriage_Config.UpdateFromSettings()
end

function WarTriage_Config.Show()
	if not EnsureConfigWindow() then
		return
	end
	if type(WindowUtils) == "table" and type(WindowUtils.ToggleShowing) == "function" then
		WindowUtils.ToggleShowing(c_WIN)
		return
	end
	WindowSetShowing(c_WIN, not WindowGetShowing(c_WIN))
end

function WarTriage_Config.OnOkay()
	WarTriage_Config.ApplyCurrent()
	WindowSetShowing(c_WIN, false)
end

function WarTriage_Config.OnApply()
	WarTriage_Config.ApplyCurrent()
	WarTriage_Config.UpdateFromSettings()
end

function WarTriage_Config.OnCancel()
	WindowSetShowing(c_WIN, false)
end

function WarTriage_Config.OnTabInfo()
	ShowTab("Info")
end

function WarTriage_Config.OnTabSettings()
	ShowTab("Settings")
end

function WarTriage_Config.OnTabTriage()
	ShowTab("Triage")
end

function WarTriage_Config.OnToggleEnabled()
	EA_LabelCheckButton.Toggle()
end

function WarTriage_Config.OnToggleLosCheck()
	EA_LabelCheckButton.Toggle()
end

function WarTriage_Config.OnToggleRangeCheck()
	EA_LabelCheckButton.Toggle()
end

function WarTriage_Config.OnToggleOwnPartyOnly()
	EA_LabelCheckButton.Toggle()
end

function WarTriage_Config.OnToggleIgnoreDead()
	EA_LabelCheckButton.Toggle()
end

function WarTriage_Config.OnToggleIgnoreIgnoredPlayers()
	EA_LabelCheckButton.Toggle()
end

function WarTriage_Config.OnToggleFavorFriends()
	EA_LabelCheckButton.Toggle()
end

function WarTriage_Config.OnToggleGlowEffects()
	EA_LabelCheckButton.Toggle()
end

function WarTriage_Config.OnToggleAutoTargetOwnParty()
	EA_LabelCheckButton.Toggle()
end

function WarTriage_Config.OnToggleManualLock()
	EA_LabelCheckButton.Toggle()
end

function WarTriage_Config.Slash(input)
	local trimmedInput = trimInput(input)
	local command = string.lower(trimmedInput)
	if command == "help" then
		WarTriage.PrintSlashHelp()
		return
	elseif command == "settings" or command == "status" or command == "info" then
		WarTriage.PrintSettings()
		return
	elseif command == "toggle" then
		WarTriage.ToggleEnabled()
		return
	elseif command == "buffs" then
		WarTriage.PrintTargetEffects()
		return
	elseif command == "trace" or string.find(command, "^trace%s+") then
		local traceAction = string.lower(trimInput(string.gsub(trimmedInput, "^trace", "", 1)))
		if traceAction == "" or traceAction == "status" then
			if WarTriage.Settings.traceLogging then
				local count = WarTriage.TraceState and WarTriage.TraceState.entries and #WarTriage.TraceState.entries or 0
				WarTriage.Print("Trace logging is enabled (in-memory, " .. tostring(count) .. " entries).")
			else
				WarTriage.Print("Trace logging is disabled.")
			end
		elseif traceAction == "on" then
			WarTriage.SetTraceLoggingEnabled(true)
		elseif traceAction == "off" then
			WarTriage.SetTraceLoggingEnabled(false)
		elseif traceAction == "dump" then
			WarTriage.DumpTraceLog()
		elseif traceAction == "clear" then
			WarTriage.ClearTraceLog()
		else
			WarTriage.Print("Usage: /wt trace on|off|status|dump|clear")
		end
		return
	end

	WarTriage_Config.Show()
end
