scope Omnislash

    globals
        private constant integer HY_KEY_DELAY_CASTER = 0
        private constant integer HY_KEY_DELAY_TARGET = 1

        private constant integer HY_KEY_AS_BONUS = 0
        private constant integer HY_KEY_CAST_UNIT = 2
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_VISION_DUMMY = 19
        private constant integer HY_KEY_SLASH_INDEX = 28
        private constant integer HY_KEY_WEAPON_FX = 32
        private constant integer HY_KEY_MAX_SLASHES = 216
        private constant integer HY_KEY_BLADE_FURY_LEVEL = 325
    endglobals

    private function SlashTarget takes unit caster, unit target returns nothing
        local real angle = GetRandomReal(0, 360)
        local real x = GetUnitX(target) + 50 * Cos(angle * bj_DEGTORAD)
        local real y = GetUnitY(target) + 50 * Sin(angle * bj_DEGTORAD)
        local real damage = GetRandomReal(200, 225)
        call SetUnitX(caster, x)
        call SetUnitY(caster, y)
        call SetUnitFacing(caster, bj_RADTODEG * Atan2(GetUnitY(target) - GetUnitY(caster), GetUnitX(target) - GetUnitX(caster)))
        call SetUnitAnimation(caster, "Attack")
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\NightElf\\Blink\\BlinkCaster.mdl", caster, "chest"))
        if IsPlayerValid(GetOwningPlayer(target)) == false and IsUnitType(target, UNIT_TYPE_ANCIENT) == false then
            set damage = 99999
        endif
        call UnitDamageTargetEx(caster, target, 2, damage)
    endfunction

    private function OnFirstSlash takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        call SlashTarget(caster, target)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        set trig = null
        set caster = null
        set target = null
        return false
    endfunction

    private function SlashRandomNearbyTarget takes unit caster returns nothing
        local group enumGroup = AllocationGroup(206)
        set TempUnit = caster
        call GroupEnumUnitsInArea(enumGroup, GetUnitX(caster), GetUnitY(caster), 450, Condition(function FXX))
        set TempUnit = GroupPickRandomUnit(enumGroup)
        if TempUnit != null then
            call SlashTarget(caster, TempUnit)
        endif
        call DeallocateGroup(enumGroup)
        set enumGroup = null
    endfunction

    private function OnCastAnim takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CAST_UNIT)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        call SetUnitAnimationByIndex(caster, 4)
        set trig = null
        set caster = null
        return false
    endfunction

    function OmnislashOnSpellCast takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        call TriggerRegisterTimerEvent(trig, .01, false)
        call TriggerAddCondition(trig, Condition(function OnCastAnim))
        call SaveUnitHandle(HY, h, HY_KEY_CAST_UNIT, caster)
        set trig = null
        set caster = null
    endfunction

    private function OnSlashUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit visionDummy = LoadUnitHandle(HY, h, HY_KEY_VISION_DUMMY)
        local integer maxSlashes = LoadInteger(HY, h, HY_KEY_MAX_SLASHES)
        local integer slashIndex = LoadInteger(HY, h, HY_KEY_SLASH_INDEX)
        if slashIndex > maxSlashes then
            if LoadInteger(HY, h, HY_KEY_AS_BONUS) > 0 then
                call UnitSubStateBonus(caster, LoadInteger(HY, h, HY_KEY_AS_BONUS), UNIT_BONUS_ATTACK_SPEED)
            endif
            call KillUnit(visionDummy)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_WEAPON_FX))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)

            // 4253 为全局共享无敌斩状态键
            call SaveInteger(HY, GetHandleId(caster), 4253, 2)
            call SetUnitVertexColorEx(caster, -1, -1, -1, 255)

            call UnitDecNoPathingCount(caster)
            call UnitDecInvulnerableCount(caster)
        else
            call SaveInteger(HY, h, HY_KEY_SLASH_INDEX, slashIndex + 1)
            call SlashRandomNearbyTarget(caster)
            if TempUnit == null then
                if LoadInteger(HY, h, HY_KEY_AS_BONUS) > 0 then
                    call UnitSubStateBonus(caster, LoadInteger(HY, h, HY_KEY_AS_BONUS), UNIT_BONUS_ATTACK_SPEED)
                endif
                call KillUnit(visionDummy)
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_WEAPON_FX))
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)

                // 4253 为全局共享无敌斩状态键
                call SaveInteger(HY, GetHandleId(caster), 4253, 2)
                call SetUnitVertexColorEx(caster, -1, -1, -1, 255)
                call UnitDecNoPathingCount(caster)
                call UnitDecInvulnerableCount(caster)
            endif
        endif
        set trig = null
        set caster = null
        set visionDummy = null
        return false
    endfunction

    private function OnDelayedStart takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer tmH = GetHandleId(tm)
        local unit caster = LoadUnitHandle(HY, tmH, HY_KEY_DELAY_CASTER)
        local unit target = LoadUnitHandle(HY, tmH, HY_KEY_DELAY_TARGET)
        local integer level = GetUnitAbilityLevel(caster, 'A0M1')
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local integer bladeFuryLevel = GetUnitAbilityLevel(caster, 'A05G')
        local integer maxSlashes = 3
        local unit visionDummy = CreateUnit(GetOwningPlayer(caster), 'o00D', GetUnitX(caster), GetUnitY(caster), 0)
        local integer maxAttr
        local integer bonusAs
        if IsUnitDummy(caster) and HaveSavedHandle(HY, GetHandleId(caster), 0) then
            set caster = LoadUnitHandle(HY, GetHandleId(caster), 0)
        endif
        set maxAttr = IMaxBJ(GetHeroStr(caster, true), IMaxBJ(GetHeroAgi(caster, true), GetHeroInt(caster, true)))
        set bonusAs = maxAttr - GetHeroAgi(caster, true)
        if level == 0 then
            set level = GetUnitAbilityLevel(caster, 'A1AX')
            if level == 1 then
                set maxSlashes = 6
            elseif level == 2 then
                set maxSlashes = 9
            elseif level == 3 then
                set maxSlashes = 12
            endif
        elseif level == 2 then
            set maxSlashes = 6
        elseif level == 3 then
            set maxSlashes = 9
        endif
        call SetUnitVertexColorEx(caster, -1, -1, -1, 125)
        call UnitIncNoPathingCount(caster)
        call UnitIncInvulnerableCount(caster)
        // 4253 为全局共享无敌斩状态键
        call SaveInteger(HY, GetHandleId(caster), 4253, 1)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call TriggerRegisterTimerEvent(trig, 0, false)
        call TriggerAddCondition(trig, Condition(function OnFirstSlash))
        set trig = CreateTrigger()
        set h = GetHandleId(trig)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_VISION_DUMMY, visionDummy)
        call SaveInteger(HY, h, HY_KEY_MAX_SLASHES, maxSlashes)
        call SaveInteger(HY, h, HY_KEY_BLADE_FURY_LEVEL, bladeFuryLevel)
        call SaveInteger(HY, h, HY_KEY_SLASH_INDEX, 2)
        call SaveEffectHandle(HY, h, HY_KEY_WEAPON_FX, AddSpecialEffectTarget("Abilities\\Weapons\\PhoenixMissile\\Phoenix_Missile_mini.mdl", caster, GetHeroWeaponAttachPointName(caster)))
        call TriggerRegisterTimerEvent(trig, .4, true)
        call TriggerAddCondition(trig, Condition(function OnSlashUpdate))
        if bonusAs > 0 then
            call UnitAddStateBonus(caster, bonusAs, UNIT_BONUS_ATTACK_SPEED)
            call SaveInteger(HY, h, HY_KEY_AS_BONUS, bonusAs)
        endif
        call DestroyTimer(tm)
        call FlushChildHashtable(HY, tmH)
        set tm = null
        set caster = null
        set target = null
        set trig = null
        set visionDummy = null
    endfunction

    function OmnislashOnSpellEffect takes nothing returns nothing
        local timer tm = null
        local integer h
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            set tm = CreateTimer()
            set h = GetHandleId(tm)
            call SaveUnitHandle(HY, h, HY_KEY_DELAY_CASTER, GetTriggerUnit())
            call SaveUnitHandle(HY, h, HY_KEY_DELAY_TARGET, GetSpellTargetUnit())
            call TimerStart(tm, 0, false, function OnDelayedStart)
            set tm = null
        endif
    endfunction

endscope
