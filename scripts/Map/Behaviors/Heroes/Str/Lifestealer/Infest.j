scope Infest

    globals
        private unit enumCaster = null
        private integer enumLevel = 0

        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_HOST = 17
        private constant integer HY_KEY_DUMMY = 19
        // 与 war3map.j 公共弹道回调 YJI 约定的伤害键值
        private constant integer HY_KEY_MISSILE_DAMAGE = 20
        private constant integer HY_KEY_EFFECT_BASE = 32
        private constant integer HY_KEY_EFFECT_MARK = 177
        private constant integer HY_KEY_CONTROLLED = '{'
        // 保存在施法者句柄上，跨系统共用的感染状态标记（1=感染中，2=已离开）
        private constant integer HY_KEY_INFEST_STATE = 4310
    endglobals

    private function LaunchExplodeMissile takes nothing returns nothing
        local unit caster = enumCaster
        local unit target = GetEnumUnit()
        local integer level = enumLevel
        local trigger t = LaunchMissileDummyById(caster, target, 'h0DF', "YJI", 600, false, true)
        local integer h = GetHandleId(t)
        call SaveReal(HY, h, HY_KEY_MISSILE_DAMAGE, (level * 125 + 25) * 1.)
        set caster = null
        set target = null
        set t = null
    endfunction

    private function ExplodeArea takes unit caster, unit host, integer level returns nothing
        local group g = AllocationGroup(365)
        set TempUnit = caster
        set enumCaster = caster
        set enumLevel = level
        call GroupEnumUnitsInArea(g, GetUnitX(host), GetUnitY(host), 700, Condition(function DKX))
        call ForGroup(g, function LaunchExplodeMissile)
        call DeallocateGroup(g)
        set g = null
    endfunction

    // caster = 施法者，host = 宿主目标，dummy = 噬魂鬼控制马甲
    private function OnEvent takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit host = LoadUnitHandle(HY, h, HY_KEY_HOST)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local player casterPlayer = GetOwningPlayer(caster)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call UnitShareVision(host, casterPlayer, false)
            call DestroyEffect(AddSpecialEffect("Objects\\Spawnmodels\\Human\\HumanLargeDeathExplode\\HumanLargeDeathExplode.mdl", GetUnitX(host), GetUnitY(host)))
            call SetUnitPosition(caster, GetUnitX(host), GetUnitY(host))
            call ShowUnit(caster, true)
            call SetUnitPathing(caster, true)
            call EXPauseUnit(caster, false)
            call ClearSelectionForPlayer(casterPlayer)
            call SelectUnitForPlayerSingle(caster, casterPlayer)
            call SetUnitInvulnerable(caster, false)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT_BASE))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT_MARK))
            call RemoveUnit(dummy)
            call UnitRemoveAbility(caster, 'A3L7')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call ExplodeArea(caster, host, level)
            call SaveInteger(HY, GetHandleId(caster), HY_KEY_INFEST_STATE, 2)
        elseif IsUnitType(host, UNIT_TYPE_HERO) and IsUnitEnemy(host, casterPlayer) then
            call UnitShareVision(host, casterPlayer, false)
            call DestroyEffect(AddSpecialEffect("Objects\\Spawnmodels\\Human\\HumanLargeDeathExplode\\HumanLargeDeathExplode.mdl", GetUnitX(host), GetUnitY(host)))
            call SetUnitPosition(caster, GetUnitX(host), GetUnitY(host))
            call ShowUnit(caster, true)
            call EXPauseUnit(caster, false)
            call UnitRemoveAbility(caster, 'A3L7')
            call SetUnitPathing(caster, true)
            call ClearSelectionForPlayer(casterPlayer)
            call SelectUnitForPlayerSingle(caster, casterPlayer)
            call SetUnitInvulnerable(caster, false)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT_BASE))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT_MARK))
            call RemoveUnit(dummy)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call ExplodeArea(caster, host, level)
            call SaveInteger(HY, GetHandleId(caster), HY_KEY_INFEST_STATE, 2)
        elseif GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT or (GetTriggerEventId() == EVENT_UNIT_ISSUED_ORDER and GetIssuedOrderId() == 852129) then
            if GetSpellAbilityId() == 'A0SX' or GetSpellAbilityId() == 'A459' or GetTriggerEventId() == EVENT_UNIT_ISSUED_ORDER then
                call DestroyEffect(AddSpecialEffect("Objects\\Spawnmodels\\Human\\HumanLargeDeathExplode\\HumanLargeDeathExplode.mdl", GetUnitX(host), GetUnitY(host)))
                if IsUnitEnemy(host, casterPlayer) then
                    call SetWidgetLife(caster, GetWidgetLife(caster) + GetWidgetLife(host))
                endif
                call UnitShareVision(host, casterPlayer, false)
                call SetUnitPosition(caster, GetUnitX(host), GetUnitY(host))
                call ShowUnit(caster, true)
                call EXPauseUnit(caster, false)
                call UnitRemoveAbility(caster, 'A3L7')
                call SetUnitPathing(caster, true)
                call SetUnitAnimation(caster, "Stand Victory")
                call BAX(caster, 1.5)
                call ClearSelectionForPlayer(casterPlayer)
                call SelectUnitForPlayerSingle(caster, casterPlayer)
                call SetUnitInvulnerable(caster, false)
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT_BASE))
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT_MARK))
                call RemoveUnit(dummy)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
                call ExplodeArea(caster, host, level)
                if IsUnitType(host, UNIT_TYPE_HERO) == false then
                    if IsUnitType(host, UNIT_TYPE_SUMMONED) == false then
                        call UnitRemoveBuffs(host, true, true)
                    endif
                    call UnitDamageTargetEx(caster, host, 1, 100000)
                    call UnitDamageTargetEx(caster, host, 2, 100000)
                    call UnitDamageTargetEx(caster, host, 3, 100000)
                endif
                call SaveInteger(HY, GetHandleId(caster), HY_KEY_INFEST_STATE, 2)
            elseif GetSpellAbilityId() == 'A44H' then
                call SetUnitOwner(host, casterPlayer, false)
                call I8X(host)
                if LoadBoolean(HY, h, HY_KEY_CONTROLLED) == false then
                    call SaveBoolean(HY, h, HY_KEY_CONTROLLED, true)
                    call TriggerRegisterUnitEvent(t, host, EVENT_UNIT_SPELL_EFFECT)
                    if GetUnitTypeId(host) == 'ncnk' or GetUnitTypeId(host) == 'nowe' then
                        call UnitAddPermanentAbility(host, 'A459')
                    else
                        call UnitAddPermanentAbility(host, 'A0SX')
                    endif
                endif
                call SetUnitMoveSpeed(host, GetUnitMoveSpeed(caster))
                call ClearSelectionForPlayer(casterPlayer)
                call SelectUnitAddForPlayer(host, casterPlayer)
            endif
        elseif GetTriggerEventId() == EVENT_PLAYER_UNIT_SELECTED and GetTriggerUnit() == host and GetOwningPlayer(host) != casterPlayer then
            call ClearSelectionForPlayer(casterPlayer)
            call SelectUnitAddForPlayer(dummy, casterPlayer)
        else
            if GetOwningPlayer(host) == casterPlayer then
                call SetUnitMoveSpeed(host, GetUnitMoveSpeed(caster))
            endif
            call SetUnitPosition(caster, GetUnitX(host), GetUnitY(host))
        endif
        set t = null
        set host = null
        set caster = null
        set dummy = null
        return false
    endfunction

    function InfestOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit host = GetSpellTargetUnit()
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e010', 7260, -7732, 0)
        local string enterSfx = "Objects\\Spawnmodels\\Naga\\NagaBlood\\NagaBloodWindserpent.mdl"
        local string baseSfx = "Abilities\\Spells\\Human\\ManaFlare\\ManaFlareBase.mdl"
        local string markSfx = "Abilities\\Spells\\Other\\Aneu\\AneuTarget.mdl"
        if IsPlayerEnemy(LocalPlayer, GetOwningPlayer(caster)) and IsPlayerObserverEx(LocalPlayer) == false then
            set enterSfx = ""
            set baseSfx = ""
            set markSfx = ""
        endif
        call UnitDispelBuffs(caster, false)
        if IsUnitType(caster, UNIT_TYPE_SUMMONED) == false then
            call UnitRemoveBuffs(caster, true, true)
        endif
        call SetUnitInvulnerable(dummy, true)
        call UnitAddPermanentAbility(dummy, 'A0SX')
        if IsUnitType(host, UNIT_TYPE_HERO) == false and GetOwningPlayer(host) != GetOwningPlayer(caster) then
            call UnitAddPermanentAbility(dummy, 'A44H')
            call TriggerRegisterUnitEvent(t, host, EVENT_UNIT_ISSUED_ORDER)
        endif
        call ClearSelectionForPlayer(GetOwningPlayer(caster))
        if GetOwningPlayer(host) == GetOwningPlayer(caster) then
            if GetUnitTypeId(host) == 'ncnk' or GetUnitTypeId(host) == 'nowe' then
                call UnitAddPermanentAbility(host, 'A459')
            else
                call UnitAddPermanentAbility(host, 'A0SX')
            endif
            call TriggerRegisterUnitEvent(t, host, EVENT_UNIT_SPELL_EFFECT)
            call SelectUnitForPlayerSingle(host, GetOwningPlayer(caster))
        else
            call SelectUnitForPlayerSingle(dummy, GetOwningPlayer(caster))
        endif
        call UnitShareVision(host, GetOwningPlayer(caster), true)
        call SetUnitInvulnerable(caster, true)
        call ShowUnit(caster, false)
        call EXPauseUnit(caster, true)
        call UnitAddPermanentAbility(caster, 'A3L7')
        call SetUnitPathing(caster, false)
        call DestroyEffect(AddSpecialEffectTarget(enterSfx, host, "overhead"))
        call SaveUnitHandle(HY, h, HY_KEY_HOST, host)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        call SaveEffectHandle(HY, h, HY_KEY_EFFECT_BASE, AddSpecialEffectTarget(baseSfx, host, "overhead"))
        call SaveEffectHandle(HY, h, HY_KEY_EFFECT_MARK, AddSpecialEffectTarget(markSfx, host, "overhead"))
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, 'A0SW'))
        call TriggerRegisterDeathEvent(t, caster)
        call TriggerRegisterDeathEvent(t, host)
        call TriggerRegisterPlayerUnitEvent(t, GetOwningPlayer(caster), EVENT_PLAYER_UNIT_SELECTED, null)
        call TriggerRegisterUnitEvent(t, dummy, EVENT_UNIT_SPELL_EFFECT)
        call TriggerRegisterTimerEvent(t, .2, true)
        call TriggerAddCondition(t, Condition(function OnEvent))
        call SaveInteger(HY, GetHandleId(caster), HY_KEY_INFEST_STATE, 1)
        set t = null
        set caster = null
        set host = null
        set dummy = null
    endfunction

    // 感染目标条件
    private function IsInvalidTarget takes unit target returns boolean
        return (IsUnitEnemy(target, GetOwningPlayer(GetTriggerUnit())) and (IsUnitType(target, UNIT_TYPE_HERO) or IsUnitIllusion(target) or target == Roshan or IsUnitSpiritBear(target))) or IsUnitCourier(target)
    endfunction

    function InfestOnSpellCast takes nothing returns nothing
        if IsInvalidTarget(GetSpellTargetUnit()) then
            call EXStopUnit(GetTriggerUnit())
            call InterfaceErrorForPlayer(GetOwningPlayer(GetTriggerUnit()), GetObjectName('n0LV'))
        endif
    endfunction

endscope
