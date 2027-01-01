scope BloodRite

    globals
        private constant integer HY_KEY_CASTER = 0
        private constant integer HY_KEY_DAMAGE = 0
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_TICK = 0
        private constant integer HY_KEY_EFFECT = 1
        private constant integer HY_KEY_X = 10
        private constant integer HY_KEY_Y = 11
    endglobals

    private function OnRuneEffectTick takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local real x = LoadReal(HY, h, HY_KEY_X)
        local real y = LoadReal(HY, h, HY_KEY_Y)
        local integer tick = LoadInteger(HY, h, HY_KEY_TICK) + 1
        local string model = "Objects\\Spawnmodels\\NightElf\\NightElfBlood\\NightElfBloodArcher.mdl"
        if tick == 1 then
            call DestroyEffect(AddSpecialEffect(model, x, y))
            call DestroyEffect(AddSpecialEffect(model, x + 50 * Cos(15 * bj_DEGTORAD), y + 50 * Sin(15 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x + 100 * Cos(7 * bj_DEGTORAD), y + 100 * Sin(7 * bj_DEGTORAD)))
        elseif tick == 2 then
            call DestroyEffect(AddSpecialEffect(model, x + 150 * Cos(0 * bj_DEGTORAD), y + 150 * Sin(0 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x + 200 * Cos(340 * bj_DEGTORAD), y + 200 * Sin(340 * bj_DEGTORAD)))
        elseif tick == 3 then
            call DestroyEffect(AddSpecialEffect(model, x + 250 * Cos(325 * bj_DEGTORAD), y + 250 * Sin(325 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x + 300 * Cos(300 * bj_DEGTORAD), y + 300 * Sin(300 * bj_DEGTORAD)))
        elseif tick == 4 then
            call DestroyEffect(AddSpecialEffect(model, x + 350 * Cos(275 * bj_DEGTORAD), y + 350 * Sin(270 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x + 400 * Cos(250 * bj_DEGTORAD), y + 400 * Sin(250 * bj_DEGTORAD)))
        elseif tick == 5 then
            call DestroyEffect(AddSpecialEffect(model, x + 450 * Cos(225 * bj_DEGTORAD), y + 450 * Sin(225 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x + 500 * Cos(200 * bj_DEGTORAD), y + 500 * Sin(200 * bj_DEGTORAD)))
        elseif tick == 6 then
            call DestroyEffect(AddSpecialEffect(model, x + 550 * Cos(175 * bj_DEGTORAD), y + 550 * Sin(175 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x + 570 * Cos(150 * bj_DEGTORAD), y + 570 * Sin(150 * bj_DEGTORAD)))
        elseif tick == 7 then
            call DestroyEffect(AddSpecialEffect(model, x + 570 * Cos(125 * bj_DEGTORAD), y + 570 * Sin(125 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x + 570 * Cos(100 * bj_DEGTORAD), y + 570 * Sin(100 * bj_DEGTORAD)))
        elseif tick == 8 then
            call DestroyEffect(AddSpecialEffect(model, x + 550 * Cos(100 * bj_DEGTORAD), y + 550 * Sin(100 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x + 550 * Cos(90 * bj_DEGTORAD), y + 550 * Sin(90 * bj_DEGTORAD)))
        elseif tick == 9 then
            call DestroyEffect(AddSpecialEffect(model, x + 500 * Cos(70 * bj_DEGTORAD), y + 500 * Sin(70 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x + 450 * Cos(45 * bj_DEGTORAD), y + 450 * Sin(45 * bj_DEGTORAD)))
        elseif tick == 10 then
            call DestroyEffect(AddSpecialEffect(model, x + 450 * Cos(20 * bj_DEGTORAD), y + 450 * Sin(20 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x + 450 * Cos(0 * bj_DEGTORAD), y + 450 * Sin(0 * bj_DEGTORAD)))
        elseif tick == 11 then
            call DestroyEffect(AddSpecialEffect(model, x + 400 * Cos(345 * bj_DEGTORAD), y + 400 * Sin(345 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x + 350 * Cos(330 * bj_DEGTORAD), y + 350 * Sin(330 * bj_DEGTORAD)))
        elseif tick == 12 then
            call DestroyEffect(AddSpecialEffect(model, x + 350 * Cos(315 * bj_DEGTORAD), y + 350 * Sin(315 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x + 350 * Cos(300 * bj_DEGTORAD), y + 350 * Sin(300 * bj_DEGTORAD)))
        elseif tick == 13 then
            call DestroyEffect(AddSpecialEffect(model, x + 350 * Cos(275 * bj_DEGTORAD), y + 350 * Sin(275 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x + 300 * Cos(250 * bj_DEGTORAD), y + 300 * Sin(250 * bj_DEGTORAD)))
        elseif tick == 14 then
            call DestroyEffect(AddSpecialEffect(model, x + 300 * Cos(225 * bj_DEGTORAD), y + 300 * Sin(225 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x + 350 * Cos(200 * bj_DEGTORAD), y + 350 * Sin(200 * bj_DEGTORAD)))
        elseif tick == 15 then
            call DestroyEffect(AddSpecialEffect(model, x + 350 * Cos(180 * bj_DEGTORAD), y + 350 * Sin(180 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x + 400 * Cos(160 * bj_DEGTORAD), y + 400 * Sin(160 * bj_DEGTORAD)))
        elseif tick == 16 then
            call DestroyEffect(AddSpecialEffect(model, x + 400 * Cos(130 * bj_DEGTORAD), y + 400 * Sin(130 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x + 400 * Cos(110 * bj_DEGTORAD), y + 400 * Sin(110 * bj_DEGTORAD)))
        elseif tick == 17 then
            call DestroyEffect(AddSpecialEffect(model, x + 400 * Cos(90 * bj_DEGTORAD), y + 400 * Sin(90 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x + 400 * Cos(70 * bj_DEGTORAD), y + 400 * Sin(70 * bj_DEGTORAD)))
        elseif tick == 18 then
            call DestroyEffect(AddSpecialEffect(model, x + 350 * Cos(45 * bj_DEGTORAD), y + 350 * Sin(45 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x + 350 * Cos(30 * bj_DEGTORAD), y + 350 * Sin(30 * bj_DEGTORAD)))
        elseif tick == 19 then
            call DestroyEffect(AddSpecialEffect(model, x + 250 * Cos(0 * bj_DEGTORAD), y + 250 * Sin(0 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x + 250 * Cos(345 * bj_DEGTORAD), y + 250 * Sin(345 * bj_DEGTORAD)))
        elseif tick == 20 then
            call DestroyEffect(AddSpecialEffect(model, x + 150 * Cos(330 * bj_DEGTORAD), y + 150 * Sin(330 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x + 100 * Cos(300 * bj_DEGTORAD), y + 100 * Sin(300 * bj_DEGTORAD)))
        elseif tick == 21 then
            call DestroyEffect(AddSpecialEffect(model, x + 50 * Cos(275 * bj_DEGTORAD), y + 50 * Sin(275 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x + 0 * Cos(250 * bj_DEGTORAD), y + 0 * Sin(250 * bj_DEGTORAD)))
        elseif tick == 22 then
            call DestroyEffect(AddSpecialEffect(model, x - 100 * Cos(225 * bj_DEGTORAD), y - 100 * Sin(225 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x - 150 * Cos(200 * bj_DEGTORAD), y - 150 * Sin(200 * bj_DEGTORAD)))
        elseif tick == 23 then
            call DestroyEffect(AddSpecialEffect(model, x - 200 * Cos(175 * bj_DEGTORAD), y - 200 * Sin(175 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x - 250 * Cos(150 * bj_DEGTORAD), y - 250 * Sin(150 * bj_DEGTORAD)))
        elseif tick == 24 then
            call DestroyEffect(AddSpecialEffect(model, x - 250 * Cos(180 * bj_DEGTORAD), y - 250 * Sin(180 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x - 300 * Cos(180 * bj_DEGTORAD), y - 300 * Sin(180 * bj_DEGTORAD)))
        elseif tick == 25 then
            call DestroyEffect(AddSpecialEffect(model, x - 350 * Cos(270 * bj_DEGTORAD), y - 350 * Sin(270 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x - 400 * Cos(270 * bj_DEGTORAD), y - 400 * Sin(270 * bj_DEGTORAD)))
        elseif tick == 26 then
            call DestroyEffect(AddSpecialEffect(model, x + 350 * Cos(90 * bj_DEGTORAD), y + 350 * Sin(90 * bj_DEGTORAD)))
            call DestroyEffect(AddSpecialEffect(model, x + 400 * Cos(90 * bj_DEGTORAD), y + 400 * Sin(90 * bj_DEGTORAD)))
        endif
        if tick > 26 then
            call FlushChildHashtable(HY, h)
            call PauseTimer(tm)
            call DestroyTimer(tm)
        else
            call SaveInteger(HY, h, HY_KEY_TICK, tick)
        endif
        set tm = null
    endfunction

    private function StartRuneEffect takes real x, real y returns nothing
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)
        call SaveReal(HY, h, HY_KEY_X, x)
        call SaveReal(HY, h, HY_KEY_Y, y)
        call TimerStart(tm, .1, true, function OnRuneEffectTick)
        set tm = null
    endfunction

    private function OnImpact takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local effect fx = LoadEffectHandle(HY, h, HY_KEY_EFFECT)
        local real damage = LoadReal(HY, h, HY_KEY_DAMAGE)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local group enumGroup = AllocationGroup(158)
        local real x = LoadReal(HY, h, HY_KEY_X)
        local real y = LoadReal(HY, h, HY_KEY_Y)
        local unit first
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', x, y, 0)
        call PlaySoundAtPosition(snd_BloodRiteImpact, x, y)
        call UnitAddAbility(dummy, 'A450')
        call SetUnitAbilityLevel(dummy, 'A450', level)
        call IssuePointOrderById(dummy, 852592, x, y)
        set dummy = null
        set TempUnit = caster
        call GroupEnumUnitsInArea(enumGroup, x, y, 600, Condition(function FilterLivingEnemyNonStructureNonWard))
        loop
            set first = FirstOfGroup(enumGroup)
            exitwhen first == null
            call UnitDamageTargetEx(caster, first, 3, damage)
            call DestroyEffect(AddSpecialEffectTarget("war3mapImported\\BloodRiteTarget.mdx", first, "chest"))
            call GroupRemoveUnit(enumGroup, first)
        endloop
        call DestroyEffect(fx)
        call DeallocateGroup(enumGroup)
        set enumGroup = null
        set fx = null
        set tm = null
        set caster = null
    endfunction

    function BloodRiteOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A44Z')
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local effect fx = AddSpecialEffect("war3mapImported\\Bloodrite.mdx", x, y)
        call CreateFogModifierTimedForPlayer(GetOwningPlayer(caster), 2.5, x, y, 300)
        call PlaySoundAtPosition(snd_BloodRiteCast, x, y)
        call TimerStart(tm, 2.6, false, function OnImpact)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_DAMAGE, level * 40 + 80)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveEffectHandle(HY, h, HY_KEY_EFFECT, fx)
        call SaveReal(HY, h, HY_KEY_X, x)
        call SaveReal(HY, h, HY_KEY_Y, y)
        call StartRuneEffect(x, y)
        set tm = null
        set fx = null
        set caster = null
    endfunction

endscope
