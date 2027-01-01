scope TimeLapse

    globals
        private constant integer HY_KEY_TARGET = 26
        private constant integer HY_KEY_MANA = 242
    endglobals

    private function OnRestoreMana takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        call SetUnitState(LoadUnitHandle(HY, h, HY_KEY_TARGET), UNIT_STATE_MANA, LoadReal(HY, h, HY_KEY_MANA))
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        set trig = null
        return false
    endfunction

    private function ScheduleManaRestore takes unit target, real mana returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        call TriggerRegisterTimerEvent(trig, 0, false)
        call TriggerAddCondition(trig, Condition(function OnRestoreMana))
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveReal(HY, h, HY_KEY_MANA, mana * 1.)
        set trig = null
    endfunction

    function TimeLapseOnSpellCast takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        if IsUnitIllusion(target) then
            call EXStopUnit(caster)
            call InterfaceErrorForPlayer(GetOwningPlayer(caster), "无法作用于幻象.")
        elseif LoadBoolean(HY, GetHandleId(GetOwningPlayer(target)), 139) and GetOwningPlayer(target) != GetOwningPlayer(caster) then
            call EXStopUnit(caster)
            call InterfaceErrorForPlayer(GetOwningPlayer(caster), "目标拒绝了队友的帮助.")
        endif
        set caster = null
        set target = null
    endfunction

    function TimeLapseOnSpellEffect takes nothing returns nothing
        local unit target = GetTriggerUnit()
        local integer h
        local real hp
        local real mp
        local real x
        local real y
        if GetSpellAbilityId() == 'A3DM' then
            set target = GetSpellTargetUnit()
        endif
        set h = GetHandleId(target)
        // 7201/7251/7301/7351 为全局英雄历史状态采样键（血/蓝/X/Y）
        set hp = RMaxBJ(LoadReal(HY, h, 7200 + 1), 1)
        set mp = RMaxBJ(LoadReal(HY, h, 7250 + 1), 1)
        set x = LoadReal(HY, h, 7300 + 1)
        set y = LoadReal(HY, h, 7350 + 1)
        if LoadReal(HY, h, 7200 + 1) > 1 and GetWidgetLife(target) > 1 then
            call AddSpecialEffect("Abilities\\Spells\\NightElf\\Blink\\BlinkTarget.mdl", GetUnitX(target), GetUnitY(target))
            call SetUnitX(target, x)
            call SetUnitY(target, y)
            call StartTimedUnitFlag(target, 'AFRZ', .03)
            call SetWidgetLife(target, hp)
            call SetUnitState(target, UNIT_STATE_MANA, mp)
            if IsUnitType(target, UNIT_TYPE_SUMMONED) == false then
                call UnitRemoveBuffs(target, false, true)
            endif
            call GBX(target)
            call ScheduleManaRestore(target, mp)
        endif
        set target = null
    endfunction

endscope
