scope ThunderStrike

    globals
        private constant integer THUNDER_STRIKE_ABILITY_ID = 'A1TV'
        private constant integer THUNDER_STRIKE_DUMMY_ABILITY_ID = 'A1U7'
        private constant integer THUNDER_STRIKE_DEBUFF_ABILITY_ID = 'A42Q'
        private constant integer THUNDER_STRIKE_BUFF_ID = 'B0HH'

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_DUMMY = 19

        private unit enumPrimaryTarget = null
        private unit enumCaster = null
        private integer enumLevel = 0
    endglobals

    private function OnEnumStrikeSplash takes nothing returns nothing
        if enumPrimaryTarget != GetEnumUnit() then
            call UnitDamageTargetEx(enumCaster, GetEnumUnit(), 1, enumLevel * 20 + 20)
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Weapons\\Bolt\\BoltImpact.mdl", GetEnumUnit(), "chest"))
        endif
    endfunction

    private function OnStrikeTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local group g
        local integer count = GetTriggerEvalCount(t)
        local unit groundDummy = null

        call SetUnitX(dummy, GetUnitX(target))
        call SetUnitY(dummy, GetUnitY(target))
        if count == 1 or count == 100 or count == 200 or count == 300 then
            set g = AllocationGroup(444)
            if IsUnitDeath(target) then
                set groundDummy = CreateUnit(GetOwningPlayer(target), 'e00C', GetUnitX(target), GetUnitY(target), 0)
                call UnitApplyTimedLife(groundDummy, 'BTLF', .2)
                call IssueTargetOrderById(dummy, 852119, groundDummy)
                set groundDummy = null
            else
                call IssueTargetOrderById(dummy, 852119, target)
                call UnitDamageTargetEx(caster, target, 1, level * 20 + 20)
            endif
            call AttachEffectUntilDeathOrTimeout("war3mapImported\\ThunderStorm_Groundeffect.mdx", target, "origin", .6)
            set TempUnit = caster
            set enumCaster = caster
            set enumPrimaryTarget = target
            set enumLevel = level
            call GroupEnumUnitsInArea(g, GetUnitX(target), GetUnitY(target), 240, Condition(function FilterLivingEnemyNonStructureNonWard))
            call ForGroup(g, function OnEnumStrikeSplash)
            call DeallocateGroup(g)
            set enumCaster = null
            set enumPrimaryTarget = null
            set g = null
        endif
        if GetUnitAbilityLevel(target, THUNDER_STRIKE_DEBUFF_ABILITY_ID) == 0 or GetTriggerEvalCount(t) == 300 then
            call UnitRemoveAbility(target, THUNDER_STRIKE_DEBUFF_ABILITY_ID)
            call UnitRemoveAbility(target, THUNDER_STRIKE_BUFF_ID)
            call KillUnit(dummy)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set t = null
        set caster = null
        set target = null
        set dummy = null
        return false
    endfunction

    private function StartThunderStrike takes unit caster, unit target returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local integer level = GetUnitAbilityLevel(caster, THUNDER_STRIKE_ABILITY_ID)
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e02P', GetUnitX(target), GetUnitY(target), 0)

        call UnitAddPermanentAbility(dummy, THUNDER_STRIKE_DUMMY_ABILITY_ID)
        call SetUnitAbilityLevel(dummy, THUNDER_STRIKE_DUMMY_ABILITY_ID, level)
        call UnitAddPermanentAbility(dummy, 'Aloc')
        call UnitAddPermanentAbility(target, THUNDER_STRIKE_DEBUFF_ABILITY_ID)
        call TriggerRegisterTimerEvent(t, .02, true)
        call TriggerAddCondition(t, Condition(function OnStrikeTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)

        set dummy = null
        set t = null
    endfunction

    private function OnStartTimer takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        call StartThunderStrike(LoadUnitHandle(HY, h, 0), LoadUnitHandle(HY, h, 1))
        call FlushChildHashtable(HY, h)
        call DestroyTimer(t)
        set t = null
    endfunction

    function ThunderStrikeOnSpellEffect takes nothing returns nothing
        local timer t
        local integer h

        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            set t = CreateTimer()
            set h = GetHandleId(t)
            call TimerStart(t, 0, false, function OnStartTimer)
            call SaveUnitHandle(HY, h, 0, GetTriggerUnit())
            call SaveUnitHandle(HY, h, 1, GetSpellTargetUnit())
            set t = null
        endif
    endfunction

endscope
