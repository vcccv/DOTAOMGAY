
scope PitOfMalice

    globals
        constant integer SKILL_INDEX_PIT_OF_MALICE = GetHeroSKillIndexBySlot(HERO_INDEX_PIT_LORD, 2)

        private constant integer HY_KEY_X = 6
        private constant integer HY_KEY_Y = 7
        private constant integer HY_KEY_HIT_GROUP = 22
        private constant integer HY_KEY_CASTER = 221
        private constant integer HY_KEY_FX_BASE = 2700

        private unit enumCaster = null
        private group enumHitGroup = null
    endglobals

    private function OnPitEnumApply takes nothing returns nothing
        local unit target = GetEnumUnit()
        local unit dummy
        if IsUnitInGroup(target, enumHitGroup) == false and IsUnitVisibleToPlayer(target, GetOwningPlayer(enumCaster)) then
            set dummy = CreateUnit(GetOwningPlayer(enumCaster), 'e00E', GetUnitX(target), GetUnitY(target), 0)
            call UnitAddPermanentAbility(dummy, 'A0RI')
            call SetUnitAbilityLevel(dummy, 'A0RI', GetUnitAbilityLevel(enumCaster, 'A0RA'))
            if IssueTargetOrderById(dummy, 852106, target) then
                call GroupAddUnit(enumHitGroup, target)
                call UnitDamageTargetEx(enumCaster, target, 1, 100)
            endif
            call UnitRemoveAbility(dummy, 'A0RI')
            set dummy = null
        endif
        set target = null
    endfunction

    private function OnPitTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local integer i
        local group hitGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        local real x = LoadReal(HY, h, HY_KEY_X)
        local real y = LoadReal(HY, h, HY_KEY_Y)
        local group g = AllocationGroup(374)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        set TempUnit = caster
        set enumCaster = caster
        set enumHitGroup = hitGroup
        call GroupEnumUnitsInArea(g, x, y, 275, Condition(function FilterLivingEnemyNonStructureNonWard))
        call ForGroup(g, function OnPitEnumApply)
        call DeallocateGroup(g)
        if GetTriggerEvalCount(trig) > 7 * 10 then
            set i = 1
            loop
            exitwhen i > 16
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX_BASE + i))
                set i = i + 1
            endloop
            call DeallocateGroup(hitGroup)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set trig = null
        set hitGroup = null
        set g = null
        set caster = null
        return false
    endfunction

    // 怨念深渊
    function PitOfMaliceOnSpellEffect takes nothing returns nothing
        local integer i = 1
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()
        local real x
        local real y
        local integer ringCount = 16
        local string fxPath = "Abilities\\Spells\\Undead\\Graveyard\\GraveMarker.mdl"
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local group hitGroup = AllocationGroup(375)
        call CreateFogModifierTimedForPlayer(GetOwningPlayer(GetTriggerUnit()), 7, tx, ty, 300 + 500)
        call PlaySoundAtPosition(snd_PitOfMalice, tx, ty)
        call TriggerRegisterTimerEvent(trig, .1, true)
        call TriggerAddCondition(trig, Condition(function OnPitTick))
        call SaveGroupHandle(HY, h, HY_KEY_HIT_GROUP, hitGroup)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, GetTriggerUnit())
        call SaveReal(HY, h, HY_KEY_X, tx * 1.)
        call SaveReal(HY, h, HY_KEY_Y, ty * 1.)
        call CreateCorpse(GetOwningPlayer(GetTriggerUnit()), 'ugho', tx, ty, 0)
        loop
        exitwhen i > ringCount
            set x = tx + 300 * Cos(i * 360 / ringCount * bj_DEGTORAD)
            set y = ty + 300 * Sin(i * 360 / ringCount * bj_DEGTORAD)
            call SaveEffectHandle(HY, h, HY_KEY_FX_BASE + i, AddSpecialEffect(fxPath, x, y))
            if i == 1 or i == 5 or i == 9 or i == 13 then
                set x = tx + 275 * Cos(i * 360 / ringCount * bj_DEGTORAD)
                set y = ty + 275 * Sin(i * 360 / ringCount * bj_DEGTORAD)
                call CreateCorpse(GetOwningPlayer(GetTriggerUnit()), 'ugho', x, y, 0)
            endif
            set i = i + 1
        endloop
        set trig = null
        set hitGroup = null
    endfunction

endscope
