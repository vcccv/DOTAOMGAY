scope Dispersion

    // 折射自身减伤在 DamageSystem.j 中统一执行，此处负责向周围敌方扩散反弹伤害
    private function OnDamaged takes nothing returns boolean
        local unit owner = GetTriggerUnit()
        local real damageValue = GetEventDamage()
        local integer level = GetUnitAbilityLevel(owner, 'A0NA')
        local group enumGroup = null
        local real dist
        local real factor
        local real reflectDamage
        local unit first = null
        if IsDamageValidForProcessing(damageValue) and FK and UnitAlive(owner) and not IsUnitBroken(owner) then
            set enumGroup = AllocationGroup(392)
            if not Mode__RearmCombos and GetHeroMainAttributesType(owner) == HERO_ATTRIBUTE_STR then
                set reflectDamage = damageValue * (.06 + .02 * level)
            else
                set reflectDamage = damageValue * (.06 + .04 * level)
            endif
            call GroupEnumUnitsInRange(enumGroup, GetUnitX(owner), GetUnitY(owner), 1025, null)
            set Temp__ArrayPlayer[8191] = GetOwningPlayer(owner)
            loop
                set first = FirstOfGroup(enumGroup)
                exitwhen first == null
                call GroupRemoveUnit(enumGroup, first)
                // 敌对单位 存活 不是建筑不是守卫 不是魔免
                if IsUnitEnemy(first, Temp__ArrayPlayer[8191]) and IsAliveNotStrucNotWard(first) and not IsUnitMagicImmune(first) then
                    set dist = GetUnitDistanceEx(owner, first) - 25
                    set factor = (1000 - dist) / 700
                    if factor > 1. then
                        set factor = 1.
                    endif
                    if factor > 0 then
                        call UnitDamageTargetEx(owner, first, 11, reflectDamage * factor)
                        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\DeathandDecay\\DeathandDecayDamage.mdl", first, "chest"))
                    endif
                endif
            endloop
            set first = null
            call DeallocateGroup(enumGroup)
            set enumGroup = null
        endif
        set owner = null
        return false
    endfunction

    function DispersionOnLearn takes nothing returns nothing
        local trigger trig = CreateTrigger()
        call TriggerRegisterUnitEvent(trig, GetTriggerUnit(), EVENT_UNIT_DAMAGED)
        call TriggerAddCondition(trig, Condition(function OnDamaged))
        set trig = null
    endfunction

endscope
