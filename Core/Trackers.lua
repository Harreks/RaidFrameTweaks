local _, NS = ...
local Data = NS.Data
local Ui = NS.Ui
local Util = NS.Util
local Core = NS.Core
local Debug = NS.Debug
local SavedIndicators = HARFDB.savedIndicators
local Options = HARFDB.options

function Core.InstallTrackers()
    --Per-unit absorb trackers for the overshields
    for unit, elements in pairs(Data.unitList) do
        if not elements.tracker then
            local tracker = CreateFrame('Frame')
            tracker:SetScript('OnEvent', function(_, event, unitId)
                if event == 'UNIT_ABSORB_AMOUNT_CHANGED' then
                    Util.UpdateOvershields(unitId)
                end
            end)
            if Options.showOvershields then
                tracker:RegisterUnitEvent('UNIT_ABSORB_AMOUNT_CHANGED', unit)
            end
            elements.tracker = tracker
        end
    end

    --Enemy cast tracking for targeted spells
    if not Core.EnemyCastTracker then
        local enemyCastTracker = CreateFrame('Frame')
        Util.ToggleEnemyCastTrackingEvents(Options.enableTargetedSpells)
        enemyCastTracker:SetScript('OnEvent', function(_, event, castingUnit)
            if string.match(castingUnit, "^nameplate%d+$") and not issecretvalue(castingUnit) and UnitIsEnemy(castingUnit, 'player')  then
                if event == 'UNIT_SPELLCAST_START' or event == 'UNIT_SPELLCAST_CHANNEL_START' then
                    local castIcon, castDuration
                    if select(9, UnitCastingInfo(castingUnit)) then
                        castIcon = select(3, UnitCastingInfo(castingUnit))
                        castDuration = UnitCastingDuration(castingUnit)
                    else
                        castIcon = select(3, UnitChannelInfo(castingUnit))
                        castDuration = UnitChannelDuration(castingUnit)
                    end
                    local castData = { caster = castingUnit, icon = castIcon, duration = castDuration }
                    Util.CreateTargetedSpellIcon(castData)
                elseif
                    event == 'UNIT_SPELLCAST_STOP' or
                    event == 'UNIT_SPELLCAST_INTERRUPTED' or
                    event == 'UNIT_SPELLCAST_CHANNEL_STOP' or
                    event == 'UNIT_SPELLCAST_FAILED_QUIET'
                then
                    Util.DeleteTargetedSpellIcon(castingUnit)
                end
            end
        end)
        Core.EnemyCastTracker = enemyCastTracker
    end

    if not Core.PlayerTargetingTracker then
        local playerTargetingTracker = CreateFrame('Frame')
        playerTargetingTracker:SetScript('OnEvent', function()
            for castingUnit, _ in pairs(Data.state.enemyCasts) do
                Util.RunAlphaCalculationForCast(castingUnit)
            end
        end)
        Core.PlayerTargetingTracker = playerTargetingTracker
    end

    --State tracker to initialize settings and keep them updated
    if not Core.StateTracker then
        local stateTracker = CreateFrame('Frame')
        stateTracker:RegisterEvent('ADDON_LOADED')
        stateTracker:RegisterEvent('PLAYER_LOGIN')
        stateTracker:RegisterEvent('PLAYER_ENTERING_WORLD')
        stateTracker:RegisterEvent('GROUP_ROSTER_UPDATE')
        stateTracker:RegisterEvent('ACTIVE_PLAYER_SPECIALIZATION_CHANGED')
        stateTracker:RegisterEvent('ACTIVE_TALENT_GROUP_CHANGED')
        stateTracker:RegisterEvent('PLAYER_REGEN_ENABLED')

        stateTracker:SetScript('OnEvent', function(self, event, addonName)
            if event == 'ADDON_LOADED' and addonName == 'HarreksAdvancedRaidFrames' then
                Debug.DebugData(Data.state, 'State')
                Debug.DebugData(Data.unitList, 'Units')
                Util.UpdatePlayerSpec()
                if not Options.editingSpec or not Data.specInfo[Options.editingSpec] then
                    Options.editingSpec = Data.playerSpec
                end

                Ui.CreateOptions()
                Core.ModifySettings()

                local spotlightFrame = Ui.GetSpotlightFrame()

                local LEM = NS.LibEditMode
                LEM:RegisterCallback('enter', function()
                    spotlightFrame:SetAlpha(1)
                end)

                LEM:RegisterCallback('exit', function()
                    spotlightFrame:SetAlpha(0)
                    Core.ModifySettings()
                end)

                --TODO: The whole spotlight settings should be moved to a different file
                LEM:RegisterCallback('layout', function()
                    if not Options.spotlight then
                        Options.spotlight = {
                            pos = { p = 'CENTER', x = 0, y = 0 },
                            groupSize = 5,
                            names = {},
                            grow = 'right'
                        }
                    end
                    --TODO: in the future run option validations on init
                    if not Options.spotlight.groupSize then Options.spotlight.groupSize = 5 end
                    Core.ModifySettings()
                    spotlightFrame:SetPoint(Options.spotlight.pos.p, Options.spotlight.pos.x, Options.spotlight.pos.y)
                end)

                LEM:AddFrame(spotlightFrame, function(_, _, point, x, y)
                    Options.spotlight.pos = { p = point, x = x, y = y }
                end)

                LEM:AddFrameSettings(spotlightFrame, {
                    {
                        name = 'Player List',
                        kind = LEM.SettingType.Dropdown,
                        default = {},
                        desc = 'Select the players to be shown in the spotlight',
                        multiple = true,
                        get = function()
                            local nameList = {}
                            for name, _ in pairs(Options.spotlight.names) do
                                table.insert(nameList, name)
                            end
                            return nameList
                        end,
                        set = function(_, value)
                            if Options.spotlight.names[value] then
                                Options.spotlight.names[value] = nil
                            else
                                Options.spotlight.names[value] = true
                            end
                            Util.UpdateSpotlightFrames()
                        end,
                        values = Util.GetSpotlightNames
                    },
                    {
                        name = 'Grow Direction',
                        kind = LEM.SettingType.Dropdown,
                        default = 'right',
                        desc = 'Grow direction for the spotlight frames',
                        get = function(_)
                            return Options.spotlight.grow
                        end,
                        set = function(_, value)
                            Options.spotlight.grow = value
                        end,
                        values = {
                            { text = 'Right', value = 'right' },
                            { text = 'Bottom', value = 'bottom' }
                        }
                    },
                    {
                        name = 'Max Group Size',
                        kind = LEM.SettingType.Slider,
                        default = 5,
                        desc = 'Select the maximum amount of units before the spotlight breaks into a new line',
                        get = function(_)
                            return Options.spotlight.groupSize
                        end,
                        set = function(_, value)
                            Options.spotlight.groupSize = value
                        end,
                        minValue = 2,
                        maxValue = 10,
                        valueStep = 1
                    }
                })

                local LGF = LibStub('LibGetFrame-1.0')
                LGF.RegisterCallback('HarreksAdvancedRaidFrames', 'GETFRAME_REFRESH', function()
                    if Options.extFrames and Data.updatingExternalFrames then
                        Data.updatingExternalFrames = false
                        Util.GetExternalFrames()
                    end
                end)
            elseif event == 'PLAYER_LOGIN' or event == 'GROUP_ROSTER_UPDATE' then
                Util.ScheduleLaterUpdate(true)
            elseif event == 'ACTIVE_PLAYER_SPECIALIZATION_CHANGED' or event == 'ACTIVE_TALENT_GROUP_CHANGED' then
                Util.HandlePlayerSpecializationChanged()
            elseif event == 'PLAYER_REGEN_ENABLED' then
                if Data.pendingRefresh then
                    Data.pendingRefresh = false
                    Core.ModifySettings()
                end
            end
        end)
    end
end
