scope Weave

    globals
        private constant integer WEAVE_ABILITY_ID = 'A10Q'
        private constant integer WEAVE_UPGRADED_ABILITY_ID = 'A1DB'

        private constant integer HY_KEY_ARMOR_STEP = 0
        private constant integer HY_KEY_GROUP = 22
        private constant integer HY_KEY_CASTER_PLAYER = 54
        private constant integer HY_KEY_DURATION = 188

        private player enumCasterPlayer = null
        private integer enumTick = 0
        private real enumArmorStep = 0.
    endglobals

    private function OnEnumRestoreArmor takes nothing returns nothing
        local unit target = GetEnumUnit()
        local integer applied = LoadInteger(OtherHashTable, GetHandleId(target), GetHandleId(GetTriggeringTrigger()))

        if IsUnitAlly(target, enumCasterPlayer) == false then
            call UnitAddStateBonus(target, applied, UNIT_BONUS_ARMOR)
        else
            call UnitSubStateBonus(target, applied, UNIT_BONUS_ARMOR)
        endif
        call SaveInteger(OtherHashTable, GetHandleId(target), GetHandleId(GetTriggeringTrigger()), 0)

        set target = null
    endfunction

    private function OnEnumStepArmor takes nothing returns nothing
        local unit target = GetEnumUnit()
        local integer nextDelta = R2I(enumTick * enumArmorStep)
        local integer prevDelta

        if enumTick > 0 then
            set prevDelta = R2I((enumTick - 1) * enumArmorStep)
            if IsUnitAlly(target, enumCasterPlayer) == false then
                call UnitAddStateBonus(target, prevDelta, UNIT_BONUS_ARMOR)
            else
                call UnitSubStateBonus(target, prevDelta, UNIT_BONUS_ARMOR)
            endif
        endif
        if IsUnitDeath(target) == false then
            if IsUnitAlly(target, enumCasterPlayer) == false then
                call UnitSubStateBonus(target, nextDelta, UNIT_BONUS_ARMOR)
                call SaveInteger(OtherHashTable, GetHandleId(target), GetHandleId(GetTriggeringTrigger()), nextDelta)
            else
                call UnitAddStateBonus(target, nextDelta, UNIT_BONUS_ARMOR)
                call SaveInteger(OtherHashTable, GetHandleId(target), GetHandleId(GetTriggeringTrigger()), nextDelta)
            endif
        endif

        set target = null
    endfunction

    private function OnWeaveTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local group g = LoadGroupHandle(HY, h, HY_KEY_GROUP)
        local player casterPlayer = LoadPlayerHandle(HY, h, HY_KEY_CASTER_PLAYER)
        local integer count = GetTriggerEvalCount(t)
        local integer duration = LoadInteger(HY, h, HY_KEY_DURATION)
        local real armorStep = LoadReal(HY, h, HY_KEY_ARMOR_STEP)

        set enumCasterPlayer = casterPlayer
        set enumTick = count
        set enumArmorStep = armorStep
        if count == duration then
            call ForGroup(g, function OnEnumRestoreArmor)
            call DeallocateGroup(g)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            call ForGroup(g, function OnEnumStepArmor)
        endif

        set enumCasterPlayer = null
        set t = null
        set g = null
        set casterPlayer = null
        return false
    endfunction

    private function OnEnumAttachWeaveFx takes nothing returns nothing
        call AttachEffectUntilDeathOrTimeout("Abilities\\Weapons\\AvengerMissile\\AvengerMissile.mdl", GetEnumUnit(), "chest", 3)
        call AttachEffectUntilDeathOrTimeout("Abilities\\Weapons\\AvengerMissile\\AvengerMissile.mdl", GetEnumUnit(), "chest", 3)
        call AttachEffectUntilDeathOrTimeout("Abilities\\Weapons\\AvengerMissile\\AvengerMissile.mdl", GetEnumUnit(), "right hand", 3)
        call AttachEffectUntilDeathOrTimeout("Abilities\\Weapons\\AvengerMissile\\AvengerMissile.mdl", GetEnumUnit(), "left hand", 3)
    endfunction

    function WeaveOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local group g = AllocationGroup(404)
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local integer level = GetUnitAbilityLevel(caster, WEAVE_ABILITY_ID)
        local integer duration = 24
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'h007', x, y, 0)
        local boolean hasScepter = false
        local real armorStep = level * .25 + .5

        if level == 0 then
            set level = GetUnitAbilityLevel(caster, WEAVE_UPGRADED_ABILITY_ID)
            set hasScepter = true
            set armorStep = level * .25 + 1.
        endif
        call SetUnitVertexColor(dummy, 255, 255, 255, 255)
        call UnitApplyTimedLife(dummy, 'BTLF', 5)
        if hasScepter then
            call GroupEnumUnitsInArea(g, x, y, 775, Condition(function FEX))
        else
            call GroupEnumUnitsInArea(g, x, y, 575, Condition(function FEX))
        endif
        call ForGroup(g, function OnEnumAttachWeaveFx)
        call SaveGroupHandle(HY, h, HY_KEY_GROUP, g)
        call SavePlayerHandle(HY, h, HY_KEY_CASTER_PLAYER, GetOwningPlayer(caster))
        call SaveInteger(HY, h, HY_KEY_DURATION, duration)
        call SaveReal(HY, h, HY_KEY_ARMOR_STEP, armorStep)
        call TriggerRegisterTimerEvent(t, 1, true)
        call TriggerAddCondition(t, Condition(function OnWeaveTick))
        call TriggerEvaluate(t)

        set caster = null
        set g = null
        set t = null
        set dummy = null
    endfunction

endscope
