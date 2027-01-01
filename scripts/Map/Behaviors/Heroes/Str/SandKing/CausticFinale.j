scope CausticFinale

    globals
        private constant integer HY_KEY_CASTER = 0
        private constant integer HY_KEY_TARGET = 1
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_TIMER = 2
        private constant integer HY_KEY_DEBUFF_FX = 10
        private constant integer HY_KEY_PLAGUE_FX = 0

        // 目标与攻击者分别索引。近战、远程攻击次数和远程注毒奇偶彼此独立。
        private HashTable attackCounts = 0
        private constant key ATTACKER_INDEX
        private integer nextAttacker = 0
    endglobals

    private function OnEffectExpired takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        call DestroyEffect(LoadEffectHandle(HY, GetHandleId(tm), HY_KEY_PLAGUE_FX))
        call DestroyTimerAndFlushHT_HY(tm)
        set tm = null
    endfunction

    private function SpawnPlagueEffect takes unit victim returns nothing
        local timer tm = CreateTimer()
        call TimerStart(tm, 1, false, function OnEffectExpired)
        call SaveEffectHandle(HY, GetHandleId(tm), HY_KEY_PLAGUE_FX, AddSpecialEffectTarget("Abilities\\Spells\\Undead\\PlagueCloud\\PlagueCloudCaster.mdl", victim, "chest"))
        set tm = null
    endfunction

    private function Detonate takes unit caster, unit victim, integer level, boolean halfDamage returns nothing
        local group g = AllocationGroup(385)
        local real damage = 50 + 40 * level
        local unit target
        if level == 4 then
            set damage = 220
        endif
        if halfDamage then
            set damage = damage / 2
        endif
        call SpawnPlagueEffect(victim)
        // 半额爆裂也可能击杀另一个带毒单位，连锁爆炸各自使用局部的伤害与来源。
        call GroupEnumUnitsInArea(g, GetUnitX(victim), GetUnitY(victim), 400, null)
        loop
            set target = FirstOfGroup(g)
            exitwhen target == null
            call GroupRemoveUnit(g, target)
            if not IsUnitMagicImmune(target) and IsUnitEnemy(caster, GetOwningPlayer(target)) and IsAliveNotStrucNotWard(target) then
                call UnitDamageTargetEx(caster, target, 1, damage)
                call UnitAddAbilityToTimed(target, 'A38I', 1, 3., 'B38I')
            endif
        endloop
        call DeallocateGroup(g)
        set g = null
        set target = null
    endfunction

    private function ClearPoison takes unit victim, trigger trig returns nothing
        local integer h = GetHandleId(trig)
        local timer tm = LoadTimerHandle(HY, h, HY_KEY_TIMER)
        call DisableTrigger(trig)
        call RemoveSavedHandle(HY, GetHandleId(victim), 'CFNL')
        call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_DEBUFF_FX))
        call PauseTimer(tm)
        call DestroyTimer(tm)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        set tm = null
    endfunction

    private function OnDebuffEnd takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit victim = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local boolean expired = GetTriggerEventId() != EVENT_WIDGET_DEATH

        // 到期半额爆裂若恰好击杀目标，已经结束的毒素不应再触发死亡爆裂。
        call ClearPoison(victim, trig)
        if GetUnitTypeId(victim) != 0 then
            call UnitRemoveAbility(victim, 'A348')
            call UnitRemoveAbility(victim, 'B03F')
            call Detonate(caster, victim, level, expired)
        endif
        set trig = null
        set caster = null
        set victim = null
        return false
    endfunction

    private function ApplyDebuff takes unit attacker, unit target, integer level returns nothing
        local integer targetH = GetHandleId(target)
        local trigger trig = LoadTriggerHandle(HY, targetH, 'CFNL')
        local integer h
        local timer tm
        if trig == null then
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            set tm = CreateTimer()
            call TriggerRegisterDeathEvent(trig, target)
            call TriggerRegisterTimerExpireEvent(trig, tm)
            call TriggerAddCondition(trig, Condition(function OnDebuffEnd))
            call SaveTimerHandle(HY, h, HY_KEY_TIMER, tm)
            call SaveTriggerHandle(HY, targetH, 'CFNL', trig)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call SaveEffectHandle(HY, h, HY_KEY_DEBUFF_FX, AddSpecialEffectTarget("Abilities\\Spells\\Other\\AcidBomb\\BottleImpact.mdl", target, "chest"))
            call UnitAddPermanentAbility(target, 'A348')
        else
            set h = GetHandleId(trig)
            set tm = LoadTimerHandle(HY, h, HY_KEY_TIMER)
        endif
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, attacker)
        call TimerStart(tm, 8., false, null)
        set trig = null
        set tm = null
    endfunction

    private function OnHit takes unit attacker, unit target, integer level returns nothing
        local Table counts = attackCounts[GetHandleId(target)]
        local Table owner = Table[GetHandleId(attacker)]
        local integer id = owner.integer[ATTACKER_INDEX]
        local integer threshold = 5
        local boolean inject = true
        local boolean burst
        // 移除攻击者后，即使句柄被新单位复用也不继承此前的命中进度。
        if id == 0 then
            set nextAttacker = nextAttacker + 1
            set id = nextAttacker
            set owner.integer[ATTACKER_INDEX] = id
        endif
        if IsUnitType(attacker, UNIT_TYPE_MELEE_ATTACKER) then
            set id = -id
            set threshold = 3
        else
            set inject = counts.boolean[id]
            set counts.boolean[id] = not inject
        endif
        set counts.integer[id] = counts.integer[id] + 1
        set burst = counts.integer[id] >= threshold
        if burst then
            set counts.integer[id] = 0
        endif
        if inject then
            call ApplyDebuff(attacker, target, level)
        endif
        if burst then
            call Detonate(attacker, target, level, true)
        endif
    endfunction

    function CausticFinaleOnAttackHit takes nothing returns nothing
        local integer level = GetUnitAbilityLevel(DESource, 'A0FA')
        if level > 0 and not IsUnitBroken(DESource) and UnitAlive(DETarget) then
            call OnHit(DESource, DETarget, level)
        endif
    endfunction

    function CausticFinaleOnDeath takes nothing returns nothing
        call attackCounts.remove(GetHandleId(UEDyingUnit))
    endfunction

    private function OnTargetRemoved takes nothing returns boolean
        local unit target = GetIndexedUnit()
        local trigger trig = LoadTriggerHandle(HY, GetHandleId(target), 'CFNL')
        call attackCounts.remove(GetHandleId(target))
        if trig != null then
            call ClearPoison(target, trig)
        endif
        set trig = null
        set target = null
        return true
    endfunction

    function CausticFinaleOnInitializer takes nothing returns nothing
        if attackCounts == 0 then
            set attackCounts = HashTable.create()
            call OnUnitDeindex(function OnTargetRemoved)
        endif
        call RegisterUnitDeathMethod("CausticFinaleOnDeath")
        call RegisterUnitAttackFunc("CausticFinaleOnAttackHit", 2)
    endfunction

endscope
