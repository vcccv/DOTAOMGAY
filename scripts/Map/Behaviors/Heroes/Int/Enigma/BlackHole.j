scope BlackHole

    globals
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_ORDER_TRIG = 10
        private constant integer HY_KEY_VISION_DUMMY = 19
        private constant integer HY_KEY_FX_DUMMY_1 = 250
        private constant integer HY_KEY_FX_DUMMY_2 = 251
        private constant integer HY_KEY_FX_DUMMY_3 = 252
        private constant integer HY_KEY_FX_DUMMY_4 = 253
        private constant integer HY_KEY_HOLE_DUMMY = 318

        private boolean isScepterPulseTick
        private unit enumCaster
    endglobals

    private function ClampX takes real x returns real
        local real bound = GetRectMinX(bj_mapInitialPlayableArea) + 150
        if x < bound then
            return bound
        endif
        set bound = GetRectMaxX(bj_mapInitialPlayableArea) - 150
        if x > bound then
            return bound
        endif
        return x
    endfunction

    private function ClampY takes real y returns real
        local real bound = GetRectMinY(bj_mapInitialPlayableArea) + 150
        if y < bound then
            return bound
        endif
        set bound = GetRectMaxY(bj_mapInitialPlayableArea) - 150
        if y > bound then
            return bound
        endif
        return y
    endfunction

    private function IsValidPullTarget takes nothing returns boolean
        return UnitAlive(GetFilterUnit()) and not IsUnitWard(GetFilterUnit()) and IsUnitType(GetFilterUnit(), UNIT_TYPE_STRUCTURE) == false and (IsUnitType(GetFilterUnit(), UNIT_TYPE_ANCIENT) == false or IsUnitBrewmasterElementById(GetUnitTypeId(GetFilterUnit())) or DRX(GetFilterUnit()) or GetUnitTypeId(GetFilterUnit()) == 'n00U' or GetUnitTypeId(GetFilterUnit()) == 'n00Y' or GetUnitTypeId(GetFilterUnit()) == 'n00Z' or GetUnitTypeId(GetFilterUnit()) == 'n0KU' or GetUnitTypeId(GetFilterUnit()) == 'n0KV' or GetUnitTypeId(GetFilterUnit()) == 'n0KW' or IsUnitFamiliarById(GetUnitTypeId(GetFilterUnit()))) and IsUnitEnemy(GetFilterUnit(), GetOwningPlayer(LoadUnitHandle(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_HOLE_DUMMY)))
    endfunction

    private function OnEnumPull takes nothing returns nothing
        local real x1 = GetUnitX(GetEnumUnit())
        local real y1 = GetUnitY(GetEnumUnit())
        local real x2 = GetUnitX(LoadUnitHandle(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_HOLE_DUMMY))
        local real y2 = GetUnitY(LoadUnitHandle(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_HOLE_DUMMY))
        local real angle = AngleBetweenXY(x2, y2, x1, y1)
        local real dist = GetDistanceBetween(x1, y1, x2, y2) - 2
        call SetUnitFacing(GetEnumUnit(), angle)
        call SetUnitPosition(GetEnumUnit(), x2 + dist * Cos(angle * bj_DEGTORAD), y2 + dist * Sin(angle * bj_DEGTORAD))
        if GetUnitAbilityLevel(enumCaster, 'A30L') > 0 and isScepterPulseTick then
            call UnitDamageTargetEx(enumCaster, GetEnumUnit(), 7, GetUnitState(GetEnumUnit(), UNIT_STATE_MAX_LIFE) / 100 * 7)
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\DeathandDecay\\DeathandDecayTarget.mdl", GetEnumUnit(), "origin"))
        endif
        if IsUnitSpiritBear(GetEnumUnit()) then
            call BWR(GetEnumUnit(), 'B463', 0.06)
        endif
    endfunction

    private function OnTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local group g
        local integer h = GetHandleId(trig)
        local unit holeDummy = LoadUnitHandle(HY, h, HY_KEY_HOLE_DUMMY)
        local unit visionDummy
        local real x
        local real y
        if GetTriggerEventId() == EVENT_UNIT_SPELL_ENDCAST and (GetSpellAbilityId() == 'A1BX' or GetSpellAbilityId() == 'A30L') then
            call KillUnit(holeDummy)
            set visionDummy = LoadUnitHandle(HY, h, HY_KEY_VISION_DUMMY)
            call UnitApplyTimedLife(LoadUnitHandle(HY, h, HY_KEY_FX_DUMMY_1), 'BTLF', 1)
            call UnitApplyTimedLife(LoadUnitHandle(HY, h, HY_KEY_FX_DUMMY_2), 'BTLF', 1)
            call UnitApplyTimedLife(LoadUnitHandle(HY, h, HY_KEY_FX_DUMMY_3), 'BTLF', 1)
            call UnitApplyTimedLife(LoadUnitHandle(HY, h, HY_KEY_FX_DUMMY_4), 'BTLF', 1)
            call DestroyTrigger(LoadTriggerHandle(HY, h, HY_KEY_ORDER_TRIG))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call KillUnit(visionDummy)
        elseif GetTriggerEvalCount(trig) > 90 then
            set visionDummy = LoadUnitHandle(HY, h, HY_KEY_VISION_DUMMY)
            call UnitApplyTimedLife(LoadUnitHandle(HY, h, HY_KEY_FX_DUMMY_1), 'BTLF', 1)
            call UnitApplyTimedLife(LoadUnitHandle(HY, h, HY_KEY_FX_DUMMY_2), 'BTLF', 1)
            call UnitApplyTimedLife(LoadUnitHandle(HY, h, HY_KEY_FX_DUMMY_3), 'BTLF', 1)
            call UnitApplyTimedLife(LoadUnitHandle(HY, h, HY_KEY_FX_DUMMY_4), 'BTLF', 1)
            call DestroyTrigger(LoadTriggerHandle(HY, h, HY_KEY_ORDER_TRIG))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call KillUnit(holeDummy)
            call KillUnit(visionDummy)
            call EXStopUnit(LoadUnitHandle(HY, h, HY_KEY_CASTER))
        else
            set x = GetUnitX(holeDummy)
            set y = GetUnitY(holeDummy)
            set enumCaster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
            set isScepterPulseTick = GetTriggerEvalCount(trig) == 20 or GetTriggerEvalCount(trig) == 40 or GetTriggerEvalCount(trig) == 60 or GetTriggerEvalCount(trig) == 80
            set g = AllocationGroup(196)
            call GroupEnumUnitsInArea(g, x, y, 420, Condition(function IsValidPullTarget))
            call ForGroup(g, function OnEnumPull)
            call DeallocateGroup(g)
        endif
        set visionDummy = null
        set holeDummy = null
        set trig = null
        set g = null
        return false
    endfunction

    private function OnOrderBlocked takes nothing returns boolean
        if GetUnitAbilityLevel(GetTriggerUnit(), 'B08V') > 0 and IsUnitType(GetTriggerUnit(), UNIT_TYPE_HERO) then
            if GetIssuedOrderId() >= 852008 and GetIssuedOrderId() <= 852013 then
                call EXStopUnit(GetTriggerUnit())
            endif
        endif
        return false
    endfunction

    function BlackHoleOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local trigger trig = CreateTrigger()
        local trigger orderTrig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit visionDummy = CreateUnit(GetOwningPlayer(caster), 'e00E', x, y, 0)
        local unit holeDummy = CreateUnit(GetOwningPlayer(caster), 'u004', x, y, 0)
        call SetUnitAbilityLevel(holeDummy, 'A0C0', GetUnitAbilityLevel(caster, 'A1BX') + GetUnitAbilityLevel(caster, 'A30L'))
        if IsPlayerScourge(GetOwningPlayer(caster)) then
            call UnitAddPermanentAbility(visionDummy, 'A0X4')
        else
            call UnitAddPermanentAbility(visionDummy, 'A0X3')
        endif
        call IssuePointOrderById(visionDummy, 852473, x, y)
        call SaveUnitHandle(HY, h, HY_KEY_VISION_DUMMY, visionDummy)
        call SaveUnitHandle(HY, h, HY_KEY_FX_DUMMY_1, CreateUnit(GetOwningPlayer(caster), 'h06R', x, y, 0))
        call SaveUnitHandle(HY, h, HY_KEY_FX_DUMMY_2, CreateUnit(GetOwningPlayer(caster), 'h06R', x, y, 0))
        call SaveUnitHandle(HY, h, HY_KEY_FX_DUMMY_3, CreateUnit(GetOwningPlayer(caster), 'h06R', x, y, 0))
        call SaveUnitHandle(HY, h, HY_KEY_FX_DUMMY_4, CreateUnit(GetOwningPlayer(caster), 'h06R', x, y, 0))
        call SaveUnitHandle(HY, h, HY_KEY_HOLE_DUMMY, holeDummy)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveTriggerHandle(HY, h, HY_KEY_ORDER_TRIG, orderTrig)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_ENDCAST)
        call TriggerRegisterTimerEvent(trig, .05, true)
        call TriggerAddCondition(trig, Condition(function OnTick))
        call TriggerRegisterAnyUnitEvent(orderTrig, EVENT_PLAYER_UNIT_ISSUED_TARGET_ORDER)
        call TriggerRegisterAnyUnitEvent(orderTrig, EVENT_PLAYER_UNIT_ISSUED_POINT_ORDER)
        call TriggerRegisterAnyUnitEvent(orderTrig, EVENT_PLAYER_UNIT_ISSUED_ORDER)
        call TriggerAddCondition(orderTrig, Condition(function OnOrderBlocked))
        set caster = null
        set holeDummy = null
        set trig = null
        set orderTrig = null
        set visionDummy = null
    endfunction

    function BlackHoleOnSpellCast takes nothing returns nothing
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        if (x != ClampX(x) and y != ClampY(y)) or RectContainsCoords(gg_rct_SentinelSpecialTerrain1, x, y) or RectContainsCoords(gg_rct_SentinelSpecialTerrain2, x, y) or RectContainsCoords(gg_rct_SentinelSpecialTerrain3, x, y) or RectContainsCoords(gg_rct_SentinelSpecialTerrain4, x, y) or RectContainsCoords(gg_rct_ScourgeSpecialTerrain1, x, y) or RectContainsCoords(gg_rct_ScourgeSpecialTerrain2, x, y) then
            call EXStopUnit(GetTriggerUnit())
            call InterfaceErrorForPlayer(GetOwningPlayer(GetTriggerUnit()), "不能在这里释放黑洞")
        endif
    endfunction

    function BlackHoleOnHeroInit takes nothing returns nothing
        call AddAbilityIDToPreloadQueue('A0C0')
    endfunction

endscope
