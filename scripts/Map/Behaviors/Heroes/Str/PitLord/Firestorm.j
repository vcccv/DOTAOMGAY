
scope Firestorm

    globals
        constant integer SKILL_INDEX_FIRESTORM = GetHeroSKillIndexBySlot(HERO_INDEX_PIT_LORD, 1)
    endglobals

    private function OnBurnEnum takes nothing returns nothing
        local unit target = GetEnumUnit()
        if GetUnitAbilityLevel(target, 'D009') == 1 then
            if IsUnitType(target, UNIT_TYPE_STRUCTURE) then
                call UnitDamageTargetEx(Temp__ArrayUnit[0], target, 1, XK[0] / 3)
            else
                call UnitDamageTargetEx(Temp__ArrayUnit[0], target, 1, XK[0])
            endif
        endif
        set target = null
    endfunction

    private function OnWaveHitFilter takes nothing returns boolean
        local unit target = GetFilterUnit()
        local unit caster = Temp__ArrayUnit[0]
        if IsUnitEnemy(caster, GetOwningPlayer(target)) and UnitAlive(target) and not IsUnitWard(target) and IsUnitMagicImmune(target) == false then
            if IsUnitType(target, UNIT_TYPE_STRUCTURE) then
                call UnitDamageTargetEx(caster, target, 1, XK[0] / 3)
            else
                call UnitDamageTargetEx(caster, target, 1, XK[0])
            endif
            call UnitAddAbilityLevel1ToTimed(target, 'C009', 'D009', 2)
            call GroupAddUnit(LoadGroupHandle(ObjectHashTable, XK[1], 1), target)
        endif
        set caster = null
        set target = null
        return false
    endfunction

    private function OnWaveTick takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer count = 0
        local integer h = GetHandleId(tm)
        local integer remaining = LoadInteger(ObjectHashTable, h, 0)
        local real x = LoadReal(ObjectHashTable, h, 0)
        local real y = LoadReal(ObjectHashTable, h, 1)
        local group g = LoadGroupHandle(ObjectHashTable, h, 1)
        set Temp__ArrayUnit[0] = LoadUnitHandle(ObjectHashTable, h, 0)
        set XK[0] = LoadInteger(ObjectHashTable, h, 1)
        call ForGroup(g, function OnBurnEnum)
        call SaveInteger(ObjectHashTable, h, 0, remaining - 1)
        if remaining > 2 then
            set XK[0] = LoadInteger(ObjectHashTable, h, 2)
            set XK[1] = h
            call GroupEnumUnitsInArea(AK, x, y, 400, Condition(function OnWaveHitFilter))
            if remaining == 3 then
                set tm = null
                set g = null
                return
            endif
            loop
            exitwhen count == 12
                call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Demon\\RainOfFire\\RainOfFireTarget.mdl", x + GetRandomReal(50, 275) * Cos(count * 30 * bj_DEGTORAD), y + GetRandomReal(50, 275) * Sin(count * 30 * bj_DEGTORAD)))
                set count = count + 1
            endloop
        elseif remaining == 1 then
            call DeallocateGroup(g)
            call DestroyTimerAndFlushHT_P(tm)
        endif
        set g = null
        set tm = null
    endfunction

    // 火焰风暴
    function FirestormOnSpellEffect takes nothing returns nothing
        local timer tm = CreateTimer()
        local unit caster = GetTriggerUnit()
        local group g = AllocationGroup(378)
        local integer count = 0
        local integer h = GetHandleId(tm)
        local integer level = GetUnitAbilityLevel(caster, 'A01I')
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        loop
        exitwhen count == 12
            call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Demon\\RainOfFire\\RainOfFireTarget.mdl", x + GetRandomReal(50, 275) * Cos(count * 30 * bj_DEGTORAD), y + GetRandomReal(50, 275) * Sin(count * 30 * bj_DEGTORAD)))
            set count = count + 1
        endloop
        call SaveInteger(ObjectHashTable, h, 0, 8)
        call SaveInteger(ObjectHashTable, h, 1, level * 5)
        call SaveInteger(ObjectHashTable, h, 2, 10 + 15 * level)
        call SaveReal(ObjectHashTable, h, 0, x)
        call SaveReal(ObjectHashTable, h, 1, y)
        call SaveUnitHandle(ObjectHashTable, h, 0, caster)
        call SaveGroupHandle(ObjectHashTable, h, 1, g)
        call TimerStart(tm, .9, true, function OnWaveTick)
        set g = null
        set caster = null
        set tm = null
    endfunction

endscope
