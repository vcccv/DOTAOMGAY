scope Epicenter

    globals
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_IS_UPGRADED = 15
        private constant integer HY_KEY_LAST_X = 23
        private constant integer HY_KEY_LAST_Y = 24
        private constant integer HY_KEY_PULSE_INDEX = 25
        private constant integer HY_KEY_CASTER_PLAYER = 54

        private unit array slowDummies
        private unit enumCaster
        private unit enumSlowDummy
    endglobals

    private function OnEnumPulse takes nothing returns nothing
        local unit dummy = CreateUnit(GetOwningPlayer(GetEnumUnit()), 'e00E', GetUnitX(GetEnumUnit()), GetUnitY(GetEnumUnit()), 0)
        call UnitAddAbility(dummy, 'A33J')
        call IssueTargetOrderById(dummy, 852095, GetEnumUnit())
        set dummy = null
        call UnitDamageTargetEx(enumCaster, GetEnumUnit(), 1, 130)
        call IssueTargetOrderById(enumSlowDummy, 852075, GetEnumUnit())
    endfunction

    private function EmitPulse takes unit caster, real x, real y, integer level, integer pulseIndex returns nothing
        local group g = AllocationGroup(384)
        local real radius
        local string fxPath
        if pulseIndex == 8 then
            set radius = 675
        elseif pulseIndex == 9 then
            set radius = 700
        elseif pulseIndex == 10 then
            set radius = 725
        else
            set radius = 250 + 50 * pulseIndex
        endif
        if pulseIndex < 4 then
            set fxPath = "war3mapImported\\EpiPulse_1_4.mdx"
        elseif pulseIndex < 8 then
            set fxPath = "war3mapImported\\EpiPulse_5_8.mdx"
        else
            set fxPath = "war3mapImported\\EpiPulse_9_12.mdx"
        endif
        call DestroyEffect(AddSpecialEffect(fxPath, x, y))
        set TempUnit = caster
        set enumCaster = caster
        set enumSlowDummy = slowDummies[GetPlayerId(GetOwningPlayer(caster))]
        call GroupEnumUnitsInArea(g, x, y, radius, Condition(function FilterLivingEnemyNonStructureNonWard))
        call ForGroup(g, function OnEnumPulse)
        call DeallocateGroup(g)
        call BNX(.03, false, x, y, 150 + 100 * pulseIndex, 150 + 100 * pulseIndex, 72, .03, 512)
        set g = null
    endfunction

    private function OnPulseTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local player casterPlayer = LoadPlayerHandle(HY, h, HY_KEY_CASTER_PLAYER)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real lastX = LoadReal(HY, h, HY_KEY_LAST_X)
        local real lastY = LoadReal(HY, h, HY_KEY_LAST_Y)
        local boolean isUpgraded = LoadBoolean(HY, h, HY_KEY_IS_UPGRADED)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer pulseIndex = LoadInteger(HY, h, HY_KEY_PULSE_INDEX)
        local integer maxPulses = 4 + level * 2
        local real x = lastX
        local real y = lastY
        if isUpgraded then
            set maxPulses = maxPulses + 2
        endif
        if pulseIndex > maxPulses then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            if caster != null and IsUnitDeath(caster) == false then
                set x = GetUnitX(caster)
                set y = GetUnitY(caster)
            endif
            call EmitPulse(caster, x, y, level, pulseIndex)
            call SaveInteger(HY, h, HY_KEY_PULSE_INDEX, pulseIndex + 1)
            call SaveReal(HY, h, HY_KEY_LAST_X, x * 1.)
            call SaveReal(HY, h, HY_KEY_LAST_Y, y * 1.)
        endif
        set trig = null
        set casterPlayer = null
        set caster = null
        return false
    endfunction

    private function StartPulses takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local player casterPlayer = GetOwningPlayer(caster)
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local integer level = GetUnitAbilityLevel(caster, 'A06R')
        local boolean isUpgraded = false
        if level == 0 then
            set isUpgraded = true
            set level = GetUnitAbilityLevel(caster, 'A1B4')
        endif
        if IsUnitDummy(caster) then
            set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
        endif
        if IsPlayerSentinel(casterPlayer) then
            set slowDummies[GetPlayerId(casterPlayer)] = CreateUnit(ScourgePlayers[0], 'e00E', GetUnitX(caster), GetUnitY(caster), 0)
        else
            set slowDummies[GetPlayerId(casterPlayer)] = CreateUnit(SentinelPlayers[0], 'e00E', GetUnitX(caster), GetUnitY(caster), 0)
        endif
        call UnitAddPermanentAbility(slowDummies[GetPlayerId(casterPlayer)], 'A17B')
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SavePlayerHandle(HY, h, HY_KEY_CASTER_PLAYER, GetOwningPlayer(caster))
        call SaveReal(HY, h, HY_KEY_LAST_X, GetUnitX(caster))
        call SaveReal(HY, h, HY_KEY_LAST_Y, GetUnitY(caster))
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveInteger(HY, h, HY_KEY_PULSE_INDEX, 2)
        call SaveBoolean(HY, h, HY_KEY_IS_UPGRADED, isUpgraded)
        call TriggerRegisterTimerEvent(trig, .35, true)
        call TriggerAddCondition(trig, Condition(function OnPulseTick))
        call EmitPulse(caster, GetUnitX(caster), GetUnitY(caster), level, 1)
        set caster = null
        set casterPlayer = null
        set trig = null
    endfunction

    private function OnSpellFinish takes nothing returns boolean
        if GetSpellAbilityId() == 'A06R' or GetSpellAbilityId() == 'A1B4' then
            call StartPulses()
        endif
        return false
    endfunction

    function EpicenterOnHeroInit takes nothing returns nothing
        local trigger trig = CreateTrigger()
        call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_SPELL_FINISH)
        call TriggerAddCondition(trig, Condition(function OnSpellFinish))
        call AddAbilityIDToPreloadQueue('A17B')
        set trig = null
    endfunction

endscope
