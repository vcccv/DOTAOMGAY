scope Decrepify

    globals
        private constant integer DECREPIFY_ABILITY_ID = 'A2TD'
        private constant integer DECREPIFY_DUMMY_ABILITY_ID = 'A0CE'
        private constant integer DECREPIFY_BUFF_ID = 'B01N'

        private constant integer HY_KEY_TARGET = 0
        private constant integer HY_KEY_AMP_ABILITY = 0
        private constant integer HY_KEY_SLOW_ABILITY = 1
        private constant integer HY_KEY_TOMB_TARGET = 17
        private constant integer HY_KEY_TOMB_FX = 32
    endglobals

    private function OnTombstoneDecrepifyEnd takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TOMB_TARGET)

        call SetUnitVertexColor(target, 255, 255, 255, 255)
        call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_TOMB_FX))
        call UnitRemoveAbility(target, 'A30D')
        call UnitRemoveAbility(target, 'A30E')
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)

        set t = null
        set target = null
        return false
    endfunction

    private function OnDecrepifyPoll takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)

        if GetUnitAbilityLevel(target, DECREPIFY_BUFF_ID) == 0 or IsUnitDeath(target) then
            call UnitRemoveAbility(target, LoadInteger(HY, h, HY_KEY_AMP_ABILITY))
            call UnitRemoveAbility(target, LoadInteger(HY, h, HY_KEY_SLOW_ABILITY))
            call UnitRemoveAbility(target, 'B0HM')
            call UnitRemoveAbility(target, 'B38G')
            call PauseTimer(t)
            call DestroyTimer(t)
            call FlushChildHashtable(HY, h)
        endif

        set target = null
        set t = null
    endfunction

    private function ApplyDecrepifyEffects takes unit caster, unit target, integer level returns nothing
        local timer t = CreateTimer()
        local integer h = GetHandleId(t)
        local integer ampAbilityId
        local integer slowAbilityId

        if IsPlayerAlly(GetOwningPlayer(caster), GetOwningPlayer(target)) then
            set ampAbilityId = 'A30D'
            call UnitAddPermanentAbility(target, 'A44I')
            set slowAbilityId = 'A44I'
        else
            set ampAbilityId = 'A30E'
            call UnitAddAbilityToTimed(target, 'A3C0' - 1 + level, 1, 3.5, 'B38G')
            set slowAbilityId = 'A3C0' - 1 + level
        endif
        call TimerStart(t, .1, true, function OnDecrepifyPoll)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_AMP_ABILITY, ampAbilityId)
        call SaveInteger(HY, h, HY_KEY_SLOW_ABILITY, slowAbilityId)
        call UnitAddPermanentAbility(target, ampAbilityId)
        call UnitMakeAbilityPermanent(target, true, ampAbilityId)

        set t = null
    endfunction

    function DecrepifyOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(target), GetUnitY(target), 0)
        local integer level = GetUnitAbilityLevel(caster, DECREPIFY_ABILITY_ID)
        local trigger t
        local integer h

        call UnitAddAbility(dummy, DECREPIFY_DUMMY_ABILITY_ID)
        call SetUnitAbilityLevel(dummy, DECREPIFY_DUMMY_ABILITY_ID, level)
        call IssueTargetOrderById(dummy, 852486, target)

        if GetUnitTypeId(target) == 'n0FJ' or GetUnitTypeId(target) == 'n0FI' or GetUnitTypeId(target) == 'n0F6' or GetUnitTypeId(target) == 'n0FH' then
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call TriggerRegisterTimerEvent(t, 1.5 + .5 * level, false)
            call TriggerRegisterDeathEvent(t, target)
            call TriggerAddCondition(t, Condition(function OnTombstoneDecrepifyEnd))
            call SaveUnitHandle(HY, h, HY_KEY_TOMB_TARGET, target)
            call SetUnitVertexColor(target, 50, 255, 50, 150)
            call SaveEffectHandle(HY, h, HY_KEY_TOMB_FX, AddSpecialEffect("Abilities\\Spells\\Undead\\Cripple\\CrippleTarget.mdl", GetUnitX(target), GetUnitY(target)))
            set t = null
        else
            call ApplyDecrepifyEffects(caster, target, level)
        endif

        set caster = null
        set target = null
        set dummy = null
    endfunction

    function DecrepifyOnSpellCast takes nothing returns nothing
        local unit target = GetSpellTargetUnit()
        if not ((IsUnitType(target, UNIT_TYPE_STRUCTURE) == false and IsUnitMagicImmune(target) == false) or GetUnitTypeId(target) == 'n0FJ' or GetUnitTypeId(target) == 'n0FI' or GetUnitTypeId(target) == 'n0F6' or GetUnitTypeId(target) == 'n0FH') then
            call EXStopUnit(GetTriggerUnit())
            call InterfaceErrorForPlayer(GetOwningPlayer(GetTriggerUnit()), "非法目标")
        endif
        set target = null
    endfunction

endscope
