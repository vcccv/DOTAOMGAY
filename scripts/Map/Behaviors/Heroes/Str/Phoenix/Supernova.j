
scope Supernova

    globals
        constant integer SKILL_INDEX_SUPERNOVA = GetHeroSKillIndexBySlot(HERO_INDEX_PHOENIX, 4)

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_ALLY = 3
        private constant integer HY_KEY_X = 6
        private constant integer HY_KEY_Y = 7
        private constant integer HY_KEY_RADIANCE_DUMMY = 19
        private constant integer HY_KEY_VISION_DUMMY = 239
        private constant integer HY_KEY_SUN_FX_DUMMY = 588
        private constant integer HY_KEY_SUN_UNIT = 589

        private unit enumCaster = null
        private integer enumLevel = 0
    endglobals

    private function OnBurnEnumApply takes nothing returns nothing
        local unit caster = enumCaster
        local unit target = GetEnumUnit()
        call UnitDamageTargetEx(caster, target, 1, 40 + 20 * enumLevel)
        call AttachEffectUntilDeathOrTimeout("Doodads\\Cinematic\\FireTrapUp\\FireTrapUp.mdl", target, "origin", 1)
        set caster = null
        set target = null
    endfunction

    private function OnBurnAuraTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local group g
        if GetTriggerEventId() == EVENT_UNIT_DEATH then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            set TempUnit = caster
            set enumCaster = caster
            set enumLevel = level
            set g = AllocationGroup(434)
            call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), 1000, Condition(function FilterLivingEnemyNonStructureNonWard))
            call ForGroup(g, function OnBurnEnumApply)
            call DeallocateGroup(g)
            set g = null
        endif
        set trig = null
        set caster = null
        return false
    endfunction

    private function OnEggTrackTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit sunUnit = LoadUnitHandle(HY, h, HY_KEY_SUN_UNIT)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit ally = LoadUnitHandle(HY, h, HY_KEY_ALLY)
        local real x = LoadReal(HY, h, HY_KEY_X)
        local real y = LoadReal(HY, h, HY_KEY_Y)
        if GetTriggerEventId() == EVENT_UNIT_DEATH then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        elseif GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if SpellDamageCount > 0 or IsUnitIllusion(GetEventDamageSource()) then
                call SetUnitToReduceDamage(sunUnit, GetEventDamage())
            endif
        else
            if GetUnitX(sunUnit) != x or GetUnitY(sunUnit) != y then
                call SetUnitPosition(sunUnit, x, y)
            endif
            call IssueImmediateOrderById(ally, 851972)
            if GetUnitX(ally) != x or GetUnitY(ally) != y then
                call SetUnitPosition(ally, x, y)
            endif
            if GetUnitY(caster) != x or GetUnitY(caster) != y then
                call SetUnitPosition(caster, x, y)
            endif
            set sunUnit = LoadUnitHandle(HY, h, HY_KEY_RADIANCE_DUMMY)
            call SetUnitX(sunUnit, GetWidgetX(caster))
            call SetUnitY(sunUnit, GetWidgetY(caster))
        endif
        if GetTriggerEvalCount(trig) == 1 then
            call PauseUnit(caster, true)
        endif
        set trig = null
        set sunUnit = null
        set caster = null
        set ally = null
        return false
    endfunction

    private function OnEggResolve takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit ally = LoadUnitHandle(HY, h, HY_KEY_ALLY)
        local unit fxDummy = LoadUnitHandle(HY, h, HY_KEY_SUN_FX_DUMMY)
        local unit sunUnit = LoadUnitHandle(HY, h, HY_KEY_SUN_UNIT)
        local unit visionDummy = LoadUnitHandle(HY, h, HY_KEY_VISION_DUMMY)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local unit dummy
        if GetTriggerEventId() == EVENT_UNIT_DEATH then
            call StopSound(snd_SupernovaLoop, false, false)
            call ShowUnit(fxDummy, false)
            call ShowUnit(visionDummy, false)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call ShowUnit(caster, true)
            call UnitRemoveAbility(caster, 'A04R')
            call SetUnitInvulnerable(caster, false)
            call PauseUnit(caster, false)
            if ally != null and ally != caster then
                call ShowUnit(ally, true)
                call UnitRemoveAbility(ally, 'A04R')
                call SetUnitInvulnerable(ally, false)
                call PauseUnit(ally, false)
                if LocalPlayer == GetOwningPlayer(ally) then
                    call ClearSelection()
                    call SelectUnit(ally, true)
                endif
                call SetWidgetLife(ally, 1)
                set dummy = CreateUnit(GetOwningPlayer(GetKillingUnit()), 'e00E', 0, 0, 0)
                if IsUnitType(ally, UNIT_TYPE_SUMMONED) == false then
                    call UnitRemoveBuffs(ally, true, true)
                endif
                call UnitRemoveAbility(ally, 'Aetl')
                call UnitDamageTargetEx(dummy, ally, 4, 100000000)
            endif
            if LocalPlayer == GetOwningPlayer(caster) then
                call ClearSelection()
                call SelectUnit(caster, true)
            endif
            call SetWidgetLife(caster, 1)
            set dummy = CreateUnit(GetOwningPlayer(GetKillingUnit()), 'e00E', 0, 0, 0)
            if IsUnitType(caster, UNIT_TYPE_SUMMONED) == false then
                call UnitRemoveBuffs(caster, true, true)
            endif
            call UnitRemoveAbility(caster, 'Aetl')
            call UnitDamageTargetEx(dummy, caster, 4, 100000000)
            set dummy = null
        else
            if GetTriggerEvalCount(trig) == 1 then
                call SetUnitFlyHeight(sunUnit, 0, 200)
            elseif GetTriggerEvalCount(trig) == 2 then
                call PauseUnit(sunUnit, false)
                call UnitApplyTimedLife(sunUnit, 'BTLF', .1)
                call StopSound(snd_SupernovaLoop, false, false)
                call StartSound(snd_SupernovaExplode)
                call DestroyEffect(AddSpecialEffect("war3mapImported\\FireNova2.mdx", GetUnitX(fxDummy), GetUnitY(fxDummy)))
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
                call ShowUnit(caster, true)
                call UnitRemoveAbility(caster, 'A04R')
                call GBX(ally)
                call TWE(caster, false)
                call FixUnitSkillsBug(caster)
                call SetUnitInvulnerable(caster, false)
                call SetUnitAnimationByIndex(caster, 8)
                call QueueUnitAnimation(caster, "idle")
                call PauseUnit(caster, false)
                if LocalPlayer == GetOwningPlayer(caster) then
                    call ClearSelection()
                    call SelectUnit(caster, true)
                endif
                if ally != null and ally != caster then
                    call ShowUnit(ally, true)
                    call UnitRemoveAbility(ally, 'A04R')
                    call SetUnitInvulnerable(ally, false)
                    call SetUnitAnimationByIndex(ally, 8)
                    call QueueUnitAnimation(ally, "idle")
                    call PauseUnit(ally, false)
                    call TWE(ally, false)
                    call FixUnitSkillsBug(ally)
                    call GBX(ally)
                    if LocalPlayer == GetOwningPlayer(ally) and IsUnitIllusion(ally) == false then
                        call ClearSelection()
                        call SelectUnit(ally, true)
                    endif
                    call StartTimedUnitFlag(ally, 'AFRZ', .03)
                    call SetWidgetLife(ally, GetUnitState(ally, UNIT_STATE_MAX_LIFE))
                    call SetUnitState(ally, UNIT_STATE_MANA, GetUnitState(ally, UNIT_STATE_MAX_MANA))
                endif
                call ShowUnit(fxDummy, false)
                call ShowUnit(visionDummy, false)
                call StartTimedUnitFlag(caster, 'AFRZ', .03)
                call SetWidgetLife(caster, GetUnitState(caster, UNIT_STATE_MAX_LIFE))
                call SetUnitState(caster, UNIT_STATE_MANA, GetUnitState(caster, UNIT_STATE_MAX_MANA))
                set dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), 0)
                call UnitAddPermanentAbility(dummy, 'A1ZT')
                call SetUnitAbilityLevel(dummy, 'A1ZT', level)
                call IssueImmediateOrderById(dummy, 852127)
                set dummy = null
            endif
        endif
        set trig = null
        set caster = null
        set fxDummy = null
        set visionDummy = null
        set sunUnit = null
        set ally = null
        return false
    endfunction

    private function StartSupernova takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local unit fxDummy = CreateUnit(GetOwningPlayer(caster), 'h0BX', x, y, 0)
        local unit sunUnit
        local unit visionDummy = CreateUnit(GetOwningPlayer(caster), 'h0CL', x, y, 0)
        local integer level = GetUnitAbilityLevel(caster, 'A1RK') + GetUnitAbilityLevel(caster, 'A43H')
        local unit dummy
        local unit ally = GetSpellTargetUnit()
        if level == 1 then
            set sunUnit = CreateUnit(GetOwningPlayer(caster), 'h0CV', x, y, 0)
        elseif level == 2 then
            set sunUnit = CreateUnit(GetOwningPlayer(caster), 'h0CX', x, y, 0)
        elseif level == 3 then
            set sunUnit = CreateUnit(GetOwningPlayer(caster), 'h0CW', x, y, 0)
        endif
        call AddSpecialEffectTarget("war3mapImported\\PhoenixDown_2.mdl", fxDummy, "origin")
        if LocalPlayer == GetOwningPlayer(caster) then
            call ClearSelection()
            call SelectUnit(sunUnit, true)
        endif
        call KillTreeByCircle(x, y, 400)
        call SetUnitInvulnerable(caster, true)
        call ShowUnit(caster, false)
        call UnitAddPermanentAbility(caster, 'A04R')
        if ally != null and ally != caster then
            call ShowUnit(ally, false)
            call UnitAddPermanentAbility(ally, 'A04R')
            call SetUnitX(ally, x)
            call SetUnitY(ally, y)
        endif
        call StartSound(snd_SupernovaLoop)
        call UnitRemoveAbility(sunUnit, 'Arav')
        call UnitApplyTimedLife(fxDummy, 'BTLF', 6.1)
        call UnitApplyTimedLife(visionDummy, 'BTLF', 6.1)
        call UnitApplyTimedLife(sunUnit, 'BTLF', 6.1)
        call TriggerRegisterTimerEvent(trig, 5.2, false)
        call TriggerRegisterTimerEvent(trig, 6, false)
        call TriggerAddCondition(trig, Condition(function OnEggResolve))
        call TriggerRegisterUnitEvent(trig, sunUnit, EVENT_UNIT_DEATH)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_ALLY, ally)
        call SaveUnitHandle(HY, h, HY_KEY_SUN_FX_DUMMY, fxDummy)
        call SaveUnitHandle(HY, h, HY_KEY_SUN_UNIT, sunUnit)
        call SaveUnitHandle(HY, h, HY_KEY_VISION_DUMMY, visionDummy)
        call SaveReal(HY, h, HY_KEY_X, x * 1.)
        call SaveReal(HY, h, HY_KEY_Y, y * 1.)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        set trig = CreateTrigger()
        set h = GetHandleId(trig)
        call TriggerRegisterTimerEvent(trig, 1, true)
        call TriggerRegisterUnitEvent(trig, sunUnit, EVENT_UNIT_DEATH)
        call TriggerAddCondition(trig, Condition(function OnBurnAuraTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        set trig = CreateTrigger()
        set h = GetHandleId(trig)
        call TriggerRegisterTimerEvent(trig, .02, true)
        call TriggerRegisterUnitEvent(trig, sunUnit, EVENT_UNIT_DEATH)
        call TriggerRegisterUnitEvent(trig, sunUnit, EVENT_UNIT_DAMAGED)
        call TriggerAddCondition(trig, Condition(function OnEggTrackTick))
        call SaveUnitHandle(HY, h, HY_KEY_SUN_UNIT, sunUnit)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_ALLY, ally)
        call SaveReal(HY, h, HY_KEY_X, x * 1.)
        call SaveReal(HY, h, HY_KEY_Y, y * 1.)
        if GYX(caster, 'I0A8') then
            set dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', x, y, 0)
            call UnitAddPermanentAbility(dummy, 'A04I')
            call SaveUnitHandle(HY, h, HY_KEY_RADIANCE_DUMMY, dummy)
            set dummy = null
        endif
        set visionDummy = null
        set trig = null
        set caster = null
        set fxDummy = null
        set sunUnit = null
        set ally = null
    endfunction

    // 超新星
    function SupernovaOnSpellEffect takes nothing returns nothing
        if LoadInteger(HY, GetHandleId(GetTriggerUnit()), 1111111) != 1 then
            call StartSupernova()
        endif
    endfunction

endscope
