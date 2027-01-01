scope WhirlingDeath

    //***************************************************************************
    //*
    //*  死亡旋风
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_WHIRLING_DEATH = GetHeroSKillIndexBySlot(HERO_INDEX_GOBLIN_SHREDDER, 1)

        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_LOSS_AGI = 422
        private constant integer HY_KEY_LOSS_STR = 423
        private constant integer HY_KEY_LOSS_INT = 424

        private integer damageType
    endglobals

    private function OnStatRestore takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer lossAgi = LoadInteger(HY, h, HY_KEY_LOSS_AGI)
        local integer lossStr = LoadInteger(HY, h, HY_KEY_LOSS_STR)
        local integer lossInt = LoadInteger(HY, h, HY_KEY_LOSS_INT)

        if GetUnitAbilityLevel(target, 'A42S') == 0 or GetTriggerEvalCount(trig) > 35 or GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call SetHeroAgi(target, GetHeroAgi(target, false) + lossAgi, true)
            call SetHeroStr(target, GetHeroStr(target, false) + lossStr, true)
            call SetHeroInt(target, GetHeroInt(target, false) + lossInt, true)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif

        set trig = null
        set target = null
        return false
    endfunction

    private function OnDamageEnum takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetEnumUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A2FK')
        local trigger trig
        local integer h
        local integer primaryAttr
        local integer lossAgi
        local integer lossStr
        local integer lossInt
        local real ratio

        if IsUnitType(target, UNIT_TYPE_HERO) then
            set primaryAttr = GetHeroMainAttributesType(target)
            set ratio = .15
            call UnitAddAbilityToTimed(target, 'A42S', 1, 7, 'B0HJ')
            if primaryAttr == HERO_ATTRIBUTE_AGI then
                set lossAgi = R2I(ratio * GetHeroAgi(target, false)) - 1
                set lossStr = 0
                set lossInt = 0
            elseif primaryAttr == HERO_ATTRIBUTE_STR then
                set lossAgi = 0
                set lossStr = R2I(ratio * GetHeroStr(target, false)) - 1
                set lossInt = 0
            elseif primaryAttr == HERO_ATTRIBUTE_INT then
                set lossAgi = 0
                set lossStr = 0
                set lossInt = R2I(ratio * GetHeroInt(target, false)) - 1
            endif
            call SetHeroAgi(target, GetHeroAgi(target, false) - lossAgi, true)
            call SetHeroStr(target, GetHeroStr(target, false) - lossStr, true)
            call SetHeroInt(target, GetHeroInt(target, false) - lossInt, true)

            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call TriggerRegisterTimerEvent(trig, .2, true)
            call TriggerRegisterDeathEvent(trig, target)
            call TriggerAddCondition(trig, Condition(function OnStatRestore))
            call SaveInteger(HY, h, HY_KEY_LOSS_AGI, lossAgi)
            call SaveInteger(HY, h, HY_KEY_LOSS_INT, lossInt)
            call SaveInteger(HY, h, HY_KEY_LOSS_STR, lossStr)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            set trig = null
        endif

        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Other\\Stampede\\StampedeMissileDeath.mdl", target, "chest"))
        call UnitDamageTargetEx(caster, target, damageType, 50 + 50 * level)

        set caster = null
        set target = null
    endfunction

    function WhirlingDeathOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local group g = AllocationGroup(473)
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)

        if KillTreeByCircle(x, y, 300) > 0 then
            set damageType = 3
        else
            set damageType = 1
        endif

        call GroupEnumUnitsInArea(g, x, y, 300, Condition(function DDX))
        call ForGroup(g, function OnDamageEnum)
        call DeallocateGroup(g)
        call DestroyEffect(AddSpecialEffectTarget("war3mapImported\\WhirlingDeath_01.mdx", caster, "origin"))

        set caster = null
        set g = null
    endfunction

endscope
