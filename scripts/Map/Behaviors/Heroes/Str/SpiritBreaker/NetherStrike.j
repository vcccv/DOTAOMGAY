scope NetherStrike

    globals
        private constant integer NETHER_STRIKE_UPGRADED_ABILITY_ID = 'A1D8'
        private constant integer TARGET_VISION_ABILITY_ID = 'A314'
        private constant integer SCEPTER_IMMUNE_ABILITY_ID = 'A179'
        private constant integer LOTUS_ORB_ABILITY_ID = 'A3E9'

        private constant integer HY_KEY_HAS_SCEPTER = 0
        private constant integer HY_KEY_REFLECTED = 1
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_ABILITY_ID = 4
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_LAST_X = 23
        private constant integer HY_KEY_LAST_Y = 24

        private unit enumCaster = null
    endglobals

    private function BashSingleTarget takes unit caster, unit target returns nothing
        call GreaterBashApply(caster, target, true, 2)
    endfunction

    private function OnEnumBashTarget takes nothing returns nothing
        call GreaterBashApply(enumCaster, GetEnumUnit(), false, 2)
    endfunction

    private function BashAreaTargets takes unit caster, unit target returns nothing
        local group g = AllocationGroup(397)

        set TempUnit = caster
        set enumCaster = caster
        call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), 250, Condition(function FilterLivingEnemyNonStructureNonWard))
        call ForGroup(g, function OnEnumBashTarget)
        call DeallocateGroup(g)

        set enumCaster = null
        set g = null
    endfunction

    private function OnStrikeTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer count = GetTriggerEvalCount(t)
        local integer alpha
        local integer level
        local real angle
        local real lastX = LoadReal(HY, h, HY_KEY_LAST_X)
        local real lastY = LoadReal(HY, h, HY_KEY_LAST_Y)
        local real x = GetUnitX(target)
        local real y = GetUnitY(target)
        local real dist = GetDistanceBetween(x, y, lastX, lastY)

        call SaveReal(HY, h, HY_KEY_LAST_X, x * 1.)
        call SaveReal(HY, h, HY_KEY_LAST_Y, y * 1.)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH or dist > 1800 or count > 100 then
            call SetUnitVertexColorEx(caster, -1, -1, -1, 255)
            call UnitRemoveAbility(target, TARGET_VISION_ABILITY_ID)
            call UnitRemoveAbility(caster, SCEPTER_IMMUNE_ABILITY_ID)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            set alpha = 50 + count * 2
            call SetUnitVertexColorEx(caster, -1, -1, -1, alpha)
            if count == 1 then
                set level = LoadInteger(HY, h, HY_KEY_LEVEL)
                set angle = Atan2(GetUnitY(target) - GetUnitY(caster), GetUnitX(target) - GetUnitX(caster))
                call SetUnitPosition(caster, GetUnitX(target) + 80 * Cos(angle), GetUnitY(target) + 80 * Sin(angle))
                call SetUnitAnimation(caster, "attack")
                call IssueTargetOrderById(caster, 851983, target)
                if LoadBoolean(HY, h, HY_KEY_HAS_SCEPTER) then
                    call BashAreaTargets(caster, target)
                else
                    call BashSingleTarget(caster, target)
                endif
                call UnitDamageTargetEx(caster, target, 1, 50 + 100 * level)
                if not LoadBoolean(HY, h, HY_KEY_REFLECTED) and GetUnitAbilityLevel(target, LOTUS_ORB_ABILITY_ID) == 1 and IsUnitDeath(target) == false and IsUnitDeath(caster) == false then
                    call SaveUnitHandle(OtherHashTable2, LOTUS_ORB_ABILITY_ID, 0, target)
                    call SaveUnitHandle(OtherHashTable2, LOTUS_ORB_ABILITY_ID, 1, caster)
                    call SaveInteger(OtherHashTable2, LOTUS_ORB_ABILITY_ID, 0, LoadInteger(HY, h, HY_KEY_ABILITY_ID))
                    call SaveInteger(OtherHashTable2, LOTUS_ORB_ABILITY_ID, 1, level)
                    call ExecuteFunc("NetherStrikeOnLotusReflect")
                endif
            endif
        endif

        set t = null
        set caster = null
        set target = null
        return false
    endfunction

    private function StartNetherStrike takes unit caster, unit target, integer abilityId, integer level, boolean reflected returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local boolean hasScepter = abilityId == NETHER_STRIKE_UPGRADED_ABILITY_ID

        call UnitAddPermanentAbility(target, TARGET_VISION_ABILITY_ID)
        call GHX(target, caster, TARGET_VISION_ABILITY_ID)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveInteger(HY, h, HY_KEY_ABILITY_ID, abilityId)
        call SaveBoolean(HY, h, HY_KEY_HAS_SCEPTER, hasScepter)
        call SaveBoolean(HY, h, HY_KEY_REFLECTED, reflected)
        call SaveReal(HY, h, HY_KEY_LAST_X, GetUnitX(target) * 1.)
        call SaveReal(HY, h, HY_KEY_LAST_Y, GetUnitY(target) * 1.)
        call TriggerRegisterTimerEvent(t, .01, true)
        call TriggerRegisterDeathEvent(t, caster)
        call TriggerRegisterDeathEvent(t, target)
        call TriggerAddCondition(t, Condition(function OnStrikeTick))
        if hasScepter then
            call UnitAddPermanentAbility(caster, SCEPTER_IMMUNE_ABILITY_ID)
            call SetPlayerAbilityAvailableEx(GetOwningPlayer(caster), SCEPTER_IMMUNE_ABILITY_ID, false)
        endif

        set t = null
    endfunction

    function NetherStrikeOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer abilityId = GetSpellAbilityId()
        local integer level = GetUnitAbilityLevel(caster, abilityId)

        if IsUnitDummy(caster) and HaveSavedHandle(HY, GetHandleId(caster), 0) then
            set caster = LoadUnitHandle(HY, GetHandleId(caster), 0)
        endif
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call StartNetherStrike(caster, GetSpellTargetUnit(), abilityId, level, false)
        endif

        set caster = null
    endfunction

    function NetherStrikeOnLotusReflect takes nothing returns nothing
        local unit target = LoadUnitHandle(OtherHashTable2, LOTUS_ORB_ABILITY_ID, 1)

        call PlayLotusReflectEffect(LoadUnitHandle(OtherHashTable2, LOTUS_ORB_ABILITY_ID, 0))
        if UnitHasSpellShield(target) == false then
            call StartNetherStrike(LoadUnitHandle(OtherHashTable2, LOTUS_ORB_ABILITY_ID, 0), target, LoadInteger(OtherHashTable2, LOTUS_ORB_ABILITY_ID, 0), LoadInteger(OtherHashTable2, LOTUS_ORB_ABILITY_ID, 1), true)
        else
            call UnitRemoveSpellShield(target)
        endif
        set target = null
        call FlushChildHashtable(OtherHashTable2, LOTUS_ORB_ABILITY_ID)
    endfunction

endscope
