scope Maledict

    globals
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_FX = 32
        private constant integer HY_KEY_INITIAL_HP = 392
    endglobals

    private function OnTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer evalCount = GetTriggerEvalCount(trig)
        local real startHp = LoadReal(HY, h, HY_KEY_INITIAL_HP)
        local real burstDamage = 0
        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call WHV(target, 'D002')
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            if evalCount == 4 or evalCount == 8 or evalCount == 12 then
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
                if evalCount == 12 then
                    call FlushChildHashtable(HY, h)
                    call DestroyTrigger(trig)
                elseif evalCount == 4 or evalCount == 8 then
                    call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
                    call SaveEffectHandle(HY, h, HY_KEY_FX, AddSpecialEffectTarget("effects\\NetherInferno.mdx", target, "origin"))
                endif
                set burstDamage = (level * .08 + .08) * RMaxBJ(startHp - GetWidgetLife(target), 0)
                if burstDamage > 0 then
                    call CommonTextTag("+" + I2S(R2I(burstDamage)), 2, target, .023, 68, 0, 187, 216)
                endif
            endif
            call UnitDamageTargetEx(caster, target, 1, level * 5 + burstDamage)
        endif
        set trig = null
        set caster = null
        set target = null
        return false
    endfunction

    private function OnEnumApply takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local unit target = GetEnumUnit()
        call UnitAddAbilityLevel1ToTimed(target, 'C002', 'D002', 12.)
        call DestroyEffect(AddSpecialEffectTarget("effects\\NetherInferno.mdx", target, "origin"))
        call TriggerRegisterTimerEvent(trig, 1, true)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerAddCondition(trig, Condition(function OnTick))
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call SaveReal(HY, h, HY_KEY_INITIAL_HP, GetWidgetLife(target) * 1.)
        call SaveEffectHandle(HY, h, HY_KEY_FX, AddSpecialEffectTarget("effects\\NetherInferno.mdx", target, "origin"))
        set trig = null
        set caster = null
        set target = null
    endfunction

    private function IsValidTarget takes nothing returns boolean
        return IsUnitIdType(GetUnitTypeId(GetFilterUnit()), UNIT_TYPE_HERO) and IsUnitEnemy(GetTriggerUnit(), GetOwningPlayer(GetFilterUnit())) and IsAliveNotStrucNotWard(GetFilterUnit())
    endfunction

    function MaledictOnSpellEffect takes nothing returns nothing
        local group g = AllocationGroup(421)
        call GroupEnumUnitsInArea(g, GetSpellTargetX(), GetSpellTargetY(), 165, Condition(function IsValidTarget))
        call ForGroup(g, function OnEnumApply)
        call DeallocateGroup(g)
        set g = null
    endfunction

endscope
