
scope EMP

    globals
        constant integer SKILL_INDEX_EMP = GetHeroSKillIndexBySlot(HERO_INDEX_INVOKER_WEX, 3)

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_ORB_DUMMY = 19
    endglobals

    private function BurnTargetMana takes unit caster, unit orbDummy, unit target, integer maxBurn returns nothing
        local real burnedMana = RMaxBJ(RMinBJ(GetUnitState(target, UNIT_STATE_MANA), maxBurn), 0)
        local real damage = burnedMana * .5
        local real restoredMana = 0
        if IsUnitMagicImmune(target) == false and burnedMana > 0 and IsUnitCyclone(target) == false then
            if IsUnitIllusion(target) == false then
                if GetUnitState(target, UNIT_STATE_MANA) > burnedMana then
                    set restoredMana = restoredMana + burnedMana
                else
                    set restoredMana = restoredMana + GetUnitState(target, UNIT_STATE_MANA)
                endif
            endif
            if GetWidgetLife(target) > (damage + .5) then
                call SetWidgetLife(target, GetWidgetLife(target) - damage)
            else
                call SetWidgetLife(target, 1)
                call UnitDamageTargetEx(orbDummy, target, 1, damage)
            endif
            call SetUnitState(target, UNIT_STATE_MANA, GetUnitState(target, UNIT_STATE_MANA) - burnedMana)
        endif
        set restoredMana = restoredMana / 2
        if IsUnitType(caster, UNIT_TYPE_HERO) then
            call SetUnitState(caster, UNIT_STATE_MANA, GetUnitState(caster, UNIT_STATE_MANA) + restoredMana)
        endif
    endfunction

    private function DetonateEMP takes unit orbDummy, integer level, unit caster returns nothing
        local group g = AllocationGroup(336)
        local unit iter
        set TempUnit = caster
        call GroupEnumUnitsInArea(g, GetUnitX(orbDummy), GetUnitY(orbDummy), 675, Condition(function FilterLivingEnemyNonStructureNonWard))
        loop
            set iter = FirstOfGroup(g)
            exitwhen iter == null
            call GroupRemoveUnit(g, iter)
            call BurnTargetMana(caster, orbDummy, iter, level * 100)
        endloop
        call DeallocateGroup(g)
        set g = null
        set iter = null
    endfunction

    private function OnChargeTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local integer count = GetTriggerEvalCount(trig)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local unit orbDummy = LoadUnitHandle(HY, h, HY_KEY_ORB_DUMMY)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit blastDummy
        local real chargeDuration = 2.00
        local real scale = 1 + (3.9 - 1) * count / (chargeDuration / .05)
        call SetUnitScale(orbDummy, scale, scale, scale)
        if count > (chargeDuration / .05) then
            call DetonateEMP(orbDummy, level, caster)
            set blastDummy = CreateUnit(GetOwningPlayer(orbDummy), 'e01O', GetUnitX(orbDummy), GetUnitY(orbDummy), 0)
            call SetUnitTimeScale(blastDummy, .3)
            call RemoveUnit(orbDummy)
            call KillUnit(blastDummy)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set trig = null
        set orbDummy = null
        set blastDummy = null
        set caster = null
        return false
    endfunction

    // 电磁脉冲
    function EMPOnSpellEffect takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local real angle = Atan2(y - GetUnitY(caster), x - GetUnitX(caster))
        local integer level = GetUnitAbilityLevel(caster, 'Z609')
        local unit orbDummy = CreateUnit(GetOwningPlayer(caster), 'e01M', x, y, angle * bj_RADTODEG)
        call TriggerRegisterTimerEvent(trig, .05, true)
        call TriggerAddCondition(trig, Condition(function OnChargeTick))
        call SaveUnitHandle(HY, h, HY_KEY_ORB_DUMMY, orbDummy)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        set trig = null
        set caster = null
        set orbDummy = null
    endfunction

endscope
