scope StormHammer

    globals
        private constant integer HY_KEY_DODGED = 0
        private constant integer HY_KEY_DODGE_X = 0
        private constant integer HY_KEY_DODGE_Y = 1
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 30
        private constant integer HY_KEY_CASTER = 31
        private constant integer HY_KEY_MISSILE = 45
        private constant integer HY_KEY_CASTER_PLAYER = 54
        private constant integer HY_KEY_CAN_IMPACT = 249

        private unit enumDummy
        private real enumDamage
    endglobals

    private function OnEnumImpact takes nothing returns nothing
        call UnitDamageTargetEx(enumDummy, GetEnumUnit(), 1, enumDamage)
        call CommonUnitAddStun(GetEnumUnit(), 2., false)
    endfunction

    private function OnImpact takes unit caster, player casterPlayer, unit target, integer level returns nothing
        local unit dummyCaster = CreateUnit(casterPlayer, 'e00E', GetUnitX(target), GetUnitY(target), 0)
        local group g = AllocationGroup(262)
        if GetUnitAbilityLevel(target, 'A3E9') == 1 and IsUnitMagicImmune(caster) == false then
            call SaveUnitHandle(OtherHashTable2, 'A3E9', 0, target)
            call SaveUnitHandle(OtherHashTable2, 'A3E9', 1, caster)
            call SaveInteger(OtherHashTable2, 'A3E9', 0, level)
            call ExecuteFunc("StormHammerOnReflect")
        endif
        set TempUnit = PlayerHeroes[GetPlayerId(casterPlayer)]
        call GroupEnumUnitsInArea(g, GetUnitX(target), GetUnitY(target), 255, Condition(function FilterLivingEnemyNotMagicImmune))
        call GroupAddUnit(g, target)
        set enumDummy = dummyCaster
        set Temp__ArrayUnit[0] = target
        set Temp__Player = casterPlayer
        set enumDamage = 25 + level * 50
        call ForGroup(g, function OnEnumImpact)
        call DeallocateGroup(g)
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\StormBolt\\StormBoltMissile.mdl", target, "origin"))
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\StormBolt\\StormBoltMissile.mdl", target, "origin"))
        set dummyCaster = null
        set g = null
    endfunction

    private function OnMoveUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local player casterPlayer
        local unit target
        local integer level
        local unit missileDummy
        local real x
        local real y
        local real tx
        local real ty
        local boolean dodged
        local real dodgeX
        local real dodgeY
        local real stepDist
        local real angle
        local real nextX
        local real nextY
        local boolean canImpact
        if GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT then
            if IsDodgeableAbilityId(GetSpellAbilityId()) then
                call SaveBoolean(HY, h, HY_KEY_DODGED, true)
                call SaveReal(HY, h, HY_KEY_DODGE_X, GetUnitX(GetTriggerUnit()))
                call SaveReal(HY, h, HY_KEY_DODGE_Y, GetUnitY(GetTriggerUnit()))
            endif
        else
            set casterPlayer = LoadPlayerHandle(HY, h, HY_KEY_CASTER_PLAYER)
            set target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
            set level = LoadInteger(HY, h, HY_KEY_LEVEL)
            set missileDummy = LoadUnitHandle(HY, h, HY_KEY_MISSILE)
            set x = GetUnitX(missileDummy)
            set y = GetUnitY(missileDummy)
            set tx = GetUnitX(target)
            set ty = GetUnitY(target)
            set dodged = LoadBoolean(HY, h, HY_KEY_DODGED)
            set dodgeX = LoadReal(HY, h, HY_KEY_DODGE_X)
            set dodgeY = LoadReal(HY, h, HY_KEY_DODGE_Y)
            set stepDist = 1000 * .035
            if dodged then
                set tx = dodgeX
                set ty = dodgeY
            endif
            set angle = AngleBetweenXY(x, y, tx, ty)
            set nextX = x + stepDist * Cos(angle * bj_DEGTORAD)
            set nextY = y + stepDist * Sin(angle * bj_DEGTORAD)
            set canImpact = LoadBoolean(HY, h, HY_KEY_CAN_IMPACT)
            call SetUnitX(missileDummy, nextX)
            call SetUnitY(missileDummy, nextY)
            call SetUnitFacing(missileDummy, angle)
            if GetDistanceBetween(tx, ty, nextX, nextY) <= stepDist then
                if dodged == false and canImpact then
                    call OnImpact(LoadUnitHandle(HY, h, HY_KEY_CASTER), casterPlayer, target, level)
                endif
                call KillUnit(missileDummy)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            endif
        endif
        set trig = null
        set target = null
        set missileDummy = null
        set casterPlayer = null
        return false
    endfunction

    private function Launch takes unit caster, unit target, integer level returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit missileDummy = CreateUnit(GetOwningPlayer(caster), 'h07Q', GetUnitX(caster), GetUnitY(caster), AngleBetweenXY(GetUnitX(caster), GetUnitY(caster), GetUnitX(target), GetUnitY(target)))
        local boolean canImpact = UnitHasSpellShield(target) == false
        call SaveBoolean(HY, h, HY_KEY_CAN_IMPACT, canImpact)
        call SavePlayerHandle(HY, h, HY_KEY_CASTER_PLAYER, GetOwningPlayer(caster))
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_MISSILE, missileDummy)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveBoolean(HY, h, HY_KEY_DODGED, false)
        call SaveReal(HY, h, HY_KEY_DODGE_X, 0)
        call SaveReal(HY, h, HY_KEY_DODGE_Y, 0)
        call TriggerRegisterTimerEvent(trig, .035, true)
        call TriggerAddCondition(trig, Condition(function OnMoveUpdate))
        call TriggerRegisterUnitEvent(trig, target, EVENT_UNIT_SPELL_EFFECT)
        set trig = null
        set missileDummy = null
    endfunction

    function StormHammerOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A190')
        call Launch(caster, target, level)
        set caster = null
        set target = null
    endfunction

    function StormHammerOnReflect takes nothing returns nothing
        call PlayLotusReflectEffect(LoadUnitHandle(OtherHashTable2, 'A3E9', 0))
        call Launch(LoadUnitHandle(OtherHashTable2, 'A3E9', 0), LoadUnitHandle(OtherHashTable2, 'A3E9', 1), LoadInteger(OtherHashTable2, 'A3E9', 0))
        call FlushChildHashtable(OtherHashTable2, 'A3E9')
    endfunction

    function StormHammerOnSpellCast takes nothing returns nothing
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Weapons\\Bolt\\BoltImpact.mdl", GetTriggerUnit(), GetHeroWeaponAttachPointName(GetTriggerUnit())))
    endfunction

endscope
