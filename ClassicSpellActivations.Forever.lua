local addonName, ns = ...

local f = CreateFrame("Frame", "ClassicSpellActivations") --, UIParent)

f:SetScript("OnEvent", function(self, event, ...)
    return self[event](self, event, ...)
end)

local APILevel = math.floor(select(4,GetBuildInfo())/10000)

local UnitGUID = UnitGUID
local bit_band = bit.band
local CombatLogGetCurrentEventInfo = CombatLogGetCurrentEventInfo
local AFFILIATION_MINE = COMBATLOG_OBJECT_AFFILIATION_MINE
local _, class = UnitClass("player")
ns.configs = {}

local procCombatLog
local registeredFrames = {}
local activations = {}

local GetSpellName = C_Spell.GetSpellName

local LocalizedOverpower = GetSpellName(7384)
local LocalizedRevenge = GetSpellName(6572)
local LocalizedRampage = GetSpellName(29801)
local LocalizedSlam = GetSpellName(1464)
local LocalizedRiposte = GetSpellName(14251)
local LocalizedCounterattack = GetSpellName(19306)
-- local LocalizedExecute = GetSpellName(20662)
-- local LocalizedShadowBolt = GetSpellName(686)
local LocalizedMongooseBite = GetSpellName(1495)
local LocalizedEarthShock = GetSpellName(8042)
local LocalizedFlameShock = GetSpellName(8050)
local LocalizedFrostShock = GetSpellName(8056)
local LBG
local LCG
local LibCustomGlow = LibStub("LibCustomGlow-1.0")
local db

local spellNamesByID = {}
local reverseSpellRanks = {}
local function AddSpellName(name, ...)
    local ranks = { ... }
    local numArgs = #ranks
    for i=1, #ranks do
        local spellID = select(i, ...)
        spellNamesByID[spellID] = name
    end
    reverseSpellRanks[name] = ranks
end
-- Wrath
-- Priest: Serendipity
-- Druid: Predatory Swiftness, Eclipses
-- DK: Frost procs

AddSpellName("VictoryRush", 402927 ) -- 402927 = Forever, 34428, -- TBC
AddSpellName("Overpower", 11585, 11584, 7887, 7384 ) -- 7384 - only Wrath rank
AddSpellName("Rampage", 30033, 30030, 29801 ) -- TBC only
AddSpellName("Slam", 1464, 8820, 11604, 11605, 25241, 25242, 47474, 47475)

AddSpellName("Riposte", 14251 )
AddSpellName("Counterattack", 27067, 20910, 20909, 19306 )
AddSpellName("KillCommand", 34026 )
AddSpellName("MongooseBite", 36916, 14271, 14270, 14269, 1495 )

AddSpellName("FrostShock", 49236, 49235, 25464, 10473, 10472, 8058, 8056)
AddSpellName("FlameShock", 49233, 49232, 29228, 25457, 10448, 10447, 8053, 8052, 8050)
AddSpellName("EarthShock", 49231, 49230, 25454, 10414, 10413, 10412, 8046, 8045, 8044, 8042)

AddSpellName("HammerOfWrath", 48806, 48805, 27180, 24239, 24274, 24275)
AddSpellName("Exorcism", 48801, 48800, 27138, 10314, 10313, 10312, 5615, 5614, 879)
AddSpellName("DivineStorm", 53385)

AddSpellName("ShadowBolt", 47809, 47808, 27209, 25307, 11661, 11660, 11659, 7641, 1106, 1088, 705, 695, 686)
AddSpellName("Incinerate", 47838, 47837, 32231, 29722)

AddSpellName("Execute", 47471, 47470, 25236, 25234, 20662, 20661, 20660, 20658, 5308)
AddSpellName("Revenge", 57823, 30357, 25288, 25269, 11601, 11600, 7379, 6574, 6572)
AddSpellName("ShieldSlam", 47488, 47487, 30356, 25258, 23925, 23924, 23923, 23922)

AddSpellName("ArcaneMissiles", 42846, 42843, 38704, 38699, 27075, 25345, 10212, 10211, 8417, 8416, 5145, 5144, 5143)
AddSpellName("FrostBolt", 42842, 42841, 38697, 27072, 27071, 25304, 10181, 10180, 10179, 8408, 8407, 8406, 7322, 837, 205, 116)
AddSpellName("IceLance", 42914, 42913, 30455)
AddSpellName("FrostfireBolt", 47610, 44614, 401502 ) -- 401502 - SoD rune
AddSpellName("SpellfrostBolt", 412532 ) -- SoD Rune
AddSpellName("Fireball", 42833, 42832, 38692, 27070, 25306, 10151, 10150, 10149, 10148, 8402, 8401, 8400, 3140, 145, 143, 133)
AddSpellName("Pyroblast", 42891, 42890, 33938, 27132, 18809, 12526, 12525, 12524, 12523, 12522, 12505, 11366)
AddSpellName("Flamestrike", 42926, 42925, 27086, 10216, 10215, 8423, 8422, 2121, 2120)

AddSpellName("FlashOfLight", 48785, 48784, 27137, 19943, 19942, 19941, 19940, 19939, 19750)
AddSpellName("DrainSoul", 47855, 27217, 11675, 8289, 8288, 1120)
AddSpellName("SoulFire", 47825, 47824, 30545, 27211, 17924, 6353)

AddSpellName("Starfire", 48465, 48464, 26986, 25298, 9876, 9875, 8951, 8950, 8949, 2912)
AddSpellName("Wrath", 48461, 48459, 26985, 26984, 9912, 8905, 6780, 5180, 5179, 5178, 5177, 5176)
AddSpellName("GreaterHeal", 48063, 48062, 25314, 25213, 25210, 10965, 10964, 10963, 2060)
AddSpellName("HealingTouchSoD", 25297, 9889, 9888, 9758, 8903, 6778, 5189, 5188, 5187, 5186, 5185)

AddSpellName("HowlingBlast", 51411, 51410, 51409, 49184)
AddSpellName("FrostStrike", 55268, 51419, 51418, 51417, 51416, 49143)

AddSpellName("ChainLightning", 408484, 408482, 408481, 408479, 10605, 2860, 930, 421)
AddSpellName("ChainHeal", 416246, 416245, 416244, 10623, 10622, 1064)
AddSpellName("LavaBurst", 408490)

AddSpellName("FlashHeal", 48071, 48070, 25235, 25233, 10917, 10916, 10915, 9474, 9473, 9472, 2061)
AddSpellName("Smite", 48123, 48122, 25364, 25363, 10934, 10933, 6060, 1004, 984, 598, 591, 585)

local function OnAuraStateChange(conditionFunc, actions)
    local state = -1
    return function()
        local name, _, count, _, duration, expirationTime = conditionFunc()
        local newState = name ~= nil
        if newState ~= state then
            actions(newState, duration, expirationTime)
            state = newState
        end
    end
end

f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("COOLDOWN_VIEWER_DATA_LOADED")
-- f:RegisterEvent("PLAYER_LOGIN")
function f:ADDON_LOADED(event, loadedAddon)
    if loadedAddon ~= addonName then return end

    -- if class == "WARRIOR" or class == "ROGUE" or class == "HUNTER" or class == "WARLOCK" or class == "PALADIN" or class == "SHAMAN" then
    if true then
        self:RegisterEvent("SPELLS_CHANGED")
        self:SPELLS_CHANGED()

        self:RegisterEvent("UPDATE_BONUS_ACTIONBAR")
        -- In case of button swaps for macros it goes like
        -- ACTIONBAR_SLOT_CHANGED 77
        -- ACTIONBAR_SLOT_CHANGED 78
        -- ACTIONBAR_UPDATE_COOLDOWN -- UPDATE_COOLDOWN always finishing the chain of button updates
        -- So only when detecting this pattern buttons are reactivated. Because normal ACTIONBAR_UPDATE_COOLDOWN happens all the time
        self:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
        self:RegisterEvent("ACTIONBAR_UPDATE_COOLDOWN")

        local bars = {"ActionButton","MultiBarBottomLeftButton","MultiBarBottomRightButton","MultiBarLeftButton","MultiBarRightButton"}
        for _,bar in ipairs(bars) do
            for i = 1,12 do
                local btn = _G[bar..i]
                self:RegisterForActivations(btn)
            end
        end

        if ActionButton_UpdateOverlayGlow then
            hooksecurefunc("ActionButton_UpdateOverlayGlow", function(self)
                ns.UpdateOverlayGlowLCG(self)
            end)
        end


        -- SavedVariables setup with defaults
        local defaults = {
            overpowerOnDodge = false
        }

        ClassicSpellActivationsDB = ClassicSpellActivationsDB or {}
        db = ClassicSpellActivationsDB
        for k,v in pairs(defaults) do
            if db[k] == nil then db[k] = v end
        end
        self:RegisterEvent("PLAYER_LOGOUT")
        self.PLAYER_LOGOUT = function(self)
            for k, v in pairs(defaults) do
                if db[k] == v then db[k] = nil end
            end
        end
        -------

        local category = f:CreateSettings(addonName, db)
        SLASH_CLASSICSPELLACTIVATIONS1 = "/csa"
        SlashCmdList["CLASSICSPELLACTIVATIONS"] = function()
            Settings.OpenToCategory(category:GetID())
        end

        --[[
        local LAB = LibStub and LibStub("LibActionButton-1.0", true) -- Bartener support
        if LAB then
            LBG = LibStub("LibButtonGlow-1.0", true)
            self:RegisterForActivations(LAB.eventFrame)
            LAB:RegisterCallback("OnButtonUpdate", function(event, self)
                ns.LAB_UpdateOverlayGlow(self)
            end)
        end

        local LAB2 = LibStub and LibStub("LibActionButton-1.0-ElvUI", true) -- ElvUI support
        if LAB2 then
            LCG = LibStub("LibCustomGlow-1.0", true)
            self:RegisterForActivations(LAB2.eventFrame)
            LAB2:RegisterCallback("OnButtonUpdate", function(event, self)
                ns.LAB_UpdateOverlayGlowLibCustomGlow(self)
            end)
        end

        if (C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded)("Dominos") then
            local dominosPrefix = "DominosActionButton"
            for i = 1, 72 do
                local btnName = dominosPrefix..i
                local btn = _G[btnName]
                if btn then
                    self:RegisterForActivations(btn)
                end
            end
        end
        ]]

        -- if Neuron then
        --     for i,bar in ipairs(Neuron.BARIndex) do
        --         for btnID, btn in pairs(bar.buttons) do
        --             if btn.objType == "ACTIONBUTTON" then
        --                 self:RegisterForActivations(btn)
        --             end
        --         end
        --     end
        -- end
    end
    -- self:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")


end


local hookedViewers = {}
local hookedCooldownFrames = {}
function f:HookCooldownItemFrame(frame)
    -- hooksecurefunc(frame, "RefreshIconColor", function(self)

    -- end)
    hookedCooldownFrames[frame] = true
end

function f:ForEachCDMItemFrame(func, ...)
    for frame in pairs(hookedCooldownFrames) do
        func(frame, ...)
    end
end


function f:InstallCooldownHooks(viewer)
    if viewer then
        -- print("Installing hooks on", viewer:GetName())
        hooksecurefunc(viewer, "OnAcquireItemFrame", function(self, itemFrame)
            f:HookCooldownItemFrame(itemFrame)
        end)

        for itemFrame in viewer.itemFramePool:EnumerateActive() do
            f:HookCooldownItemFrame(itemFrame)
        end
        hookedViewers[viewer] = true
    end
end

function f:COOLDOWN_VIEWER_DATA_LOADED(event)
    self:InstallCooldownHooks(EssentialCooldownViewer)
    self:InstallCooldownHooks(UtilityCooldownViewer)
    -- self:InstallCooldownHooks(BuffIconCooldownViewer)
end

--[[
local UnitAura = UnitAura
local function FindAura(unit, spellID, filter)
    for i=1, 100 do
        local name, icon, count, debuffType, duration, expirationTime, unitCaster, canStealOrPurge, nameplateShowPersonal, auraSpellID = UnitAura(unit, i, filter)
        if not name then return nil end
        if spellID == auraSpellID then
            return name, icon, count, debuffType, duration, expirationTime, unitCaster, canStealOrPurge, nameplateShowPersonal, auraSpellID
        end
    end
end
]]

function f:SPELLS_CHANGED()
    local config = ns.configs[class]
    if config then
        config(self)
    end
end

function f:RegisterForActivations(frame)
    registeredFrames[frame] = true
    -- registeredFrames:GetScript("OnEvent")
end
local function IsSpellOverlayed(spellID)
    local spellName = spellNamesByID[spellID]
    if not spellName then return false end
    local states = activations[spellName]
    if states then
        for _, state in pairs(states) do
            if state.active then return true end
        end
    end
    return false
end

local GetActionInfo = _G.GetActionInfo
local GetMacroSpell = _G.GetMacroSpell
local ActionButton_ShowOverlayGlow = _G.ActionButton_ShowOverlayGlow
local ActionButton_HideOverlayGlow = _G.ActionButton_HideOverlayGlow
--[[
function ns.UpdateOverlayGlow(self)
    local spellType, id, subType  = GetActionInfo(self.action);
    if ( spellType == "spell" and IsSpellOverlayed(id) ) then
        ActionButton_ShowOverlayGlow(self);
    elseif ( spellType == "macro" ) then
        local spellId = GetMacroSpell(id);
        if ( spellId and IsSpellOverlayed(spellId) ) then
            ActionButton_ShowOverlayGlow(self);
        else
            ActionButton_HideOverlayGlow(self);
        end
    else
        ActionButton_HideOverlayGlow(self);
    end
end

function ns.LAB_UpdateOverlayGlow(self)
    local spellId = self:GetSpellId()
    if spellId and IsSpellOverlayed(spellId) then
        if LBG then
            LBG.ShowOverlayGlow(self)
        end
    else
        if LBG then
            LBG.HideOverlayGlow(self)
        end
    end
end

function ns.LAB_UpdateOverlayGlowLibCustomGlow(self)
    local spellId = self:GetSpellId()
    if spellId and IsSpellOverlayed(spellId) then
        if LCG then
            LCG.ButtonGlow_Start(self)
        end
    else
        if LCG then
            LCG.ButtonGlow_Stop(self)
        end
    end
end
]]

function f:FanoutEvent(event, ...)
    for frame, _ in pairs(registeredFrames) do
        local eventHandler = frame:GetScript("OnEvent")
        if eventHandler then
            eventHandler(frame, event, ...)
        end
    end
end

function f:FanoutFunc(func, ...)
    for frame, _ in pairs(registeredFrames) do
        func(frame, ...)
    end
end


function ns.GetFirstRank(spellName)
    local rankIDs = reverseSpellRanks[spellName]
    return rankIDs[#rankIDs]
end
local GetFirstRank = ns.GetFirstRank

function ns.findHighestRank(spellName)
    if not reverseSpellRanks[spellName] then return end
    for _, spellID in ipairs(reverseSpellRanks[spellName]) do
        if IsPlayerSpell(spellID) then return spellID end
    end
end
local findHighestRank = ns.findHighestRank



local glowOptions = {
    key = "CSA",
    startAnim = false
}
local glowFrames = {}
-- Looks like LCG is buggy and on repeated Starts it overlaps effects,
-- so i'm making sure myself every frame only glows once
local function LCG_ProcGlow_Start(self, skipBirth)
    glowOptions.startAnim = not skipBirth
    if not glowFrames[self] then
        LibCustomGlow.ProcGlow_Start(self, glowOptions)
        -- LibCustomGlow.ProcGlow_Start(self)
        glowFrames[self] = true
    end
end
local function LCG_ProcGlow_Hide(self)
    LibCustomGlow.ProcGlow_Stop(self, glowOptions.key)
    -- LibCustomGlow.ProcGlow_Stop(self)
    glowFrames[self] = nil
end

function ns.UpdateOverlayGlowLCG(self)
    local spellType, id, subType  = GetActionInfo(self.action);
    if ( spellType == "spell" and IsSpellOverlayed(id) ) then
        LCG_ProcGlow_Start(self, true);
    elseif ( spellType == "macro" ) then
        local spellId = GetMacroSpell(id);
        if ( spellId and IsSpellOverlayed(spellId) ) then
            LCG_ProcGlow_Start(self, true);
        else
            LCG_ProcGlow_Hide(self);
        end
    else
        LCG_ProcGlow_Hide(self);
    end
end


local function ActivateButton(self, arg1)
    -- print("Normal Glow", GetTime())
    local actionType, id, subType = GetActionInfo(self.action);
    if ( actionType == "spell" and id == arg1 ) then
        -- ActionButtonSpellAlertManager:ShowAlert(self);
        LCG_ProcGlow_Start(self)
    elseif ( actionType == "macro" and subType == "spell" ) then
        if ( id == arg1 ) then
            -- ActionButtonSpellAlertManager:ShowAlert(self);
            LCG_ProcGlow_Start(self)
        end
    elseif (actionType == "flyout" and FlyoutHasSpell(id, arg1)) then
        -- ActionButtonSpellAlertManager:ShowAlert(self);
        LCG_ProcGlow_Start(self)
    end
end

local function DeactivateButton(self, arg1)
    local actionType, id, subType = GetActionInfo(self.action);
    if ( actionType == "spell" and id == arg1 ) then
        -- ActionButtonSpellAlertManager:HideAlert(self);
        LCG_ProcGlow_Hide(self)
    elseif ( actionType == "macro" and subType == "spell" ) then
        if (id == arg1 ) then
            -- ActionButtonSpellAlertManager:HideAlert(self);
            LCG_ProcGlow_Hide(self)
        end
    elseif (actionType == "flyout" and FlyoutHasSpell(id, arg1)) then
        -- ActionButtonSpellAlertManager:HideAlert(self);
        LCG_ProcGlow_Hide(self)
    end
end

local function ActivateCDMFrame(itemFrame, glowSpellID)
    local skipBirth = true
    local spellID = itemFrame:GetBaseSpellID();

    if spellID == glowSpellID then
        -- ActionButtonSpellAlertManager:ShowAlert(itemFrame, skipBirth);
        LCG_ProcGlow_Start(itemFrame)
    end
end
local function DeactivateCDMFrame(itemFrame, glowSpellID)
    local skipBirth = true
    local spellID = itemFrame:GetBaseSpellID();
    if spellID == glowSpellID then
        -- ActionButtonSpellAlertManager:HideAlert(itemFrame);
        LCG_ProcGlow_Hide(itemFrame)
    end
end

function f:Activate(spellName, actID, duration, keepExpiration)
    local states = activations[spellName]
    if not states then
        activations[spellName] = {}
        states = activations[spellName]
    end
    local state = states[actID]
    if not state then
        states[actID] = {}
        state = states[actID]
    end
    local expirationTime = state
    if not state.active then
        state.active = true
        state.expirationTime = duration and GetTime() + duration

        local highestRankSpellID = findHighestRank(spellName)
        local firstRankSpellID = GetFirstRank(spellName)
        self:FanoutFunc(ActivateButton, highestRankSpellID)
        f:ForEachCDMItemFrame(ActivateCDMFrame, highestRankSpellID)
        -- self:FanoutEvent("SPELL_ACTIVATION_OVERLAY_GLOW_SHOW", highestRankSpellID)
    elseif not keepExpiration then
        -- Refreshing expiration when keepExpiration is not set
        state.expirationTime = duration and GetTime() + duration
    end
end

local slotJustChanged = false
function f:ACTIONBAR_SLOT_CHANGED()
    slotJustChanged = true
end
function f:ACTIONBAR_UPDATE_COOLDOWN()
    if slotJustChanged then
        return f:ReactivateButtons()
    end
    slotJustChanged = false
end
function f:UPDATE_BONUS_ACTIONBAR()
    return f:ReactivateButtons()
end
function f:ReactivateButtons()
    local now = GetTime()
    for spellName, states in pairs(activations) do
        for actID, state in pairs(states) do
            if state.active and (state.expirationTime == nil or state.expirationTime > now) then
                local highestRankSpellID = findHighestRank(spellName)
                local firstRankSpellID = GetFirstRank(spellName)
                self:FanoutFunc(ActivateButton, highestRankSpellID)
                -- f:ForEachCDMItemFrame(ActivateCDMFrame, firstRankSpellID)
            end
        end
    end
end

function f:Deactivate(spellName, actID)
    local states = activations[spellName]
    if not states then return end
    local state = states[actID]
    if state and state.active == true then
        states[actID] = nil
        -- state.active = false
        -- state.expirationTime = nil
    end

    if not next(states) then
        local highestRankSpellID = findHighestRank(spellName)
        self:FanoutFunc(DeactivateButton, highestRankSpellID)
        f:ForEachCDMItemFrame(DeactivateCDMFrame, highestRankSpellID)
    end
end

local _OnUpdateCounter = 0
local periodicCheck = nil
function f.timerOnUpdate(self, elapsed)
    _OnUpdateCounter = _OnUpdateCounter + elapsed
    if _OnUpdateCounter < 0.2 then return end
    _OnUpdateCounter = 0


    if periodicCheck then
        periodicCheck()
    end

    local now = GetTime()
    for spellName, states in pairs(activations) do
        for actID, state in pairs(states) do
            if state.expirationTime and now >= state.expirationTime then
                f:Deactivate(spellName, actID)
            end
        end
    end
end

-----------------
-- WARRIOR
-----------------
--[[
function ns.ExecuteCheck(self, event, unit)
    if UnitExists("target") and not UnitIsFriend("player", "target") then
        local h = UnitHealth("target")
        local hm = UnitHealthMax("target")
        local executeID = ns.findHighestRank("Execute")

        if h > 0 and (h/hm < 0.2 or IsUsableSpell(executeID)) then
            f:Activate("Execute", "Health", 10)
        else
            f:Deactivate("Execute", "Health")
        end
    else
        f:Deactivate("Execute", "Health")
    end
end
]]



local function MakeUsableChecker(spellID, name, duration)
    -- local spellID = ns.findHighestRank("Overpower")
    local wasUsable = false
    return function()
        local isUsable = C_Spell.IsSpellUsable(spellID)
        if wasUsable ~= isUsable then
            if isUsable then
                f:Activate(name, "Usable", duration, true)
            else
                f:Deactivate(name, "Usable")
            end
            wasUsable = isUsable
        end
    end
end


ns.configs.WARRIOR = function(self)
    self:RegisterEvent("SPELL_UPDATE_USABLE")
    self:SetScript("OnUpdate", self.timerOnUpdate)

    local hasOverpower = ns.findHighestRank("Overpower")
    local hasRevenge = ns.findHighestRank("Revenge")
    local hasRampage = ns.findHighestRank("Rampage")
    local hasVictoryRush = ns.findHighestRank("VictoryRush")
    local hasShieldSlam = ns.findHighestRank("ShieldSlam")


    local BaseRevengeSpellID = GetFirstRank("Revenge")
    local BaseOverpowerSpellID = GetFirstRank("Overpower")
    local BaseVictoryRushSpellID = GetFirstRank("VictoryRush")
    local BaseExecuteSpellID = GetFirstRank("Execute")
    -- local BaseRevengeSpellID = 6546
    -- local BaseOverpowerSpellID = 7384
    -- local BaseVictoryRushSpellID = 402927

    local CheckOverpower = MakeUsableChecker(BaseOverpowerSpellID, "Overpower", 20)
    local CheckRevenge = MakeUsableChecker(BaseRevengeSpellID, "Revenge", 20)
    local CheckVictoryRush = MakeUsableChecker(BaseVictoryRushSpellID, "VictoryRush", 20)
    local CheckExecute = MakeUsableChecker(BaseExecuteSpellID, "Execute")

    local lastComboPoints = 0
    self:RegisterUnitEvent("UNIT_POWER_UPDATE", "player")
    self:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
    self.UNIT_POWER_UPDATE = function(self, event, unit, powerType)
        if powerType ~= "COMBO_POINTS" then return end
        local cp = UnitPower("player", Enum.PowerType.ComboPoints)
        if cp > 0 then
            if db.overpowerOnDodge then
                f:Activate("Overpower", "Dodge", 5)
            end
        elseif lastComboPoints > 0 then
            f:Deactivate("Overpower", "Dodge", 5)
        end
        lastComboPoints = cp
    end
    self.UNIT_SPELLCAST_SUCCEEDED = function(self, event, unit, castGUID, spellID, castBarID)
        if db.overpowerOnDodge then
            if spellNamesByID[spellID] == "Overpower" then
                f:Deactivate("Overpower", "Dodge", 5)
            end
        end
    end

    self.SPELL_UPDATE_USABLE = function()
        CheckOverpower()
        CheckRevenge()
        CheckVictoryRush()
        CheckExecute()
    end

end

-----------------
-- ROGUE
-----------------


ns.configs.ROGUE = function(self)
    self:RegisterEvent("SPELL_UPDATE_USABLE")
    self:SetScript("OnUpdate", self.timerOnUpdate)

    local BaseRiposteSpellID = GetFirstRank("Riposte")
    local CheckRiposte = MakeUsableChecker(BaseRiposteSpellID, "Riposte", 20)

    self.SPELL_UPDATE_USABLE = function()
        CheckRiposte()
    end
end



-----------------
-- HUNTER
-----------------

ns.configs.HUNTER = function(self)
    self:RegisterEvent("SPELL_UPDATE_USABLE")
    self:SetScript("OnUpdate", self.timerOnUpdate)

    local BaseCounterattackSpellID = GetFirstRank("Counterattack")
    local CheckCounterattack = MakeUsableChecker(BaseCounterattackSpellID, "Counterattack", 20)
    local BaseMongooseBiteSpellID = GetFirstRank("MongooseBite")
    local CheckMongooseBite = MakeUsableChecker(BaseMongooseBiteSpellID, "MongooseBite", 20)

    self.SPELL_UPDATE_USABLE = function()
        CheckCounterattack()
        CheckMongooseBite()
    end
end



-----------------
-- PALADIN
-----------------

ns.configs.PALADIN = function(self)
    self:RegisterEvent("SPELL_UPDATE_USABLE")
    self:SetScript("OnUpdate", self.timerOnUpdate)

    local BaseHammerOfWrathSpellID = GetFirstRank("HammerOfWrath")
    local CheckHammerOfWrath = MakeUsableChecker(BaseHammerOfWrathSpellID, "HammerOfWrath")


    self.SPELL_UPDATE_USABLE = function()
        CheckHammerOfWrath()
    end
end












function f:CreateSettings(addonName, dbTable)
    -- 1. Create a vertical layout category in the AddOns tab
    local category, layout = Settings.RegisterVerticalLayoutCategory(addonName)

    -- 2. Define the setting details
    local variable = "overpowerOnDodge" -- This is like a setting id?
    local name = "Overpower in all stances"
    local tooltip = "Highlights Overpower in all stances on target's dodge even if it's not technically usable yet outside Battle Stance."
    local variableKey = "overpowerOnDodge" -- The key inside your SavedVariables table
    local defaultValue = false

    -- 3. Register the setting with Blizzard's Settings system
    -- Note: Make sure dbTable (your SavedVariables) is initialized before calling this (e.g., on ADDON_LOADED)
    local setting = Settings.RegisterAddOnSetting(
        category,
        variable,
        variableKey,
        dbTable,
        type(defaultValue),
        name,
        defaultValue
    )

    -- Optional: React immediately when the checkbox value changes
    -- setting:SetValueChangedCallback(function(setting, value)
    --     print(name .. " is now:", value)
    -- end)

    -- 4. Create the checkbox control inside the category
    Settings.CreateCheckbox(category, setting, tooltip)

    -- 5. Register the category so it appears in the Escape -> Options -> AddOns list
    Settings.RegisterAddOnCategory(category)

    return category
end




--[[
function ns.CheckCounterattack(eventType, isSrcPlayer, isDstPlayer, ...)
    if isDstPlayer then
        if eventType == "SWING_MISSED" or eventType == "SPELL_MISSED" then
            local missedType
            if eventType == "SWING_MISSED" then
                missedType = select(1, ...)
            elseif eventType == "SPELL_MISSED" then
                missedType = select(4, ...)
            end
            if missedType == "PARRY" then
                f:Activate("Counterattack", "Parry", 5)
            end
        end
    end

    if isSrcPlayer and eventType == "SPELL_CAST_SUCCESS" then
        local spellName = select(2, ...)
        if spellName == LocalizedCounterattack then
            f:Deactivate("Counterattack", "Parry", 5)
        end
    end
end

function ns.CheckMongooseBite(eventType, isSrcPlayer, isDstPlayer, ...)
    if isDstPlayer then
        if eventType == "SWING_MISSED" or eventType == "SPELL_MISSED" then
            local missedType
            if eventType == "SWING_MISSED" then
                missedType = select(1, ...)
            elseif eventType == "SPELL_MISSED" then
                missedType = select(4, ...)
            end
            if missedType == "DODGE" then
                f:Activate("MongooseBite", "Dodge", 5)
            end
        end
    end

    if isSrcPlayer and eventType == "SPELL_CAST_SUCCESS" then
        local spellName = select(2, ...)
        if spellName == LocalizedMongooseBite then
            f:Deactivate("MongooseBite", "Dodge", 5)
        end
    end
end


function ns.CheckKillCommand(eventType, isSrcPlayer, isDstPlayer, ...)
    if isSrcPlayer then
        if eventType == "RANGE_DAMAGE" or eventType == "SWING_DAMAGE" or eventType == "SPELL_DAMAGE" then
            local isCrit
            if eventType == "SWING_DAMAGE" then
                isCrit = select(7, ...)
            elseif eventType == "RANGE_DAMAGE" then
                isCrit = select(10, ...)
            elseif eventType == "SPELL_DAMAGE" then
                isCrit = select(10, ...)
            end
            if isCrit == true then
                f:Activate("KillCommand", "Crit", 5)
            end

        end
    end
end

ns.configs.HUNTER = function(self)
    local hasMongooseBite = APILevel <= 2 and ns.findHighestRank("MongooseBite")
    local hasCounterattack = ns.findHighestRank("Counterattack")
    local hasKillCommand = APILevel == 2 and ns.findHighestRank("KillCommand")

    self:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
    self:SetScript("OnUpdate", self.timerOnUpdate)
    if hasMongooseBite or hasCounterattack or hasKillCommand then
        local CheckCounterattack = ns.CheckCounterattack
        local CheckMongooseBite = ns.CheckMongooseBite
        local CheckKillCommand = ns.CheckKillCommand
        procCombatLog = function(...)
            if hasCounterattack then
                CheckCounterattack(...)
            end
            if hasMongooseBite then
                CheckMongooseBite(...)
            end
            if hasKillCommand then
                CheckKillCommand(...)
            end
        end
    else
        self:UnregisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
        self:SetScript("OnUpdate", nil)
    end
end

-----------------
-- PALADIN
-----------------

local exorcismSpellID
do
    local LocalDemonTypes = { "Demon", "Dämon", "Demonio", "Demonio", "Démon", "Demone", "Demônio", "Демон", "악마", "恶魔", "惡魔" }
    local LocalUndeadTypes = { "Undead", "Untoter", "No-muerto", "No-muerto", "Mort-vivant", "Non Morto", "Renegado", "Нежить", "언데드", "亡灵", "不死族" }
    local LocIDs = {
        ["enUS"] = 1,
        ["deDE"] = 2,
        ["esES"] = 3,
        ["esMX"] = 4,
        ["frFR"] = 5,
        ["itIT"] = 6,
        ["ptBR"] = 7,
        ["ruRU"] = 8,
        ["koKR"] = 9,
        ["zhCN"] = 10,
        ["zhTW"] = 11,
    }
    local UndeadType
    local DemonType
    local locID = LocIDs[GetLocale()]
    if locID then
        UndeadType = LocalUndeadTypes[locID]
        DemonType = LocalDemonTypes[locID]
    end

    local exorcismTicker
    local exorcismCooldownState
    local exorcismTickerFunc = function()
        local startTime, duration, enabled = GetSpellCooldown(exorcismSpellID)
        local newState
        if duration <= 1.5 then
            newState = false
        else
            newState = true
        end
        if newState ~= exorcismCooldownState then
            if newState == false then
                f:Activate("Exorcism", "NPCType")
            else
                f:Deactivate("Exorcism", "NPCType")
            end
        end
        exorcismCooldownState = newState
    end

    function ns.PaladinExorcismCheck(self, event)
        if not exorcismSpellID then return end
        local creatureType = UnitCreatureType("target")
        if UnitExists("target") and not UnitIsDead("target") and (creatureType == UndeadType or creatureType == DemonType) then
            exorcismCooldownState = not exorcismCooldownState
            exorcismTickerFunc()
            periodicCheck = exorcismTickerFunc
        else
            f:Deactivate("Exorcism", "NPCType")
            periodicCheck = nil
        end
    end
end

function ns.HOWCheck(self, event, unit)
    if UnitExists("target") and not UnitIsFriend("player", "target") then
        local h = UnitHealth("target")
        local hm = UnitHealthMax("target")
        if h > 0 and h/hm <= 0.2 then
            f:Activate("HammerOfWrath", "Health", 10)
        else
            f:Deactivate("HammerOfWrath", "Health")
        end
    else
        f:Deactivate("HammerOfWrath", "Health")
    end
end

local CheckArtOfWar = OnAuraStateChange(function() return FindAura("player", 59578, "HELPFUL") end,
    function(present, duration)
        if present then
            f:Activate("FlashOfLight", "ArtOfWar", duration, true)
            f:Activate("Exorcism", "ArtOfWar", duration, true)
        else
            f:Deactivate("FlashOfLight", "ArtOfWar")
            f:Deactivate("Exorcism", "ArtOfWar")
        end
    end
)


-- 53672 -- Rank1
-- 54149 -- Rank2
local CheckInfusionOfLight = OnAuraStateChange(function() return FindAura("player", 54149, "HELPFUL") end,
    function(present, duration)
        if present then
            f:Activate("FlashOfLight", "InfusionOfLight", duration, true)
        else
            f:Deactivate("FlashOfLight", "InfusionOfLight")
        end
    end
)

local function CheckDivineStorm(eventType, isSrcPlayer, isDstPlayer, spellID)
    if isSrcPlayer then
        if spellID == 70769 then -- Divine Storm reset
            if eventType == "SPELL_CAST_SUCCESS" or eventType == "SPELL_AURA_APPLIED" then
                f:Activate("DivineStorm", "Reset", 2)
            end
        end
    end
end




ns.configs.PALADIN = function(self)
    self:SetScript("OnUpdate", self.timerOnUpdate)

    local hasArtOfWar = IsPlayerSpell(53486) or IsPlayerSpell(53488)
    local hasInfusionOfLight = IsPlayerSpell(53569) or IsPlayerSpell(53576)

    if APILevel <= 2 then
        local hasExorcism = ns.findHighestRank("Exorcism")
        if hasExorcism then
            exorcismSpellID = hasExorcism
            self:RegisterEvent("PLAYER_TARGET_CHANGED")
            self:RegisterUnitEvent("UNIT_HEALTH", "target")
            self.PLAYER_TARGET_CHANGED = ns.PaladinExorcismCheck
            self.UNIT_HEALTH = ns.PaladinExorcismCheck
        end
    end

    if ns.findHighestRank("HammerOfWrath") then
        self:RegisterUnitEvent("UNIT_HEALTH", "target")
        self.PLAYER_TARGET_CHANGED = function(...)
            if APILevel <= 2 then
                ns.PaladinExorcismCheck(...)
            end
            ns.HOWCheck(...)
        end
        self.UNIT_HEALTH = function(...)
            if APILevel <= 2 then
                ns.PaladinExorcismCheck(...)
            end
            ns.HOWCheck(...)
        end
    end

    if APILevel == 3 and IsPlayerSpell(53385) then
        self:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
        procCombatLog = CheckDivineStorm
    else
        self:UnregisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
    end

    if hasArtOfWar or hasInfusionOfLight then
        self:RegisterUnitEvent("UNIT_AURA", "player")
        self:SetScript("OnUpdate", self.timerOnUpdate)
        self.UNIT_AURA = function(self, event, unit)
            if hasArtOfWar then
                CheckArtOfWar()
            end
            if hasInfusionOfLight then
                CheckInfusionOfLight()
            end
        end
    else
        self:UnregisterEvent("UNIT_AURA")
    end

    -- Handle current target immediately on login/reload
    if APILevel <= 2 and exorcismSpellID then
        ns.PaladinExorcismCheck(self)
    end
    ns.HOWCheck(self)
end

-----------------
-- WARLOCK
-----------------
local CheckNightfall = OnAuraStateChange(function() return FindAura("player", 17941, "HELPFUL") end,
    function(present, duration)
        if present then
            f:Activate("ShadowBolt", "Nightfall", duration, true)
        else
            f:Deactivate("ShadowBolt", "Nightfall")
        end
    end
)
local CheckBacklash = OnAuraStateChange(function() return FindAura("player", 34936, "HELPFUL") end,
    function(present, duration)
        if present then
            f:Activate("ShadowBolt", "Backlash", duration, true)
            f:Activate("Incinerate", "Backlash", duration, true)
        else
            f:Deactivate("ShadowBolt", "Backlash")
            f:Deactivate("Incinerate", "Backlash")
        end
    end
)
local CheckDecimation = OnAuraStateChange(function() return FindAura("player", 63167, "HELPFUL") end,
    function(present, duration)
        if present then
            f:Activate("SoulFire", "Decimation")
        else
            f:Deactivate("SoulFire", "Decimation")
        end
    end
)
local CheckMoltenCore = OnAuraStateChange(function() return FindAura("player", 71165, "HELPFUL") end,
    function(present, duration)
        if present then
            f:Activate("Incinerate", "MoltenCore", duration, true)
        else
            f:Deactivate("Incinerate", "MoltenCore")
        end
    end
)

function ns.DrainSoulExecuteCheck(self, event, unit)
    if UnitExists("target") and not UnitIsFriend("player", "target") then
        local h = UnitHealth("target")
        local hm = UnitHealthMax("target")
        local executeID = ns.findHighestRank("DrainSoul")

        if h > 0 and (h/hm < 0.25) then
            f:Activate("DrainSoul", "Health", 10)
        else
            f:Deactivate("DrainSoul", "Health")
        end
    else
        f:Deactivate("DrainSoul", "Health")
    end
end

ns.configs.WARLOCK = function(self)
    self:SetScript("OnUpdate", self.timerOnUpdate)


    if ns.findHighestRank("DrainSoul") then
        self:RegisterEvent("PLAYER_TARGET_CHANGED")
        self:RegisterUnitEvent("UNIT_HEALTH", "target")
        self.PLAYER_TARGET_CHANGED = ns.DrainSoulExecuteCheck
        self.UNIT_HEALTH = ns.DrainSoulExecuteCheck
    else
        self:UnregisterEvent("PLAYER_TARGET_CHANGED")
        self:UnregisterEvent("UNIT_HEALTH")
    end

    local hasNightfallTalent = IsPlayerSpell(18094) or IsPlayerSpell(18095) -- for all classic game versions
    local hasBacklashTalent = IsPlayerSpell(34939) or IsPlayerSpell(34938) or IsPlayerSpell(34935) -- starts with BC
    local hasDecimation = IsPlayerSpell(63156) or IsPlayerSpell(63158)
    local hasMoltenCore = IsPlayerSpell(47245) or IsPlayerSpell(47246) or IsPlayerSpell(47247)
    local hasGlyphOfCorruption = IsPlayerSpell(56218) -- Nightfall proc from glyph of corruption
    if hasNightfallTalent or hasBacklashTalent or hasDecimation or hasMoltenCore or hasGlyphOfCorruption then
        self:RegisterUnitEvent("UNIT_AURA", "player")
        self:SetScript("OnUpdate", self.timerOnUpdate)
        self.UNIT_AURA = function(self, event, unit)
            if hasNightfallTalent or hasGlyphOfCorruption then
                CheckNightfall()
            end
            if hasBacklashTalent then
                CheckBacklash()
            end
            if hasDecimation then
                CheckDecimation()
            end
            if hasMoltenCore then
                CheckMoltenCore()
            end
        end
    else
        self:SetScript("OnUpdate", nil)
        self:UnregisterEvent("UNIT_AURA")
    end
end


-----------------
-- SHAMAN
-----------------
if APILevel <= 2 then

local CheckShamanisticFocus = OnAuraStateChange(function() return FindAura("player", 43339, "HELPFUL") end,
    function(present, duration)
        if present then
            f:Activate("EarthShock", "ShamFocus", duration, true)
            f:Activate("FlameShock", "ShamFocus", duration, true)
            f:Activate("FrostShock", "ShamFocus", duration, true)
        else
            f:Deactivate("EarthShock", "ShamFocus")
            f:Deactivate("FlameShock", "ShamFocus")
            f:Deactivate("FrostShock", "ShamFocus")
        end
    end
)

local CheckPowerSurge = OnAuraStateChange(function() return FindAura("player", 415105, "HELPFUL") end,
    function(present, duration)
        if present then
            f:Activate("ChainLightning", "PowerSurge", duration, true)
            f:Activate("ChainHeal", "PowerSurge", duration, true)
            f:Activate("LavaBurst", "PowerSurge", duration, true)
        else
            f:Deactivate("ChainLightning", "PowerSurge")
            f:Deactivate("ChainHeal", "PowerSurge")
            f:Deactivate("LavaBurst", "PowerSurge")
        end
    end
)

ns.configs.SHAMAN = function(self)
    self:SetScript("OnUpdate", self.timerOnUpdate)
    local hasShamanisticFocusTalent = IsPlayerSpell(43338)
    local hasPowerSurgeSoD = ns.findHighestRank("PowerSurgeSoD")
    if hasShamanisticFocusTalent then
        self:RegisterUnitEvent("UNIT_AURA", "player")
        self:SetScript("OnUpdate", self.timerOnUpdate)
        self.UNIT_AURA = function(self, event, unit)
            if hasShamanisticFocusTalent then
                CheckShamanisticFocus()
            end
            if hasPowerSurgeSoD then
                CheckPowerSurge()
            end
        end
    else
        self:SetScript("OnUpdate", nil)
        self:UnregisterEvent("UNIT_AURA")
    end
end

end


-----------------
-- MAGE
-----------------

if APILevel == 3 then
    local CheckFingers = OnAuraStateChange(function() return FindAura("player", 74396, "HELPFUL") end,
        function(present, duration)
            if present then
                f:Activate("IceLance", "Fingers", duration, true)
            else
                f:Deactivate("IceLance", "Fingers")
            end
        end
    )
    local CheckBarrage = OnAuraStateChange(function() return FindAura("player", 44401, "HELPFUL") end,
        function(present, duration)
            if present then
                f:Activate("ArcaneMissiles", "Barrage", duration, true)
            else
                f:Deactivate("ArcaneMissiles", "Barrage")
            end
        end
    )
    local CheckBrainFreeze = OnAuraStateChange(function() return FindAura("player", 57761, "HELPFUL") end,
        function(present, duration)
            if present then
                f:Activate("Fireball", "BrainFreeze", duration, true)
                f:Activate("FrostfireBolt", "BrainFreeze", duration, true)
            else
                f:Deactivate("Fireball", "BrainFreeze")
                f:Deactivate("FrostfireBolt", "BrainFreeze")
            end
        end
    )
    local CheckBrainFreezeSoD = OnAuraStateChange(function() return FindAura("player", 400730, "HELPFUL") end,
        function(present, duration)
            if present then
                f:Activate("Fireball", "BrainFreeze", duration, true)
                f:Activate("FrostfireBolt", "BrainFreeze", duration, true)
                f:Activate("SpellfrostBolt", "BrainFreeze", duration, true)
            else
                f:Deactivate("Fireball", "BrainFreeze")
                f:Deactivate("FrostfireBolt", "BrainFreeze")
                f:Deactivate("SpellfrostBolt", "BrainFreeze")
            end
        end
    )
    local CheckHotStreak = OnAuraStateChange(function() return FindAura("player", 48108, "HELPFUL") end,
        function(present, duration)
            if present then
                f:Activate("Pyroblast", "HotStreak", duration, true)
            else
                f:Deactivate("Pyroblast", "HotStreak")
            end
        end
    )
    local CheckFirestarter = OnAuraStateChange(function() return FindAura("player", 54741, "HELPFUL") end,
        function(present, duration)
            if present then
                f:Activate("Flamestrike", "Firestarter", duration, true)
            else
                f:Deactivate("Flamestrike", "Firestarter")
            end
        end
    )
    ns.configs.MAGE = function(self)
        self:SetScript("OnUpdate", self.timerOnUpdate)
        local hasFingersOfFrost = IsPlayerSpell(44543) or IsPlayerSpell(44545)
        local hasMissileBarrage = IsPlayerSpell(44404) or IsPlayerSpell(54486) or IsPlayerSpell(54488) or IsPlayerSpell(54489) or IsPlayerSpell(54490)
        local hasBrainFreeze = IsPlayerSpell(44546) or IsPlayerSpell(44548) or IsPlayerSpell(44549)
        local hasHotStreak = IsPlayerSpell(44445) or IsPlayerSpell(44446) or IsPlayerSpell(44448)
        local hasFirestarter = IsPlayerSpell(44442) or IsPlayerSpell(44443)
        local hasBrainFreezeSoD = APILevel == 1

        -- if hasFingersOfFrost then

        self:RegisterUnitEvent("UNIT_AURA", "player")
        self:SetScript("OnUpdate", self.timerOnUpdate)
        self.UNIT_AURA = function(self, event, unit)
            if hasFingersOfFrost then
                CheckFingers()
            end
            if hasMissileBarrage then
                CheckBarrage()
            end
            if hasBrainFreeze then
                CheckBrainFreeze()
            end
            if hasHotStreak then
                CheckHotStreak()
            end
            if hasFirestarter then
                CheckFirestarter()
            end
            if hasBrainFreezeSoD then
                CheckBrainFreezeSoD()
            end
        end
        -- else
        --     self:SetScript("OnUpdate", nil)
        --     self:UnregisterEvent("UNIT_AURA")
        -- end
    end

end


-----------------
-- DRUID
-----------------

local CheckSolarEclipse = OnAuraStateChange(function() return FindAura("player", 48517, "HELPFUL") end,
    function(present, duration)
        if present then
            f:Activate("Wrath", "SolarEclipse", duration, true)
        else
            f:Deactivate("Wrath", "SolarEclipse")
        end
    end
)
local CheckLunarEclipse = OnAuraStateChange(function() return FindAura("player", 48518, "HELPFUL") end,
    function(present, duration)
        if present then
            f:Activate("Starfire", "SolarEclipse", duration, true)
        else
            f:Deactivate("Starfire", "SolarEclipse")
        end
    end
)

local CheckFuryOfStormrage = OnAuraStateChange(function() return FindAura("player", 414800, "HELPFUL") end, -- Fury Of Stormrage freecast
    function(present, duration)
        if present then
            f:Activate("HealingTouchSoD", "FuryOfStormrage", duration, true)
        else
            f:Deactivate("HealingTouchSoD", "FuryOfStormrage")
        end
    end
)

ns.configs.DRUID = function(self)
    self:SetScript("OnUpdate", self.timerOnUpdate)
    local hasEclipse = IsPlayerSpell(48516) or IsPlayerSpell(48521) or IsPlayerSpell(48525)
    if APILevel == 3 and hasEclipse then
        self:RegisterUnitEvent("UNIT_AURA", "player")
        self:SetScript("OnUpdate", self.timerOnUpdate)
        self.UNIT_AURA = function(self, event, unit)
            if hasEclipse then
                CheckSolarEclipse()
                CheckLunarEclipse()
            end
        end
    elseif APILevel == 1 then
        self:RegisterUnitEvent("UNIT_AURA", "player")
        self:SetScript("OnUpdate", self.timerOnUpdate)
        self.UNIT_AURA = function(self, event, unit)
            CheckFuryOfStormrage()
        end
    else
        self:SetScript("OnUpdate", nil)
        self:UnregisterEvent("UNIT_AURA")
    end
end

-----------------
-- PRIEST
-----------------

local CheckSurgeOfLight = OnAuraStateChange(function() return FindAura("player", 33151, "HELPFUL") end,
    function(present, duration)
        if present then
            f:Activate("Smite", "SurgeOfLight", duration, true)
            f:Activate("FlashHeal", "SurgeOfLight", duration, true)
        else
            f:Deactivate("Smite", "SurgeOfLight")
            f:Deactivate("FlashHeal", "SurgeOfLight")
        end
    end
)
local CheckSurgeOfLightSoD = OnAuraStateChange(function() return FindAura("player", 431666, "HELPFUL") end,
    function(present, duration)
        if present then
            f:Activate("Smite", "SurgeOfLight", duration, true)
            f:Activate("FlashHeal", "SurgeOfLight", duration, true)
        else
            f:Deactivate("Smite", "SurgeOfLight")
            f:Deactivate("FlashHeal", "SurgeOfLight")
        end
    end
)

local CheckSerendipity = OnAuraStateChange(
    function()
        local name, _, count, _, duration, expirationTime = FindAura("player", 63734, "HELPFUL")
        if count == 3 then
            return name, _, count, _, duration, expirationTime
        end
    end,
    function(present, duration)
        if present then
            f:Activate("GreaterHeal", "Serendipity", duration, true)
        else
            f:Deactivate("GreaterHeal", "Serendipity")
        end
    end
)

ns.configs.PRIEST = function(self)
    self:SetScript("OnUpdate", self.timerOnUpdate)
    local hasSerendipityRank3 = IsPlayerSpell(63737)
    local hasSurgeOfLight = IsPlayerSpell(33154)
    local hasSurgeOfLightSoD = APILevel == 1
    if hasSerendipityRank3 or hasSurgeOfLight or hasSurgeOfLightSoD then
        self:RegisterUnitEvent("UNIT_AURA", "player")
        self:SetScript("OnUpdate", self.timerOnUpdate)
        self.UNIT_AURA = function(self, event, unit)
            if hasSerendipityRank3 then
                CheckSerendipity()
            end
            if hasSurgeOfLight then
                CheckSurgeOfLight()
            end
            if hasSurgeOfLightSoD then
                CheckSurgeOfLightSoD()
            end
        end
    else
        self:SetScript("OnUpdate", nil)
        self:UnregisterEvent("UNIT_AURA")
    end
end

-----------------
-- DEATHKNIGHT
-----------------

if APILevel == 3 then
    local CheckFreezingFog = OnAuraStateChange(function() return FindAura("player", 59052, "HELPFUL") end,
        function(present, duration)
            if present then
                f:Activate("HowlingBlast", "FreezingFog", duration, true)
            else
                f:Deactivate("HowlingBlast", "FreezingFog")
            end
        end
    )

    local CheckKillingMachine = OnAuraStateChange(function() return FindAura("player", 51124, "HELPFUL") end,
        function(present, duration)
            if present then
                f:Activate("FrostStrike", "KillingMachine")
            else
                f:Deactivate("FrostStrike", "KillingMachine")
            end
        end
    )

    ns.configs.DEATHKNIGHT = function(self)
        self:SetScript("OnUpdate", self.timerOnUpdate)
        local hasRime = IsPlayerSpell(49188) or IsPlayerSpell(56822) or IsPlayerSpell(59057)
        local hasKillingMachine = IsPlayerSpell(51123) or IsPlayerSpell(51127) or IsPlayerSpell(51128) or IsPlayerSpell(51129) or IsPlayerSpell(51130)
        if hasRime or hasKillingMachine then
            self:RegisterUnitEvent("UNIT_AURA", "player")
            self:SetScript("OnUpdate", self.timerOnUpdate)
            self.UNIT_AURA = function(self, event, unit)
                if hasRime then
                    CheckFreezingFog()
                end
                if hasKillingMachine then
                    CheckKillingMachine()
                end
            end
        else
            self:SetScript("OnUpdate", nil)
            self:UnregisterEvent("UNIT_AURA")
        end
    end

end

]]