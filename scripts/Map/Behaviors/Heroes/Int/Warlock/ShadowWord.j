scope ShadowWord

    globals
        private constant integer SHADOW_WORD_ALLY_ABILITY_ID = 'A0P0'
        private constant integer SHADOW_WORD_ALLY_BUFF_ID = 'B073'
        private constant integer SHADOW_WORD_ENEMY_ABILITY_ID = 'A17K'
        private constant integer SHADOW_WORD_ENEMY_BUFF_ID = 'B0AP'

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_MAX_TICKS = 1
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
    endglobals

    private function OnEnemyDamageTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)

        if GetTriggerEvalCount(t) > LoadInteger(HY, h, HY_KEY_MAX_TICKS) or GetTriggerEventId() == EVENT_WIDGET_DEATH or GetUnitAbilityLevel(target, SHADOW_WORD_ENEMY_ABILITY_ID) == 0 then
            call UnitRemoveAbility(target, SHADOW_WORD_ENEMY_ABILITY_ID)
            call UnitRemoveAbility(target, SHADOW_WORD_ENEMY_BUFF_ID)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            call UnitDamageTargetEx(caster, target, 1, level * 10 + 10)
        endif

        set caster = null
        set target = null
        set t = null
        return false
    endfunction

    private function OnAllyHealTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)

        if GetTriggerEvalCount(t) > LoadInteger(HY, h, HY_KEY_MAX_TICKS) or GetTriggerEventId() == EVENT_WIDGET_DEATH or GetUnitAbilityLevel(target, SHADOW_WORD_ALLY_ABILITY_ID) == 0 then
            call UnitRemoveAbility(target, SHADOW_WORD_ALLY_ABILITY_ID)
            call UnitRemoveAbility(target, SHADOW_WORD_ALLY_BUFF_ID)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            call SetWidgetLife(target, GetWidgetLife(target) + level * 10 + 10)
        endif

        set caster = null
        set target = null
        set t = null
        return false
    endfunction

    function ShadowWordOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)

        call TriggerRegisterTimerEvent(t, 1, true)
        call TriggerRegisterDeathEvent(t, target)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call SaveInteger(HY, h, HY_KEY_MAX_TICKS, 11)
        if IsUnitAlly(target, GetOwningPlayer(caster)) then
            call TriggerAddCondition(t, Condition(function OnAllyHealTick))
            call UnitAddPermanentAbility(target, SHADOW_WORD_ALLY_ABILITY_ID)
        elseif not UnitHasSpellShield(target) then
            call TriggerAddCondition(t, Condition(function OnEnemyDamageTick))
            call UnitAddPermanentAbility(target, SHADOW_WORD_ENEMY_ABILITY_ID)
        endif

        set caster = null
        set target = null
        set t = null
    endfunction

    function ShadowWordOnSpellCast takes nothing returns nothing
        if IsUnitEnemy(GetSpellTargetUnit(), GetOwningPlayer(GetTriggerUnit())) and IsUnitMagicImmune(GetSpellTargetUnit()) then
            call EXStopUnit(GetTriggerUnit())
            call InterfaceErrorForPlayer(GetOwningPlayer(GetTriggerUnit()), "无法作用于魔免的敌人")
        endif
    endfunction

    function ShadowWordOnHeroInit takes nothing returns nothing
        call AddAbilityIDToPreloadQueue(SHADOW_WORD_ALLY_ABILITY_ID)
        call AddAbilityIDToPreloadQueue(SHADOW_WORD_ENEMY_ABILITY_ID)
    endfunction

endscope
