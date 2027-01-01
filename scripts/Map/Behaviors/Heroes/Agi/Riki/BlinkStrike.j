scope BlinkStrike

    globals
        // Preserved HY keys read by GetLocalChargesText in war3map.j:
        // HY[GetHandleId(hero)]['A0K9'] = integer charges & trigger handle;
        // HY[GetHandleId(trig)][0] = real remaining recharge time & unit owner.
        private constant integer BLINK_STRIKE_ABILITY_ID = 'A0K9'
        private constant integer HY_KEY_OWNER = 0
        private constant integer HY_KEY_RECHARGE_TIME = 0
        private constant integer HY_KEY_BLINK_STRIKE_FLAG = 332
    endglobals

    private function OnChargeTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local real remainingTime = LoadReal(HY, h, HY_KEY_RECHARGE_TIME)
        local integer charges = LoadInteger(HY, GetHandleId(owner), BLINK_STRIKE_ABILITY_ID)

        if charges < GetUnitAbilityLevel(owner, BLINK_STRIKE_ABILITY_ID) + 3 then
            set remainingTime = remainingTime - 0.2
            if remainingTime <= 0.00 then
                call SaveInteger(HY, GetHandleId(owner), BLINK_STRIKE_ABILITY_ID, charges + 1)
                call SaveReal(HY, h, HY_KEY_RECHARGE_TIME, 35.)
            else
                call SaveReal(HY, h, HY_KEY_RECHARGE_TIME, remainingTime * 1.)
            endif
        endif

        set owner = null
        set t = null
        return false
    endfunction

    private function InitChargeSystem takes unit owner, unit levelSource returns nothing
        local trigger t = CreateTrigger()
        call TriggerRegisterTimerEvent(t, .2, true)
        call TriggerAddCondition(t, Condition(function OnChargeTick))
        call SaveUnitHandle(HY, GetHandleId(t), HY_KEY_OWNER, owner)
        call SaveReal(HY, GetHandleId(t), HY_KEY_RECHARGE_TIME, 35.)
        call SaveInteger(HY, GetHandleId(owner), BLINK_STRIKE_ABILITY_ID, GetUnitAbilityLevel(levelSource, BLINK_STRIKE_ABILITY_ID) + 3)
        call SaveTriggerHandle(HY, GetHandleId(owner), BLINK_STRIKE_ABILITY_ID, t)
        call DisplayTimedTextToPlayer(GetOwningPlayer(owner), 0, 0, 10, "|c00FF0000提示|r: 你可以输入指令|c00bd2222-charges|r来开启或关闭充能计数面板")
        set t = null
    endfunction

    private function ExecuteBlinkStrike takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local real damage = 10 + 30 * GetUnitAbilityLevel(caster, BLINK_STRIKE_ABILITY_ID)
        local real x = GetUnitX(target) - 75 * Cos(GetUnitFacing(target) * bj_DEGTORAD)
        local real y = GetUnitY(target) - 75 * Sin(GetUnitFacing(target) * bj_DEGTORAD)

        call SetUnitX(caster, x)
        call SetUnitY(caster, y)
        call SetUnitFacing(caster, GetUnitFacing(target))
        call DestroyEffect(AddSpecialEffect("war3mapImported\\BlinkStrike.mdx", x, y))
        if IsUnitEnemy(target, GetOwningPlayer(caster)) then
            call UnitDamageTargetEx(caster, target, 1, damage)
            call SaveBoolean(HY, GetHandleId(caster), HY_KEY_BLINK_STRIKE_FLAG, true)
            call WPE(caster, target)
        endif

        set caster = null
        set target = null
    endfunction

    function BlinkStrikeOnSpellEffect takes nothing returns nothing
        local integer charges = LoadInteger(HY, GetHandleId(GetTriggerUnit()), BLINK_STRIKE_ABILITY_ID)
        call SaveInteger(HY, GetHandleId(GetTriggerUnit()), BLINK_STRIKE_ABILITY_ID, charges - 1)
        if IsPlayerAlly(GetTriggerPlayer(), GetOwningPlayer(GetSpellTargetUnit())) or not UnitHasSpellShield(GetSpellTargetUnit()) then
            call ExecuteBlinkStrike()
        endif
    endfunction

    function BlinkStrikeOnSpellCast takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer charges = LoadInteger(HY, GetHandleId(caster), BLINK_STRIKE_ABILITY_ID)

        if charges == 0 then
            if HaveSavedHandle(HY, GetHandleId(caster), BLINK_STRIKE_ABILITY_ID) == false then
                call InitChargeSystem(caster, caster)
                set charges = LoadInteger(HY, GetHandleId(caster), BLINK_STRIKE_ABILITY_ID)
            endif
        endif
        if charges <= 0 then
            call EXStopUnit(caster)
            call InterfaceErrorForPlayer(GetOwningPlayer(caster), "能量点数不足")
        else
            call DestroyEffect(AddSpecialEffect("war3mapImported\\BlinkStrike.mdx", GetUnitX(caster), GetUnitY(caster)))
        endif

        set caster = null
    endfunction

    function BlinkStrikeOnLearn takes nothing returns nothing
        if HaveSavedHandle(HY, GetHandleId(GetTriggerUnit()), BLINK_STRIKE_ABILITY_ID) then
            call SaveInteger(HY, GetHandleId(GetTriggerUnit()), BLINK_STRIKE_ABILITY_ID, LoadInteger(HY, GetHandleId(GetTriggerUnit()), BLINK_STRIKE_ABILITY_ID) + 1)
        else
            call InitChargeSystem(GetTriggerUnit(), GetTriggerUnit())
        endif
    endfunction

endscope
