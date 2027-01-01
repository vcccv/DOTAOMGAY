scope Shrapnel

    globals
        // Preserved HY keys read by GetLocalChargesText in war3map.j:
        // HY[GetHandleId(hero)]['A064'] = integer charges, trigger handle, boolean flag;
        // HY[GetHandleId(trig)][0] = unit owner & real remaining recharge time.
        private constant integer SHRAPNEL_ABILITY_ID = 'A064'
        private constant integer SHRAPNEL_SLOW_DUMMY_ABILITY_ID = 'A19F'
        private constant integer SHRAPNEL_CHARGE_BUFF_ABILITY_ID = 'A46B'
        private constant integer SHRAPNEL_CHARGE_BUFF_ID = 'B46B'

        private constant integer HY_KEY_OWNER = 0
        private constant integer HY_KEY_RECHARGE_TIME = 0
        private constant integer HY_KEY_DELAY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_AREA_LEVEL = 5
        private constant integer HY_KEY_TARGET_X = 6
        private constant integer HY_KEY_TARGET_Y = 7
        private constant integer HY_KEY_DUMMY = 19
    endglobals

    private function IsValidTarget takes nothing returns boolean
        return FilterLivingEnemyNonStructureNonWard() and IsUnitType(GetFilterUnit(), UNIT_TYPE_STRUCTURE) == false
    endfunction

    private function OnAreaTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)
        local integer level = LoadInteger(HY, h, HY_KEY_AREA_LEVEL)
        local real x = LoadReal(HY, h, HY_KEY_TARGET_X)
        local real y = LoadReal(HY, h, HY_KEY_TARGET_Y)
        local group g = AllocationGroup(257)
        local real dist
        local real angle
        local real fxX
        local real fxY
        local unit first

        set TempUnit = caster
        call GroupEnumUnitsInArea(g, x, y, 450, Condition(function IsValidTarget))
        loop
            set first = FirstOfGroup(g)
        exitwhen first == null
            call UnitDamageTargetEx(caster, first, 1, level * 12)
            set TempPlayer = GetOwningPlayer(dummy)
            call SetUnitOwner(dummy, GetOwningPlayer(first), false)
            call IssueTargetOrderById(dummy, 852075, first)
            call SetUnitOwner(dummy, TempPlayer, false)
            call GroupRemoveUnit(g, first)
        endloop
        call DeallocateGroup(g)

        call DestroyEffect(LoadEffectHandle(HY, h, 309))
        call DestroyEffect(LoadEffectHandle(HY, h, 175))
        call DestroyEffect(LoadEffectHandle(HY, h, 176))
        call DestroyEffect(LoadEffectHandle(HY, h, 177))
        call DestroyEffect(LoadEffectHandle(HY, h, 178))
        call DestroyEffect(LoadEffectHandle(HY, h, 179))
        call DestroyEffect(LoadEffectHandle(HY, h, 180))
        call DestroyEffect(LoadEffectHandle(HY, h, 330))
        call DestroyEffect(LoadEffectHandle(HY, h, 331))

        if GetTriggerEvalCount(t) == 11 then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            set dist = 0
            set angle = 0
            set fxX = x + dist * Cos(angle * bj_DEGTORAD)
            set fxY = y + dist * Sin(angle * bj_DEGTORAD)
            call SaveEffectHandle(HY, h, 309, AddSpecialEffect("Abilities\\Weapons\\FlyingMachine\\FlyingMachineImpact.mdl", fxX, fxY))
            set dist = 150
            set angle = 45
            set fxX = x + dist * Cos(angle * bj_DEGTORAD)
            set fxY = y + dist * Sin(angle * bj_DEGTORAD)
            call SaveEffectHandle(HY, h, 175, AddSpecialEffect("Abilities\\Weapons\\FlyingMachine\\FlyingMachineImpact.mdl", fxX, fxY))
            set dist = 275
            set angle = 90
            set fxX = x + dist * Cos(angle * bj_DEGTORAD)
            set fxY = y + dist * Sin(angle * bj_DEGTORAD)
            call SaveEffectHandle(HY, h, 176, AddSpecialEffect("Abilities\\Weapons\\FlyingMachine\\FlyingMachineImpact.mdl", fxX, fxY))
            set dist = 150
            set angle = 135
            set fxX = x + dist * Cos(angle * bj_DEGTORAD)
            set fxY = y + dist * Sin(angle * bj_DEGTORAD)
            call SaveEffectHandle(HY, h, 177, AddSpecialEffect("Abilities\\Weapons\\FlyingMachine\\FlyingMachineImpact.mdl", fxX, fxY))
            set dist = 275
            set angle = 180
            set fxX = x + dist * Cos(angle * bj_DEGTORAD)
            set fxY = y + dist * Sin(angle * bj_DEGTORAD)
            call SaveEffectHandle(HY, h, 178, AddSpecialEffect("Abilities\\Weapons\\FlyingMachine\\FlyingMachineImpact.mdl", fxX, fxY))
            set dist = 150
            set angle = 225
            set fxX = x + dist * Cos(angle * bj_DEGTORAD)
            set fxY = y + dist * Sin(angle * bj_DEGTORAD)
            call SaveEffectHandle(HY, h, 179, AddSpecialEffect("Abilities\\Weapons\\FlyingMachine\\FlyingMachineImpact.mdl", fxX, fxY))
            set dist = 275
            set angle = 270
            set fxX = x + dist * Cos(angle * bj_DEGTORAD)
            set fxY = y + dist * Sin(angle * bj_DEGTORAD)
            call SaveEffectHandle(HY, h, 180, AddSpecialEffect("Abilities\\Weapons\\FlyingMachine\\FlyingMachineImpact.mdl", fxX, fxY))
            set dist = 150
            set angle = 305
            set fxX = x + dist * Cos(angle * bj_DEGTORAD)
            set fxY = y + dist * Sin(angle * bj_DEGTORAD)
            call SaveEffectHandle(HY, h, 330, AddSpecialEffect("Abilities\\Weapons\\FlyingMachine\\FlyingMachineImpact.mdl", fxX, fxY))
            set dist = 275
            set angle = 360
            set fxX = x + dist * Cos(angle * bj_DEGTORAD)
            set fxY = y + dist * Sin(angle * bj_DEGTORAD)
            call SaveEffectHandle(HY, h, 331, AddSpecialEffect("Abilities\\Weapons\\FlyingMachine\\FlyingMachineImpact.mdl", fxX, fxY))
        endif

        set t = null
        set caster = null
        set dummy = null
        set g = null
        return false
    endfunction

    private function OnDelayTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer level = LoadInteger(HY, h, HY_KEY_DELAY_LEVEL)
        local real x1 = LoadReal(HY, h, HY_KEY_TARGET_X)
        local real y1 = LoadReal(HY, h, HY_KEY_TARGET_Y)
        local unit dummy
        local real x2
        local real y2
        local real dist
        local real angle
        local integer i

        if GetTriggerEvalCount(t) == 1 then
            set i = 1
            loop
            exitwhen i > 10
                set dist = GetRandomReal(0, 450)
                set angle = GetRandomReal(0, 360)
                set x2 = x1 + dist * Cos(angle * bj_DEGTORAD)
                set y2 = y1 + dist * Sin(angle * bj_DEGTORAD)
                set dummy = CreateUnit(GetOwningPlayer(caster), 'e00J', GetUnitX(caster), GetUnitY(caster), 90)
                call IssuePointOrderById(dummy, 851984, x2, y2)
                call UnitApplyTimedLife(dummy, 'BTLF', .5)
                set i = i + 1
            endloop
        else
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            set dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', x1, y1, 0)
            call UnitAddPermanentAbility(dummy, SHRAPNEL_SLOW_DUMMY_ABILITY_ID)
            call SetUnitAbilityLevel(dummy, SHRAPNEL_SLOW_DUMMY_ABILITY_ID, level)
            call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
            call SaveReal(HY, h, HY_KEY_TARGET_X, x1 * 1.)
            call SaveReal(HY, h, HY_KEY_TARGET_Y, y1 * 1.)
            call SaveInteger(HY, h, HY_KEY_AREA_LEVEL, level)
            call TriggerRegisterTimerEvent(t, 1, true)
            call TriggerAddCondition(t, Condition(function OnAreaTick))
            call TriggerEvaluate(t)
        endif

        set caster = null
        set dummy = null
        set t = null
        return false
    endfunction

    function ShrapnelOnSpellEffect takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit caster = GetTriggerUnit()
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()

        call SaveInteger(HY, GetHandleId(caster), SHRAPNEL_ABILITY_ID, LoadInteger(HY, GetHandleId(caster), SHRAPNEL_ABILITY_ID) - 1)
        call CreateFogModifierTimedForPlayer(GetOwningPlayer(caster), 9.4, x, y, 400)
        call TriggerRegisterTimerEvent(t, .4, true)
        call TriggerAddCondition(t, Condition(function OnDelayTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_TARGET_X, x * 1.)
        call SaveReal(HY, h, HY_KEY_TARGET_Y, y * 1.)
        call SaveInteger(HY, h, HY_KEY_DELAY_LEVEL, GetUnitAbilityLevel(caster, SHRAPNEL_ABILITY_ID))

        set t = null
        set caster = null
    endfunction

    private function OnChargeTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local real remainingTime = LoadReal(HY, h, HY_KEY_RECHARGE_TIME)
        local integer charges = LoadInteger(HY, GetHandleId(owner), SHRAPNEL_ABILITY_ID)

        if charges < 3 then
            set remainingTime = remainingTime - 0.2
            if remainingTime <= 0.00 then
                call SaveInteger(HY, GetHandleId(owner), SHRAPNEL_ABILITY_ID, charges + 1)
                call SaveReal(HY, h, HY_KEY_RECHARGE_TIME, 40.)
            else
                call SaveReal(HY, h, HY_KEY_RECHARGE_TIME, remainingTime * 1.)
            endif
        endif
        if charges == 0 or GetUnitAbilityLevel(owner, SHRAPNEL_ABILITY_ID) == 0 then
            call UnitRemoveAbility(owner, SHRAPNEL_CHARGE_BUFF_ABILITY_ID)
            call UnitRemoveAbility(owner, SHRAPNEL_CHARGE_BUFF_ID)
        elseif GetUnitAbilityLevel(owner, SHRAPNEL_ABILITY_ID) > 0 then
            call UnitAddPermanentAbility(owner, SHRAPNEL_CHARGE_BUFF_ABILITY_ID)
        endif

        set owner = null
        set t = null
        return false
    endfunction

    private function InitChargeSystem takes unit owner returns nothing
        local trigger t = CreateTrigger()
        call TriggerRegisterTimerEvent(t, .2, true)
        call TriggerAddCondition(t, Condition(function OnChargeTick))
        call SaveUnitHandle(HY, GetHandleId(t), HY_KEY_OWNER, owner)
        call SaveReal(HY, GetHandleId(t), HY_KEY_RECHARGE_TIME, 40.)
        call SaveInteger(HY, GetHandleId(owner), SHRAPNEL_ABILITY_ID, 3)
        call SaveTriggerHandle(HY, GetHandleId(owner), SHRAPNEL_ABILITY_ID, t)
        call SaveBoolean(HY, GetHandleId(owner), SHRAPNEL_ABILITY_ID, true)
        call DisplayTimedTextToPlayer(GetOwningPlayer(owner), 0, 0, 10, "|c00FF0000提示|r: 你可以输入指令|c00bd2222-charges|r来开启或关闭充能计数面板")
        set t = null
    endfunction

    function ShrapnelOnSpellCast takes nothing returns nothing
        if HaveSavedHandle(HY, GetHandleId(GetTriggerUnit()), SHRAPNEL_ABILITY_ID) == false then
            call InitChargeSystem(GetTriggerUnit())
        endif
        if LoadInteger(HY, GetHandleId(GetTriggerUnit()), SHRAPNEL_ABILITY_ID) == 0 then
            call EXStopUnit(GetTriggerUnit())
            call InterfaceErrorForPlayer(GetOwningPlayer(GetTriggerUnit()), "能量点数不足")
        endif
    endfunction

    function ShrapnelOnLearn takes nothing returns nothing
        if HaveSavedHandle(HY, GetHandleId(GetTriggerUnit()), SHRAPNEL_ABILITY_ID) == false then
            call InitChargeSystem(GetTriggerUnit())
        endif
    endfunction

    function ShrapnelOnHeroInit takes nothing returns nothing
        call AddAbilityIDToPreloadQueue(SHRAPNEL_SLOW_DUMMY_ABILITY_ID)
    endfunction

endscope
