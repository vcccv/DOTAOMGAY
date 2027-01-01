
scope AstralImprisonment

    globals
        constant integer SKILL_INDEX_ASTRAL_IMPRISONMENT = GetHeroSKillIndexBySlot(HERO_INDEX_OBSIDIAN_DESTROYER, 2)

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_FX = 32
        private constant integer HY_KEY_STOLEN_INT = 262
    endglobals

    private function OnIntStealExpired takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer stolenInt = LoadInteger(HY, h, HY_KEY_STOLEN_INT)
        call SetHeroInt(target, GetHeroInt(target, false) + stolenInt, true)
        call SetHeroInt(caster, GetHeroInt(caster, false) - stolenInt, true)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        set trig = null
        set caster = null
        set target = null
        return false
    endfunction

    private function OnImprisonExpired takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        // 4303: 跨技能共享星体禁锢状态标记
        call SaveInteger(HY, GetHandleId(target), 4303, 2)
        call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))

        call UnitDecInvulnerableCount(target)
        call UnitDecHideExCount(target)
        call UnitDecStunCount(target)

        call ClearSelectionForPlayer(GetOwningPlayer(target))
        call SelectUnitAddForPlayer(target, GetOwningPlayer(target))
        // 748: 与神智之蚀共享的当前禁锢目标键
        call RemoveSavedHandle(HY, GetHandleId(caster), 748)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        set trig = null
        set caster = null
        set target = null
        return false
    endfunction

    // 供星体禁锢与神杖神智之蚀共用
    function AstralImprisonmentApply takes unit caster, unit target, integer level, boolean consumeSpellShield returns nothing
        local integer stolenInt = IMinBJ(GetHeroInt(target, false), 1 + level * 3) + 2
        local trigger trig
        local integer h
        local unit dummy = CreateUnit(GetOwningPlayer(target), 'o019', GetUnitX(target), GetUnitY(target), 0)
        local boolean hasSpellShield = UnitHasSpellShield(target)
        if GetUnitTypeId(caster) == 'e00E' then
            if HaveSavedHandle(HY, GetHandleId(caster), 0) then
                set caster = LoadUnitHandle(HY, GetHandleId(caster), 0)
                if hasSpellShield then
                    call UnitRemoveSpellShield(target)
                endif
            else
                set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
            endif
        endif
        if IsUnitEnemy(target, GetOwningPlayer(caster)) == false or hasSpellShield == false then
            call UnitApplyTimedLife(dummy, 'BTLF', level + 1)
            call SaveInteger(HY, GetHandleId(target), 4303, 1)
            set trig = CreateTrigger()
            set h = GetHandleId(trig)

            call UnitIncInvulnerableCount(target)
            call UnitIncStunCountSafe(target)
            call UnitIncHideExCount(target)

            call SaveEffectHandle(HY, h, HY_KEY_FX, AddSpecialEffect("Abilities\\Spells\\Demon\\DarkConversion\\ZombifyTarget.mdl", GetUnitX(target), GetUnitY(target)))
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call TriggerRegisterTimerEvent(trig, level, false)
            call TriggerAddCondition(trig, Condition(function OnImprisonExpired))
            if IsUnitEnemy(target, GetOwningPlayer(caster)) then
                call SaveUnitHandle(HY, GetHandleId(caster), 748, target)
                call SetHeroInt(target, GetHeroInt(target, false) - stolenInt, true)
                call SetHeroInt(caster, GetHeroInt(caster, false) + stolenInt, true)
                set trig = CreateTrigger()
                set h = GetHandleId(trig)
                call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
                call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
                call SaveInteger(HY, h, HY_KEY_STOLEN_INT, stolenInt)
                call TriggerRegisterTimerEvent(trig, 50, false)
                call TriggerRegisterDeathEvent(trig, caster)
                call TriggerRegisterDeathEvent(trig, target)
                call TriggerAddCondition(trig, Condition(function OnIntStealExpired))
            endif
        endif
        if IsUnitAlly(target, GetOwningPlayer(caster)) == false and hasSpellShield and consumeSpellShield then
            call UnitRemoveSpellShield(target)
        endif
        set dummy = null
        set trig = null
    endfunction

    // 星体禁锢禁用帮助检查
    function AstralImprisonmentOnSpellCast takes nothing returns nothing
        if IsUnitAlly(GetSpellTargetUnit(), GetOwningPlayer(GetTriggerUnit())) and LoadBoolean(HY, GetHandleId(GetOwningPlayer(GetSpellTargetUnit())), 139) and GetSpellTargetUnit() != GetTriggerUnit() then
            call EXStopUnit(GetTriggerUnit())
            call InterfaceErrorForPlayer(GetOwningPlayer(GetTriggerUnit()), GetObjectName('n038'))
        endif
    endfunction

    // 星体禁锢
    function AstralImprisonmentOnSpellEffect takes nothing returns nothing
        call AstralImprisonmentApply(GetTriggerUnit(), GetSpellTargetUnit(), GetUnitAbilityLevel(GetTriggerUnit(), 'A0OJ'), false)
    endfunction

endscope
