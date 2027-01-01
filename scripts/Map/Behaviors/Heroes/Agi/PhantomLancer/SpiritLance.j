
scope SpiritLance

    globals
        constant integer SKILL_INDEX_SPIRIT_LANCE = GetHeroSKillIndexBySlot(HERO_INDEX_PHANTOM_LANCER, 1)

        private constant integer HY_KEY_DODGED = 0
        private constant integer HY_KEY_DODGED_X = 0
        private constant integer HY_KEY_DODGED_Y = 1
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 30
        private constant integer HY_KEY_CASTER = 31
        private constant integer HY_KEY_MISSILE = 45
        private constant integer HY_KEY_CASTER_PLAYER = 54
        private constant integer HY_KEY_HAS_EFFECT = 302
    endglobals

    private function CreateLanceIllusion takes player casterPlayer, unit caster, unit target, integer level returns nothing
        local real damageDealt = 0.2
        local real damageTaken = 4.0
        local real duration = 2 * level
        local unit illusion
        local real x = GetUnitX(target)
        local real y = GetUnitY(target)

        set illusion = CreateIllusion(GetOwningPlayer(caster), caster, damageDealt, damageTaken, x, y, 'Bpli', duration)
        call IssueTargetOrderById(illusion, ORDER_attack, target)
        set illusion = null
    endfunction

    private function ApplyLanceHit takes unit caster, player casterPlayer, unit target, integer level, boolean hasEffect returns nothing
        local unit dummy
        if hasEffect then
            set dummy = CreateUnit(casterPlayer, 'e00E', GetUnitX(target), GetUnitY(target), 0)
            call UnitAddAbility(dummy, 'A10C')
            call SetUnitAbilityLevel(dummy, 'A10C', level)
            call IssueTargetOrderById(dummy, 852189, target)
            call UnitDamageTargetEx(dummy, target, 1, 50 + 50 * level)
            call CreateLanceIllusion(casterPlayer, caster, target, level)
            set dummy = null
            if GetUnitAbilityLevel(target, 'A3E9') == 1 and IsUnitMagicImmune(caster) == false and HaveSavedHandle(HY, GetHandleId(caster), 0) == false then
                call SaveUnitHandle(OtherHashTable2, 'A3E9', 0, target)
                call SaveUnitHandle(OtherHashTable2, 'A3E9', 1, caster)
                call SaveInteger(OtherHashTable2, 'A3E9', 0, level)
                call ExecuteFunc("SpiritLanceOnEchoShellReflect")
            endif
        endif
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Weapons\\IllidanMissile\\IllidanMissile.mdl", target, "origin"))
    endfunction

    private function OnMissileTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local player casterPlayer
        local unit target
        local integer level
        local boolean hasEffect
        local unit missileDummy
        local real x
        local real y
        local real tx
        local real ty
        local real step
        local real angleDeg
        local real nx
        local real ny
        local boolean isDodged
        if GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT then
            if IsDodgeableAbilityId(GetSpellAbilityId()) then
                call SaveBoolean(HY, h, HY_KEY_DODGED, true)
                call SaveReal(HY, h, HY_KEY_DODGED_X, GetUnitX(GetTriggerUnit()))
                call SaveReal(HY, h, HY_KEY_DODGED_Y, GetUnitY(GetTriggerUnit()))
            endif
        else
            set casterPlayer = LoadPlayerHandle(HY, h, HY_KEY_CASTER_PLAYER)
            set target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
            set level = LoadInteger(HY, h, HY_KEY_LEVEL)
            set hasEffect = LoadBoolean(HY, h, HY_KEY_HAS_EFFECT)
            set missileDummy = LoadUnitHandle(HY, h, HY_KEY_MISSILE)
            set x = GetUnitX(missileDummy)
            set y = GetUnitY(missileDummy)
            set tx = GetUnitX(target)
            set ty = GetUnitY(target)
            set step = 1000 * .035
            set isDodged = LoadBoolean(HY, h, HY_KEY_DODGED)
            if isDodged then
                set tx = LoadReal(HY, h, HY_KEY_DODGED_X)
                set ty = LoadReal(HY, h, HY_KEY_DODGED_Y)
            endif
            set angleDeg = AngleBetweenXY(x, y, tx, ty)
            set nx = x + step * Cos(angleDeg * bj_DEGTORAD)
            set ny = y + step * Sin(angleDeg * bj_DEGTORAD)
            call SetUnitX(missileDummy, nx)
            call SetUnitY(missileDummy, ny)
            call SetUnitFacing(missileDummy, angleDeg)
            if GetDistanceBetween(tx, ty, nx, ny) <= step then
                if isDodged == false then
                    call ApplyLanceHit(LoadUnitHandle(HY, h, HY_KEY_CASTER), casterPlayer, target, level, hasEffect)
                endif
                call KillUnit(missileDummy)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            endif
        endif
        set trig = null
        set casterPlayer = null
        set target = null
        set missileDummy = null
        return false
    endfunction

    private function LaunchLance takes unit caster, integer level, unit target, boolean hasEffect returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit missileDummy = CreateUnit(GetOwningPlayer(caster), 'h06L', GetUnitX(caster), GetUnitY(caster), AngleBetweenXY(GetUnitX(caster), GetUnitY(caster), GetUnitX(target), GetUnitY(target)))
        call SavePlayerHandle(HY, h, HY_KEY_CASTER_PLAYER, GetOwningPlayer(caster))
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveBoolean(HY, h, HY_KEY_HAS_EFFECT, hasEffect)
        call SaveUnitHandle(HY, h, HY_KEY_MISSILE, missileDummy)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call TriggerRegisterTimerEvent(trig, .035, true)
        call SaveBoolean(HY, h, HY_KEY_DODGED, false)
        call SaveReal(HY, h, HY_KEY_DODGED_X, 0)
        call SaveReal(HY, h, HY_KEY_DODGED_Y, 0)
        call TriggerAddCondition(trig, Condition(function OnMissileTick))
        call TriggerRegisterUnitEvent(trig, target, EVENT_UNIT_SPELL_EFFECT)
        set trig = null
        set missileDummy = null
    endfunction

    private function OnIllusionMimicCastFilter takes nothing returns boolean
        if IsUnitAlive(GetFilterUnit()) and IsUnitIllusion(GetFilterUnit()) and IsPlayerSkillPickedByIndex(GetOwningPlayer(GetFilterUnit()), 83) and GetOwningPlayer(GetFilterUnit()) == GetOwningPlayer(GetTriggerUnit()) then
            call SetUnitFacing(GetFilterUnit(), TempReal1)
            call SetUnitAnimation(GetFilterUnit(), "spell")
        endif
        return false
    endfunction

    // 灵魂之矛前摇：附近幻象同步做出施法动作
    function SpiritLanceOnSpellCast takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local group g = AllocationGroup(245)
        set TempReal1 = AngleBetweenXY(GetUnitX(caster), GetUnitY(caster), GetUnitX(GetSpellTargetUnit()), GetUnitY(GetSpellTargetUnit()))
        call GroupEnumUnitsInRange(g, GetUnitX(caster), GetUnitY(caster), 700, Condition(function OnIllusionMimicCastFilter))
        call DeallocateGroup(g)
        set caster = null
        set g = null
    endfunction

    private function OnIllusionFakeLanceFilter takes nothing returns boolean
        if IsUnitIllusion(GetFilterUnit()) and IsPlayerSkillPickedByIndex(GetOwningPlayer(GetFilterUnit()), 83) and GetOwningPlayer(GetFilterUnit()) == GetOwningPlayer(GetTriggerUnit()) then
            call LaunchLance(GetFilterUnit(), 3, GetSpellTargetUnit(), false)
        endif
        return false
    endfunction

    // 灵魂之矛
    function SpiritLanceOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A10D')
        local group g = AllocationGroup(244)
        call GroupEnumUnitsInRange(g, GetUnitX(caster), GetUnitY(caster), 700, Condition(function OnIllusionFakeLanceFilter))
        call DeallocateGroup(g)
        call LaunchLance(caster, level, target, not UnitHasSpellShield(target))
        set caster = null
        set target = null
        set g = null
    endfunction

    // 莲花球反射灵魂之矛
    function SpiritLanceOnEchoShellReflect takes nothing returns nothing
        call PlayLotusReflectEffect(LoadUnitHandle(OtherHashTable2, 'A3E9', 0))
        call LaunchLance(LoadUnitHandle(OtherHashTable2, 'A3E9', 0), LoadInteger(OtherHashTable2, 'A3E9', 0), LoadUnitHandle(OtherHashTable2, 'A3E9', 1), UnitHasSpellShield(LoadUnitHandle(OtherHashTable2, 'A3E9', 1)) == false)
        call FlushChildHashtable(OtherHashTable2, 'A3E9')
    endfunction

endscope
