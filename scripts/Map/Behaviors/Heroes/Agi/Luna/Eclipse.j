scope Eclipse

    globals
        private constant integer ECLIPSE_ABILITY_ID = 'A054'
        private constant integer ECLIPSE_UPGRADED_ABILITY_ID = 'A00U'

        private constant integer HY_KEY_IS_POINT_TARGET = 0
        private constant integer HY_KEY_ORIG_CASTER = 0
        private constant integer HY_KEY_POINT_X = 0
        private constant integer HY_KEY_POINT_Y = 1
        private constant integer HY_KEY_CENTER_UNIT = 14
        private constant integer HY_KEY_TOTAL_BEAMS = 216
        private constant integer HY_KEY_BEAM_LEVEL = 217
        private constant integer HY_KEY_MAX_HITS = 218

        private integer enumTriggerHandle = 0
    endglobals

    private function IsValidBeamTarget takes nothing returns boolean
        if FilterNonMagicImmuneLivingEnemy() and IsUnitVisibleToPlayer(GetFilterUnit(), GetOwningPlayer(TempUnit)) then
            if LoadInteger(HY, enumTriggerHandle, GetHandleId(GetFilterUnit())) < Q2 then
                return true
            endif
        endif
        return false
    endfunction

    private function OnBeamTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit centerUnit = LoadUnitHandle(HY, h, HY_KEY_CENTER_UNIT)
        local integer beamLevel = LoadInteger(HY, h, HY_KEY_BEAM_LEVEL)
        local integer totalBeams = LoadInteger(HY, h, HY_KEY_TOTAL_BEAMS)
        local integer maxHits = LoadInteger(HY, h, HY_KEY_MAX_HITS)
        local group g = AllocationGroup(214)
        local real x = GetUnitX(centerUnit)
        local real y = GetUnitY(centerUnit)
        local unit target
        local boolean isActive

        if LoadBoolean(HY, h, HY_KEY_IS_POINT_TARGET) then
            set isActive = true
            set x = LoadReal(HY, h, HY_KEY_POINT_X)
            set y = LoadReal(HY, h, HY_KEY_POINT_Y)
        else
            set isActive = IsUnitDeath(centerUnit) == false
            set x = GetUnitX(centerUnit)
            set y = GetUnitY(centerUnit)
        endif
        set TempUnit = centerUnit
        set Q2 = maxHits
        set enumTriggerHandle = GetHandleId(t)
        call GroupEnumUnitsInArea(g, x, y, 675, Condition(function IsValidBeamTarget))
        set target = GroupPickRandomUnit(g)
        call DeallocateGroup(g)
        if isActive and target != null and GetUnitTypeId(target) != 'u009' then
            call SaveInteger(HY, enumTriggerHandle, GetHandleId(target), LoadInteger(HY, enumTriggerHandle, GetHandleId(target)) + 1)
            call AttachEffectUntilDeathOrTimeout("effects\\Eclipse.mdx", target, "origin", 3)
            call UnitDamageTargetEx(centerUnit, target, 1, 300)
        elseif isActive then
            set x = x + GetRandomInt(-350, 350)
            set y = y + GetRandomInt(-350, 350)
            call CreateTimedPointEffect("effects\\Eclipse.mdx", x, y, 1.5)
        endif
        if (GetTriggerEvalCount(t) + 1) == totalBeams or isActive == false then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set t = null
        set centerUnit = null
        set g = null
        set target = null
        return false
    endfunction

    function EclipseOnSpellEffect takes nothing returns nothing
        local unit centerUnit = GetTriggerUnit()
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local integer totalBeams
        local integer beamLevel = 4
        local integer maxHits

        if GetSpellAbilityId() == ECLIPSE_ABILITY_ID then
            set totalBeams = 2 + 3 * GetUnitAbilityLevel(centerUnit, ECLIPSE_ABILITY_ID)
            call SaveUnitHandle(HY, h, HY_KEY_ORIG_CASTER, centerUnit)
            set maxHits = 4 + GetUnitAbilityLevel(centerUnit, ECLIPSE_ABILITY_ID)
            call E1X("Abilities\\Spells\\NightElf\\Tranquility\\Tranquility.mdx", GetUnitX(centerUnit), GetUnitY(centerUnit), 2)
        else
            set totalBeams = 6 * GetUnitAbilityLevel(centerUnit, ECLIPSE_UPGRADED_ABILITY_ID)
            set maxHits = 60
            call SaveUnitHandle(HY, h, HY_KEY_ORIG_CASTER, centerUnit)
            if GetSpellTargetUnit() == null or IsUnitEnemy(GetSpellTargetUnit(), GetOwningPlayer(centerUnit)) then
                call SaveBoolean(HY, h, HY_KEY_IS_POINT_TARGET, true)
                call SaveReal(HY, h, HY_KEY_POINT_X, GetSpellTargetX())
                call SaveReal(HY, h, HY_KEY_POINT_Y, GetSpellTargetY())
                call UnitApplyTimedLife(CreateUnit(GetOwningPlayer(centerUnit), 'o01P', GetSpellTargetX(), GetSpellTargetY(), 0), 'BTLF', 7)
                call E1X("Abilities\\Spells\\NightElf\\Tranquility\\Tranquility.mdx", GetSpellTargetX(), GetSpellTargetY(), 2)
            else
                set centerUnit = GetSpellTargetUnit()
                call AddTimedEffectToUnit("Units\\NightElf\\Owl\\Owl.mdl", centerUnit, "origin", 4)
                call E1X("Abilities\\Spells\\NightElf\\Tranquility\\Tranquility.mdx", GetUnitX(centerUnit), GetUnitY(centerUnit), 2)
            endif
        endif
        call SaveInteger(HY, h, HY_KEY_BEAM_LEVEL, beamLevel)
        call SaveInteger(HY, h, HY_KEY_TOTAL_BEAMS, totalBeams)
        call SaveInteger(HY, h, HY_KEY_MAX_HITS, maxHits)
        call SaveUnitHandle(HY, h, HY_KEY_CENTER_UNIT, centerUnit)
        call TriggerRegisterTimerEvent(t, .6, true)
        call TriggerAddCondition(t, Condition(function OnBeamTick))
        call TriggerEvaluate(t)
        call YHR(10., true)

        set t = null
        set centerUnit = null
    endfunction

endscope
