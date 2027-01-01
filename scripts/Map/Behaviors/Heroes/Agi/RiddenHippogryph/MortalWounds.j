scope MortalWounds

    globals
        private boolean isDealingDamage = false

        private constant integer HY_KEY_ATTACKER = 0
        private constant integer HY_KEY_TARGET = 1
        private constant integer HY_KEY_DAMAGE = 0
        private constant integer HY_KEY_TICKS = 0
        private constant integer HY_KEY_EFFECT = 3
    endglobals

    private function OnBleedTick takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local unit attacker = LoadUnitHandle(HY, h, HY_KEY_ATTACKER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real damage = LoadReal(HY, h, HY_KEY_DAMAGE)
        local integer ticks = LoadInteger(HY, h, HY_KEY_TICKS) + 1
        if attacker == null or target == null or damage == .0 or ticks > 3 then
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT))
            call PauseTimer(t)
            call FlushChildHashtable(HY, h)
            call DestroyTimer(t)
        else
            set isDealingDamage = true
            call UnitDamageTargetEx(attacker, target, 2, damage)
            set isDealingDamage = false
            call DestroyEffect(AddSpecialEffectTarget("war3mapImported\\BloodRiteTarget.mdx", target, "origin"))
            call SaveInteger(HY, h, HY_KEY_TICKS, ticks)
            if ticks == 3 then
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT))
                call PauseTimer(t)
                call FlushChildHashtable(HY, h)
                call DestroyTimer(t)
            endif
        endif
        set t = null
        set attacker = null
        set target = null
    endfunction

    // 致命创伤属于 英雄攻击 普通伤害 即物理伤害（由 DamageSystem.j 直接调用）
    function MortalWoundsOnDamage takes unit attacker, unit target returns nothing
        local timer t = null
        local integer h
        if GetEventDamage() > 20 and isDealingDamage == false and not IsUnitBroken(attacker) and GetUnitPseudoRandom(attacker, 'A460', 30) then
            set t = CreateTimer()
            set h = GetHandleId(t)
            call TimerStart(t, 1, true, function OnBleedTick)
            call SaveUnitHandle(HY, h, HY_KEY_ATTACKER, attacker)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call SaveReal(HY, h, HY_KEY_DAMAGE, GetEventDamage() * (.05 * GetUnitAbilityLevel(attacker, 'A460') + .25))
            call SaveEffectHandle(HY, h, HY_KEY_EFFECT, AddSpecialEffectTarget("Abilities\\Spells\\Other\\Stampede\\StampedeMissileDeath.mdl", target, "origin"))
            set t = null
        endif
    endfunction

endscope
