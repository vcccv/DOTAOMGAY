scope ArcticBurn

    globals
        private constant integer HT_KEY_UNIT = 0
        private constant integer HT_KEY_TICKS = 0
        private constant integer HT_KEY_LEVEL = 0
        private constant integer HT_KEY_EFFECT = 1
        private constant integer HT_KEY_OFFSET = 2
    endglobals

    private function HasBurnDebuff takes unit target returns boolean
        return GetUnitAbilityLevel(target, 'C100') > 0 or GetUnitAbilityLevel(target, 'C101') > 0 or GetUnitAbilityLevel(target, 'C102') > 0 or GetUnitAbilityLevel(target, 'C103') > 0
    endfunction

    private function EndBurn takes timer t, unit target returns nothing
        local integer h = GetHandleId(t)
        local integer offset = LoadInteger(ObjectHashTable, h, HT_KEY_OFFSET)
        call RemoveSavedHandle(ObjectHashTable, GetHandleId(target), 'A332')
        call UnitRemoveAbility(target, 'C100' + offset)
        call UnitRemoveAbility(target, 'D100' + offset)
        call DestroyEffect(LoadEffectHandle(ObjectHashTable, h, HT_KEY_EFFECT))
        call DestroyTimerAndFlushHT_P(t)
    endfunction

    private function OnBurnTick takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local integer ticks = LoadInteger(ObjectHashTable, h, HT_KEY_TICKS) + 1
        local integer offset = LoadInteger(ObjectHashTable, h, HT_KEY_OFFSET)
        local unit target = LoadUnitHandle(ObjectHashTable, h, HT_KEY_UNIT)

        // 由同一计时器负责第 5 次生命移除和到期清理，驱散时不再结算。
        if IsUnitDeath(target) or GetUnitAbilityLevel(target, 'C100' + offset) == 0 or GetUnitAbilityLevel(target, 'D100' + offset) == 0 then
            call EndBurn(t, target)
        else
            call SetWidgetLife(target, RMaxBJ(.406, GetWidgetLife(target) * .91))
            if ticks >= 5 then
                call EndBurn(t, target)
            else
                call SaveInteger(ObjectHashTable, h, HT_KEY_TICKS, ticks)
            endif
        endif
        set t = null
        set target = null
    endfunction

    private function ApplyBurnDebuff takes unit target, integer abilLevelOffset returns nothing
        local timer t = LoadTimerHandle(ObjectHashTable, GetHandleId(target), 'A332')
        local integer h
        if t != null then
            // 被驱散后同一秒再次命中，先结束旧计时，避免旧轮次清掉新减速。
            call EndBurn(t, target)
        endif
        set t = CreateTimer()
        set h = GetHandleId(t)
        call UnitAddPermanentAbility(target, 'C100' + abilLevelOffset)
        call SaveTimerHandle(ObjectHashTable, GetHandleId(target), 'A332', t)
        call SaveUnitHandle(ObjectHashTable, h, HT_KEY_UNIT, target)
        call SaveEffectHandle(ObjectHashTable, h, HT_KEY_EFFECT, AddSpecialEffectTarget("Abilities\\Spells\\Other\\FrostDamage\\FrostDamage.mdl", target, "chest"))
        call SaveInteger(ObjectHashTable, h, HT_KEY_TICKS, 0)
        call SaveInteger(ObjectHashTable, h, HT_KEY_OFFSET, abilLevelOffset)
        call TimerStart(t, 1, true, function OnBurnTick)
        set t = null
    endfunction

    private function OnAttackDamageWait takes nothing returns boolean
        local unit attacker = null
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        if GetTriggerEventId() != EVENT_UNIT_DAMAGED then
            call DestroyTrigger(t)
            call FlushChildHashtable(ObjectHashTable, h)
            set t = null
            return false
        endif
        set attacker = GetEventDamageSource()
        if attacker == LoadUnitHandle(ObjectHashTable, h, HT_KEY_UNIT) and GetEventDamage() > 5 then
            if HasBurnDebuff(GetTriggerUnit()) == false then
                call ApplyBurnDebuff(GetTriggerUnit(), LoadInteger(ObjectHashTable, h, HT_KEY_LEVEL) - 1)
            endif
            call DestroyTrigger(t)
            call FlushChildHashtable(ObjectHashTable, h)
        endif
        set t = null
        set attacker = null
        return false
    endfunction

    private function WatchAttackDamage takes unit attacker, unit target returns nothing
        local trigger t = CreateTrigger()
        call SaveUnitHandle(ObjectHashTable, GetHandleId(t), HT_KEY_UNIT, attacker)
        call TriggerRegisterUnitEvent(t, target, EVENT_UNIT_DAMAGED)
        call TriggerRegisterTimerEvent(t, 3, false)
        call SaveInteger(ObjectHashTable, GetHandleId(t), HT_KEY_LEVEL, GetUnitAbilityLevel(attacker, 'A332'))
        call TriggerAddCondition(t, Condition(function OnAttackDamageWait))
        set t = null
    endfunction

    private function TryMarkTarget takes unit attacker, unit target returns nothing
        if GetUnitAbilityLevel(attacker, 'D029') == 1 and not IsUnitWard(target) and HasBurnDebuff(target) == false and IsUnitType(target, UNIT_TYPE_STRUCTURE) == false and IsUnitEnemy(attacker, GetOwningPlayer(target)) and GetUnitTypeId(target) != 'n00L' then
            call WatchAttackDamage(attacker, target)
        endif
    endfunction

    function ArcticBurnOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        if GetUnitTypeId(caster) != 'N0MA' and GetUnitTypeId(caster) != 'N0MO' and GetUnitTypeId(caster) != 'N0MB' and GetUnitTypeId(caster) != 'N0MC' then
            call FixUnitSkillsBug(caster)
            call UnitAddAbilityLevel1ToTimed(caster, 'C029', 'D029', 6)
        else
            call KillTreeByCircle(GetUnitX(caster), GetUnitY(caster), 200)
        endif
        set caster = null
    endfunction

    function ArcticBurnOnPreAttack takes nothing returns nothing
        call TryMarkTarget(DESource, DETarget)
    endfunction

    function ArcticBurnOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("ArcticBurnOnPreAttack", -2)
    endfunction

endscope
