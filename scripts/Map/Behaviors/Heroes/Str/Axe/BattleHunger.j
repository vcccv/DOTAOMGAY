
scope BattleHunger

    globals
        constant integer SKILL_INDEX_BATTLE_HUNGER = GetHeroSKillIndexBySlot(HERO_INDEX_AXE, 2)

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_TICKS = 34

        private integer enumAfflictedCount = 0
    endglobals

    private function OnHungerMonitor takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer ticks = LoadInteger(HY, h, HY_KEY_TICKS)
        local real damage = (level + 1) * 8
        local integer duration = 10
        local unit killer
        if GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT then
            if GetTriggerEvalCount(trig) > 1 and GetSpellAbilityId() == 'A0S1' and not UnitHasSpellShield(GetSpellTargetUnit()) and target == GetSpellTargetUnit() then
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            endif
        elseif GetTriggerEventId() == EVENT_PLAYER_UNIT_SPELL_EFFECT then
            if FDX(GetSpellAbilityId()) and GetSpellTargetUnit() == target then
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            endif
        elseif GetTriggerEventId() == EVENT_PLAYER_UNIT_DEATH then
            if IsUnitIllusion(GetTriggerUnit()) == false and GetUnitTypeId(GetTriggerUnit()) != 'u00S' then
                set killer = GetKillingUnit()
                if OZX(killer) then
                    set killer = PlayerHeroes[GetPlayerId(GetOwningPlayer(killer))]
                endif
                if GetTriggerUnit() == target or killer == target then
                    call FlushChildHashtable(HY, h)
                    call DestroyTrigger(trig)
                    call UnitRemoveAbility(target, 'A1W2')
                    call UnitRemoveAbility(target, 'B0DO')
                endif
            endif
        else
            set ticks = ticks + 1
            call SaveInteger(HY, h, HY_KEY_TICKS, ticks)
            if GetUnitAbilityLevel(target, 'A1W2') == 0 or ticks == duration then
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
                call UnitRemoveAbility(target, 'A1W2')
                call UnitRemoveAbility(target, 'B0DO')
            endif
            call UnitDamageTargetEx(caster, target, 1, damage)
        endif
        set trig = null
        set caster = null
        set target = null
        set killer = null
        return false
    endfunction

    private function ApplyBattleHunger takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A0S1')
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Demon\\ReviveDemon\\ReviveDemon.mdl", target, "overhead"))
        call UnitAddPermanentAbility(target, 'A1W2')
        call TriggerRegisterTimerEvent(trig, 1, true)
        call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_DEATH)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_EFFECT)
        call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(trig, Condition(function OnHungerMonitor))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveInteger(HY, h, HY_KEY_TICKS, 0)
        set caster = null
        set target = null
        set trig = null
    endfunction

    private function OnCountAfflicted takes nothing returns nothing
        if GetUnitAbilityLevel(GetEnumUnit(), 'B0DO') > 0 then
            set enumAfflictedCount = enumAfflictedCount + 1
        endif
    endfunction

    private function OnSpeedBonusTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local group g = AllocationGroup(301)
        set TempUnit = owner
        set enumAfflictedCount = 0
        call GroupEnumUnitsInRange(g, 0, 0, 9999, Condition(function FilterLivingEnemyNonStructureNonWard))
        call ForGroup(g, function OnCountAfflicted)
        call DeallocateGroup(g)
        if enumAfflictedCount == 0 then
            if GetUnitAbilityLevel(owner, 'B0EZ') > 0 then
                call UnitRemoveAbility(owner, 'A2AO')
                call UnitRemoveAbility(owner, 'B0EZ')
            endif
        elseif GetUnitAbilityLevel(owner, 'A2AO') != enumAfflictedCount then
            call UnitAddPermanentAbility(owner, 'A2AO')
            // 避免死亡时调整光环等级引发崩溃
            if UnitAlive(owner) then
                call SetUnitAbilityLevel(owner, 'A2AO', enumAfflictedCount)
            endif
        endif
        set trig = null
        set owner = null
        set g = null
        return false
    endfunction

    function BattleHungerOnLearn takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = GetTriggerUnit()
        call TriggerRegisterTimerEvent(trig, .1, true)
        call TriggerAddCondition(trig, Condition(function OnSpeedBonusTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, owner)
        set trig = null
        set owner = null
    endfunction

    // 战斗饥渴
    function BattleHungerOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call ApplyBattleHunger()
        endif
    endfunction

endscope
