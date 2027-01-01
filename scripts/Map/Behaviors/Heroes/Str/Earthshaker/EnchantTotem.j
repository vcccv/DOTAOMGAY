scope EnchantTotem

    //***************************************************************************
    //*
    //*  强化图腾
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_ENCHANT_TOTEM = GetHeroSKillIndexBySlot(HERO_INDEX_EARTHSHAKER, 2)

        private constant integer ENCHANT_TOTEM_ABILITY_ID         = 'A0DL'
        private constant integer ENCHANT_TOTEM_BUFF_ID            = 'Broa'
        private constant integer ENCHANT_TOTEM_FULL_DUMMY_ID      = 'QFZX'
        private constant integer ENCHANT_TOTEM_BALANCED_DUMMY_ID  = 'QFZY'

        private constant integer HY_KEY_APPLY_CASTER = 0
        private constant integer HY_KEY_ORB_CASTER   = 2
        private constant integer HY_KEY_TIMER_OWNER  = 0
    endglobals

    // -------------------------------------------------------------------------
    // 攻击出手/命中消耗图腾增益
    // -------------------------------------------------------------------------
    private function OnRemoveBuffExpired takes nothing returns nothing
        local timer expired = GetExpiredTimer()
        local integer h     = GetHandleId(expired)

        call UnitRemoveAbility(LoadUnitHandle(HY, h, HY_KEY_TIMER_OWNER), ENCHANT_TOTEM_BUFF_ID)
        call FlushChildHashtable(HY, h)
        call DestroyTimer(expired)

        set expired = null
    endfunction

    private function ScheduleRemoveBuff takes unit attacker returns nothing
        local timer tm = CreateTimer()

        call TimerStart(tm, .15, false, function OnRemoveBuffExpired)
        call SaveUnitHandle(HY, GetHandleId(tm), HY_KEY_TIMER_OWNER, attacker)

        set tm = null
    endfunction

    function EnchantTotemOnAttackHit takes nothing returns nothing
        if GetUnitAbilityLevel(DESource, ENCHANT_TOTEM_BUFF_ID) > 0 then
            call UnitRemoveAbility(DESource, ENCHANT_TOTEM_BUFF_ID)
        endif
    endfunction

    function EnchantTotemOnAttackLaunch takes nothing returns nothing
        if GetUnitAbilityLevel(DESource, ENCHANT_TOTEM_BUFF_ID) > 0 and X4X(DESource) then
            call ScheduleRemoveBuff(DESource)
        endif
    endfunction

    function EnchantTotemOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("EnchantTotemOnAttackHit", 1)
        call RegisterUnitAttackFunc("EnchantTotemOnAttackLaunch", -2)
    endfunction

    // -------------------------------------------------------------------------
    // 法球主动施法后清除图腾增益（防止远程法球逃逸消耗）
    // -------------------------------------------------------------------------
    private function OnOrbCastRemoveBuff takes nothing returns boolean
        local trigger trig  = GetTriggeringTrigger()
        local integer h     = GetHandleId(trig)
        local unit    owner = LoadUnitHandle(HY, h, HY_KEY_ORB_CASTER)

        call UnitRemoveAbility(owner, ENCHANT_TOTEM_BUFF_ID)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)

        set trig  = null
        set owner = null
        return false
    endfunction

    private function OnOrbSpellEffect takes nothing returns boolean
        local unit    caster = GetTriggerUnit()
        local trigger trig
        local integer h

        if GetUnitAbilityLevel(caster, ENCHANT_TOTEM_BUFF_ID) > 0 then
            if IsAutocastOrb(GetSpellAbilityId()) then
                set trig = CreateTrigger()
                set h    = GetHandleId(trig)
                call TriggerRegisterTimerEvent(trig, .1, false)
                call TriggerAddCondition(trig, Condition(function OnOrbCastRemoveBuff))
                call SaveUnitHandle(HY, h, HY_KEY_ORB_CASTER, caster)
            endif
        endif

        set trig   = null
        set caster = null
        return false
    endfunction

    function EnchantTotemOnHeroInit takes nothing returns nothing
        local trigger trig = CreateTrigger()

        call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(trig, Condition(function OnOrbSpellEffect))

        set trig = null
    endfunction

    // -------------------------------------------------------------------------
    // 施放强化图腾：延迟 0.01s 由马甲施加完整版或平衡削弱版增益
    // -------------------------------------------------------------------------
    private function IsBalancedComboActive takes unit caster returns boolean
        if Mode__BalanceOff then
            return false
        endif
        if GetUnitAbilityLevel(caster, 'A0CG') > 0 and IsUnitType(caster, UNIT_TYPE_MELEE_ATTACKER) then
            return true
        endif
        return GetUnitAbilityLevel(caster, 'A1IQ') > 0 or GetUnitAbilityLevel(caster, 'A13T') > 0 or GetUnitAbilityLevel(caster, 'A1YQ') > 0 or GetUnitAbilityLevel(caster, 'A3DE') > 0 or GetUnitAbilityLevel(caster, 'A2H0') > 0 or GetUnitAbilityLevel(caster, 'QB0L') > 0 or GetUnitAbilityLevel(caster, ATTRIBUTESHIFT_AGILITY_GAIN_ABILITY_ID) > 0
    endfunction

    private function OnApplyBuff takes nothing returns boolean
        local trigger trig       = GetTriggeringTrigger()
        local integer h          = GetHandleId(trig)
        local unit    caster     = LoadUnitHandle(HY, h, HY_KEY_APPLY_CASTER)
        local unit    dummy      = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), 0)
        local integer buffAbilId = ENCHANT_TOTEM_FULL_DUMMY_ID

        call UnitRemoveAbility(caster, ENCHANT_TOTEM_BUFF_ID)
        if IsBalancedComboActive(caster) then
            set buffAbilId = ENCHANT_TOTEM_BALANCED_DUMMY_ID
        endif

        call UnitAddAbility(dummy, buffAbilId)
        call SetUnitAbilityLevel(dummy, buffAbilId, GetUnitAbilityLevel(caster, ENCHANT_TOTEM_ABILITY_ID))
        call IssueImmediateOrderById(dummy, 852164)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)

        set trig   = null
        set dummy  = null
        set caster = null
        return false
    endfunction

    function EnchantTotemOnSpellEffect takes nothing returns nothing
        local unit    caster = GetTriggerUnit()
        local trigger trig   = CreateTrigger()

        call TriggerRegisterTimerEvent(trig, .01, false)
        call TriggerAddCondition(trig, Condition(function OnApplyBuff))
        call SaveUnitHandle(HY, GetHandleId(trig), HY_KEY_APPLY_CASTER, caster)

        set trig   = null
        set caster = null
    endfunction

endscope
