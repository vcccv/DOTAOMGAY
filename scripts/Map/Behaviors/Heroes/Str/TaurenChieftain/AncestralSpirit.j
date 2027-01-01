
scope AncestralSpirit

    globals
        constant integer SKILL_INDEX_ANCESTRAL_SPIRIT = GetHeroSKillIndexBySlot(HERO_INDEX_TAUREN_CHIEFTAIN, 2)
    endglobals

    private function OnBuffExpired takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit caster = LoadUnitHandle(ObjectHashTable, h, 0)
        call UnitSubStateBonus(caster, LoadInteger(ObjectHashTable, h, 3), UNIT_BONUS_ATTACK_DAMAGE)
        call J8X(caster, R2I(LoadReal(ObjectHashTable, h, 0)))
        call DestroyTimerAndFlushHT_P(tm)
        set tm = null
        set caster = null
    endfunction

    private function OnTouchEnemyFilter takes nothing returns boolean
        local unit target = GetFilterUnit()
        local group g = LoadGroupHandle(ObjectHashTable, XK[0], 2)
        if UnitAlive(target) and IsUnitEnemy(Temp__ArrayUnit[0], GetOwningPlayer(target)) and not IsUnitWard(target) and IsUnitInGroup(target, g) == false and IsUnitType(target, UNIT_TYPE_STRUCTURE) == false then
            if IsUnitType(target, UNIT_TYPE_HERO) then
                call SaveInteger(ObjectHashTable, XK[0], 4, LoadInteger(ObjectHashTable, XK[0], 4) + 1)
            else
                call SaveInteger(ObjectHashTable, XK[0], 3, LoadInteger(ObjectHashTable, XK[0], 3) + 1)
            endif
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\AbsorbMana\\AbsorbManaBirthMissile.mdl", target, "chest"))
            call UnitDamageTargetEx(Temp__ArrayUnit[0], target, 1, XK[1])
            call GroupAddUnit(g, target)
        endif
        set g = null
        set target = null
        return false
    endfunction

    private function OnReturnUpdate takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local integer bonusDmg
        local integer creepHits
        local integer heroHits
        local unit caster = LoadUnitHandle(ObjectHashTable, h, 0)
        local unit spirit = LoadUnitHandle(ObjectHashTable, h, 1)
        local real tx = GetWidgetX(caster)
        local real ty = GetWidgetY(caster)
        local real x = GetWidgetX(spirit)
        local real y = GetWidgetY(spirit)
        local real angle = Atan2(ty - y, tx - x)
        local real speedBonus
        local integer activeCount
        if LoadBoolean(ObjectHashTable, GetHandleId(spirit), 'A1AA') then
            set spirit = null
            set caster = null
            set tm = null
            return
        endif
        set x = x + 15 * Cos(angle)
        set y = y + 15 * Sin(angle)
        call SetUnitX(spirit, x)
        call SetUnitY(spirit, y)
        call SetUnitFacing(spirit, angle * bj_RADTODEG)
        set Temp__ArrayUnit[0] = caster
        set XK[0] = h
        set XK[1] = LoadInteger(ObjectHashTable, h, 2)
        call GroupEnumUnitsInArea(AK, x, y, 300, Condition(function OnTouchEnemyFilter))
        if 100 > SquareRoot((x - tx) * (x - tx) + (y - ty) * (y - ty)) then
            set bonusDmg = LoadInteger(ObjectHashTable, h, 1)
            set creepHits = LoadInteger(ObjectHashTable, h, 3)
            set heroHits = LoadInteger(ObjectHashTable, h, 4)
            if heroHits + creepHits > 0 then
                set speedBonus = creepHits + heroHits * 5
                set bonusDmg = creepHits * (3 * bonusDmg + 3) + heroHits * 10 * bonusDmg
                call UnitAddAbilityLevel1ToTimed(caster, 'C015', 'C015', 9)
                call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\AbsorbMana\\AbsorbManaBirthMissile.mdl", caster, "chest"))
                call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\AbsorbMana\\AbsorbManaBirthMissile.mdl", caster, "origin"))
                call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\AbsorbMana\\AbsorbManaBirthMissile.mdl", caster, "hand,left"))
                call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\AbsorbMana\\AbsorbManaBirthMissile.mdl", caster, "hand,right"))
                call SaveInteger(ObjectHashTable, h, 3, bonusDmg)
                call SaveReal(ObjectHashTable, h, 0, speedBonus)
                call J6X(caster, R2I(speedBonus))
                call UnitAddStateBonus(caster, bonusDmg, UNIT_BONUS_ATTACK_DAMAGE)
                call TimerStart(tm, 9, false, function OnBuffExpired)
            else
                call DestroyTimerAndFlushHT_P(tm)
            endif
            set h = GetHandleId(caster)
            set activeCount = LoadInteger(ObjectHashTable, h, 'A1A8')
            call SaveInteger(ObjectHashTable, h, 'A1A8', activeCount - 1)
            if activeCount == 1 then
                call ToggleSkill.SetState(caster, 'A1A8', false)
            endif
            call FlushChildHashtable(ObjectHashTable, GetHandleId(spirit))
            call RemoveUnit(spirit)
        endif
        set spirit = null
        set caster = null
        set tm = null
    endfunction

    private function OnRoamUpdate takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local integer tick = LoadInteger(ObjectHashTable, h, 0)
        local unit caster = LoadUnitHandle(ObjectHashTable, h, 0)
        local unit spirit = LoadUnitHandle(ObjectHashTable, h, 1)
        local real x = GetWidgetX(spirit)
        local real y = GetWidgetY(spirit)
        set Temp__ArrayUnit[0] = caster
        set XK[0] = h
        set XK[1] = LoadInteger(ObjectHashTable, h, 2)
        call GroupEnumUnitsInArea(AK, x, y, 300, Condition(function OnTouchEnemyFilter))
        // 'A1A8' == 发动返回技能
        if tick == 80 or LoadBoolean(ObjectHashTable, GetHandleId(caster), 'A1A8') or LoadBoolean(ObjectHashTable, GetHandleId(spirit), 'A1A8') then
            call UnitAddAbility(spirit, 'Aloc')
            call SetUnitAnimationByIndex(spirit, 1)
            call IssueImmediateOrderById(spirit, 851972)
            call SaveBoolean(ObjectHashTable, h, 0, true)
            call TimerStart(tm, .025, true, function OnReturnUpdate)
            set spirit = null
            set caster = null
            set tm = null
            return
        endif
        call SetUnitMoveSpeed(spirit, GetHeroMoveSpeed(caster))
        call SaveInteger(ObjectHashTable, h, 0, tick + 1)
        set spirit = null
        set caster = null
        set tm = null
    endfunction

    // 先祖之魂 - 返回
    function AncestralSpiritReturnOnSpellEffect takes nothing returns nothing
        local timer tm = CreateTimer()
        local unit caster = GetTriggerUnit()
        call SaveUnitHandle(ObjectHashTable, GetHandleId(tm), 0, caster)
        call SaveBoolean(ObjectHashTable, GetHandleId(caster), 'A1A8', true)
        set tm = null
        set caster = null
    endfunction

    // 先祖之魂
    function AncestralSpiritOnSpellEffect takes nothing returns nothing
        local timer tm = CreateTimer()
        local unit caster = GetTriggerUnit()
        local player casterPlayer = GetOwningPlayer(caster)
        local unit spirit = CreateUnit(casterPlayer, 'h07U', GetSpellTargetX(), GetSpellTargetY(), GetUnitFacing(caster) - 180)
        local integer h = GetHandleId(tm)
        local integer level = GetUnitAbilityLevel(caster, 'A1A8')
        call UnitAddAbility(spirit, 'Aloc')
        call UnitRemoveAbility(spirit, 'Aloc')
        call ShowUnit(spirit, false)
        call ShowUnit(spirit, true)
        call SaveBoolean(ObjectHashTable, h, 0, false)
        call SaveUnitHandle(ObjectHashTable, h, 0, caster)
        call SaveUnitHandle(ObjectHashTable, h, 1, spirit)
        call SaveGroupHandle(ObjectHashTable, h, 2, AllocationGroup(273))
        call SaveInteger(ObjectHashTable, h, 0, 0)
        call SaveInteger(ObjectHashTable, h, 1, level)
        call SaveInteger(ObjectHashTable, h, 2, 20 + 40 * level)
        call SaveInteger(ObjectHashTable, h, 3, 0)
        call SaveInteger(ObjectHashTable, h, 4, 0)
        set h = GetHandleId(caster)
        call SaveBoolean(ObjectHashTable, h, 'A1A8', false)
        call SaveInteger(ObjectHashTable, h, 'A1A8', LoadInteger(ObjectHashTable, h, 'A1A8') + 1)
        call SaveUnitHandle(ObjectHashTable, h, 'A1A8', spirit)

        call ToggleSkill.SetState(caster, 'A1A8', true)

        call TriggerRegisterUnitEvent(UnitEventMainTrig, spirit, EVENT_UNIT_SPELL_EFFECT)
        call TriggerRegisterUnitEvent(UnitEventMainTrig, spirit, EVENT_UNIT_SPELL_CAST)

        // 同步先祖之魂技能
        call UnitAddAbility(spirit, 'A21J')
        call UnitAddAbility(spirit, 'Aetl')
        if GetUnitAbilityLevel(caster, 'A1AA') > 0 then
            call UnitAddAbility(spirit, 'A2LK')
        endif
        if GetUnitAbilityLevel(caster, 'A1CD') > 0 then
            call UnitAddPermanentAbility(spirit, 'A1CQ')
        endif
        call SaveUnitHandle(ObjectHashTable, GetHandleId(spirit), 'A1A8', caster)
        call TimerStart(tm, .1, true, function OnRoamUpdate)
        set spirit = null
        set caster = null
        set tm = null
        set casterPlayer = null
    endfunction

endscope
