scope SoulAssumption

    //***************************************************************************
    //*
    //*  灵魂超度
    //*
    //***************************************************************************
    globals
        private unit array SoulAssumptionOwners
        private boolean IsSoulAssumptionDamage = false

        private constant integer HY_KEY_OWNER = 2
        private constant integer HY_KEY_MISSILE_DAMAGE = 20
        private constant integer HY_KEY_MISSILE_CHARGES = 20
        private constant integer HY_KEY_MISSILE_REFLECTED = 20
        private constant integer HY_KEY_RECORDED_DAMAGE = 20
        private constant integer HY_KEY_DAMAGE_POOL = 443
        private constant integer HY_KEY_CHARGE_COUNT = 450
        private constant integer HY_KEY_TEXTTAG = 451
        private constant integer HY_KEY_COOLDOWN_LOCK = 2484
    endglobals

    private function UpdateSoulAssumptionTextTag takes unit owner, integer charges, integer skillLevel returns nothing
        local string green = "|c0000cc00"
        local string emptyBar = "||"
        local string sep = " "
        local string filledBar = green + "|||r"
        local string result = " "
        local texttag tt = LoadTextTagHandle(HY, GetHandleId(owner), HY_KEY_TEXTTAG)

        if charges == 0 then
            set result = " "
        elseif skillLevel == 1 then
            if charges == 1 then
                set result = filledBar + sep + emptyBar + sep + emptyBar
            elseif charges == 2 then
                set result = filledBar + sep + filledBar + sep + emptyBar
            elseif charges == 3 then
                set result = filledBar + sep + filledBar + sep + filledBar
            endif
        elseif skillLevel == 2 then
            if charges == 1 then
                set result = filledBar + sep + emptyBar + sep + emptyBar + sep + emptyBar
            elseif charges == 2 then
                set result = filledBar + sep + filledBar + sep + emptyBar + sep + emptyBar
            elseif charges == 3 then
                set result = filledBar + sep + filledBar + sep + filledBar + sep + emptyBar
            elseif charges == 4 then
                set result = filledBar + sep + filledBar + sep + filledBar + sep + filledBar
            endif
        elseif skillLevel == 3 then
            if charges == 1 then
                set result = filledBar + sep + emptyBar + sep + emptyBar + sep + emptyBar + sep + emptyBar
            elseif charges == 2 then
                set result = filledBar + sep + filledBar + sep + emptyBar + sep + emptyBar + sep + emptyBar
            elseif charges == 3 then
                set result = filledBar + sep + filledBar + sep + filledBar + sep + emptyBar + sep + emptyBar
            elseif charges == 4 then
                set result = filledBar + sep + filledBar + sep + filledBar + sep + filledBar + sep + emptyBar
            elseif charges == 5 then
                set result = filledBar + sep + filledBar + sep + filledBar + sep + filledBar + sep + filledBar
            endif
        elseif skillLevel == 4 then
            if charges == 1 then
                set result = filledBar + sep + emptyBar + sep + emptyBar + sep + emptyBar + sep + emptyBar + sep + emptyBar
            elseif charges == 2 then
                set result = filledBar + sep + filledBar + sep + emptyBar + sep + emptyBar + sep + emptyBar + sep + emptyBar
            elseif charges == 3 then
                set result = filledBar + sep + filledBar + sep + filledBar + sep + emptyBar + sep + emptyBar + sep + emptyBar
            elseif charges == 4 then
                set result = filledBar + sep + filledBar + sep + filledBar + sep + filledBar + sep + emptyBar + sep + emptyBar
            elseif charges == 5 then
                set result = filledBar + sep + filledBar + sep + filledBar + sep + filledBar + sep + filledBar + sep + emptyBar
            elseif charges == 6 then
                set result = filledBar + sep + filledBar + sep + filledBar + sep + filledBar + sep + filledBar + sep + filledBar
            endif
        endif

        call SetTextTagText(tt, result, 0.023)
        call SetTextTagPosUnit(tt, owner, 0)
        call SetTextTagVisibility(tt, GetOwningPlayer(owner) == LocalPlayer and IsUnitDeath(owner) == false)
        call SetTextTagPermanent(tt, true)

        set tt = null
    endfunction

    private function UpdateSoulAssumptionVisuals takes unit owner, integer charges returns nothing
        local integer skillLevel = GetUnitAbilityLevel(owner, 'A1NA')

        call UpdateSoulAssumptionTextTag(owner, charges, skillLevel)
        if charges == 0 or LoadInteger(HY, GetHandleId(owner), HY_KEY_COOLDOWN_LOCK) == 1 then
            call UnitRemoveAbility(owner, 'A1O7')
            call UnitRemoveAbility(owner, 'A1O8')
            call UnitRemoveAbility(owner, 'A1O9')
            call UnitAddPermanentAbility(owner, 'A1O1')
            call UnitRemoveAbility(owner, 'A1O2')
            call UnitRemoveAbility(owner, 'A1NZ')
            call UnitRemoveAbility(owner, 'A1N9')
            call UnitRemoveAbility(owner, 'A1NY')
            call UnitRemoveAbility(owner, 'A1O0')
            call UnitRemoveAbility(owner, 'A1O3')
            call UnitRemoveAbility(owner, 'A0LR')
            call UnitRemoveAbility(owner, 'A0YP')
            call UnitRemoveAbility(owner, 'A0OG')
            call UnitRemoveAbility(owner, 'A0YO')
            call UnitRemoveAbility(owner, 'A0NF')
            call UnitRemoveAbility(owner, 'A0MD')
        elseif charges == 1 then
            call UnitRemoveAbility(owner, 'A1O7')
            call UnitRemoveAbility(owner, 'A1O8')
            call UnitRemoveAbility(owner, 'A1O9')
            call UnitRemoveAbility(owner, 'A1O1')
            call UnitAddPermanentAbility(owner, 'A1O2')
            call UnitRemoveAbility(owner, 'A1NZ')
            call UnitRemoveAbility(owner, 'A1N9')
            call UnitRemoveAbility(owner, 'A1NY')
            call UnitRemoveAbility(owner, 'A1O0')
            call UnitRemoveAbility(owner, 'A1O3')
            call UnitAddPermanentAbility(owner, 'A0LR')
            call UnitRemoveAbility(owner, 'A0YP')
            call UnitRemoveAbility(owner, 'A0OG')
            call UnitRemoveAbility(owner, 'A0YO')
            call UnitRemoveAbility(owner, 'A0NF')
            call UnitRemoveAbility(owner, 'A0MD')
        elseif charges == 2 then
            call UnitRemoveAbility(owner, 'A1O7')
            call UnitRemoveAbility(owner, 'A1O8')
            call UnitRemoveAbility(owner, 'A1O9')
            call UnitRemoveAbility(owner, 'A1O1')
            call UnitRemoveAbility(owner, 'A1O2')
            call UnitAddPermanentAbility(owner, 'A1NZ')
            call UnitRemoveAbility(owner, 'A1N9')
            call UnitRemoveAbility(owner, 'A1NY')
            call UnitRemoveAbility(owner, 'A1O0')
            call UnitRemoveAbility(owner, 'A1O3')
            call UnitRemoveAbility(owner, 'A0LR')
            call UnitAddPermanentAbility(owner, 'A0YP')
            call UnitRemoveAbility(owner, 'A0OG')
            call UnitRemoveAbility(owner, 'A0YO')
            call UnitRemoveAbility(owner, 'A0NF')
            call UnitRemoveAbility(owner, 'A0MD')
        elseif charges == 3 then
            call UnitRemoveAbility(owner, 'A1O7')
            call UnitRemoveAbility(owner, 'A1O8')
            call UnitRemoveAbility(owner, 'A1O9')
            call UnitRemoveAbility(owner, 'A0LR')
            call UnitRemoveAbility(owner, 'A0YP')
            call UnitAddPermanentAbility(owner, 'A0OG')
            call UnitRemoveAbility(owner, 'A0YO')
            call UnitRemoveAbility(owner, 'A0NF')
            call UnitRemoveAbility(owner, 'A0MD')
            call UnitRemoveAbility(owner, 'A1O1')
            call UnitRemoveAbility(owner, 'A1O2')
            call UnitRemoveAbility(owner, 'A1NZ')
            call UnitRemoveAbility(owner, 'A1N9')
            call UnitRemoveAbility(owner, 'A1NY')
            call UnitRemoveAbility(owner, 'A1O0')
            call UnitRemoveAbility(owner, 'A1O3')
            if skillLevel == 1 then
                call UnitAddPermanentAbility(owner, 'A1O7')
            else
                call UnitAddPermanentAbility(owner, 'A1N9')
            endif
        elseif charges == 4 then
            call UnitRemoveAbility(owner, 'A1O7')
            call UnitRemoveAbility(owner, 'A1O8')
            call UnitRemoveAbility(owner, 'A1O9')
            call UnitRemoveAbility(owner, 'A0LR')
            call UnitRemoveAbility(owner, 'A0YP')
            call UnitRemoveAbility(owner, 'A0OG')
            call UnitAddPermanentAbility(owner, 'A0YO')
            call UnitRemoveAbility(owner, 'A0NF')
            call UnitRemoveAbility(owner, 'A0MD')
            call UnitRemoveAbility(owner, 'A1O1')
            call UnitRemoveAbility(owner, 'A1O2')
            call UnitRemoveAbility(owner, 'A1NZ')
            call UnitRemoveAbility(owner, 'A1N9')
            call UnitRemoveAbility(owner, 'A1NY')
            call UnitRemoveAbility(owner, 'A1O0')
            call UnitRemoveAbility(owner, 'A1O3')
            if skillLevel == 2 then
                call UnitAddPermanentAbility(owner, 'A1O8')
            else
                call UnitAddPermanentAbility(owner, 'A1NY')
            endif
        elseif charges == 5 then
            call UnitRemoveAbility(owner, 'A1O7')
            call UnitRemoveAbility(owner, 'A1O8')
            call UnitRemoveAbility(owner, 'A1O9')
            call UnitRemoveAbility(owner, 'A1O1')
            call UnitRemoveAbility(owner, 'A1O2')
            call UnitRemoveAbility(owner, 'A1NZ')
            call UnitRemoveAbility(owner, 'A1N9')
            call UnitRemoveAbility(owner, 'A1NY')
            call UnitAddPermanentAbility(owner, 'A1O0')
            call UnitRemoveAbility(owner, 'A1O3')
            call UnitRemoveAbility(owner, 'A0LR')
            call UnitRemoveAbility(owner, 'A0YP')
            call UnitRemoveAbility(owner, 'A0OG')
            call UnitRemoveAbility(owner, 'A0YO')
            call UnitAddPermanentAbility(owner, 'A0NF')
            call UnitRemoveAbility(owner, 'A0MD')
            call UnitRemoveAbility(owner, 'A1O1')
            call UnitRemoveAbility(owner, 'A1O2')
            call UnitRemoveAbility(owner, 'A1NZ')
            call UnitRemoveAbility(owner, 'A1N9')
            call UnitRemoveAbility(owner, 'A1NY')
            call UnitRemoveAbility(owner, 'A1O0')
            call UnitRemoveAbility(owner, 'A1O3')
            if skillLevel == 3 then
                call UnitAddPermanentAbility(owner, 'A1O9')
            else
                call UnitAddPermanentAbility(owner, 'A1O0')
            endif
        elseif charges == 6 then
            call UnitRemoveAbility(owner, 'A1O7')
            call UnitRemoveAbility(owner, 'A1O8')
            call UnitRemoveAbility(owner, 'A1O9')
            call UnitRemoveAbility(owner, 'A1O1')
            call UnitRemoveAbility(owner, 'A1O2')
            call UnitRemoveAbility(owner, 'A1NZ')
            call UnitRemoveAbility(owner, 'A1N9')
            call UnitRemoveAbility(owner, 'A1NY')
            call UnitRemoveAbility(owner, 'A1O0')
            call UnitAddPermanentAbility(owner, 'A1O3')
            call UnitRemoveAbility(owner, 'A0LR')
            call UnitRemoveAbility(owner, 'A0YP')
            call UnitRemoveAbility(owner, 'A0OG')
            call UnitRemoveAbility(owner, 'A0YO')
            call UnitRemoveAbility(owner, 'A0NF')
            call UnitAddPermanentAbility(owner, 'A0MD')
        endif

        if GetUnitAbilityLevel(owner, 'A1NA') + 2 == charges then
            call UnitAddPermanentAbility(owner, 'A1NJ')
        else
            call UnitRemoveAbility(owner, 'A1NJ')
        endif
    endfunction

    private function RecalcSoulAssumptionCharges takes unit owner, real totalDamage returns nothing
        local integer charges = 0
        local real threshold = 110

        if totalDamage >= threshold * 6 then
            set charges = 6
        elseif totalDamage >= threshold * 5 then
            set charges = 5
        elseif totalDamage >= threshold * 4 then
            set charges = 4
        elseif totalDamage >= threshold * 3 then
            set charges = 3
        elseif totalDamage >= threshold * 2 then
            set charges = 2
        elseif totalDamage >= threshold * 1 then
            set charges = 1
        endif

        set charges = IMinBJ(charges, 2 + GetUnitAbilityLevel(owner, 'A1NA'))
        call SaveInteger(HY, GetHandleId(owner), HY_KEY_CHARGE_COUNT, charges)
        call UpdateSoulAssumptionVisuals(owner, charges)
    endfunction

    private function SoulAssumptionOnVisualTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local integer skillLevel = GetUnitAbilityLevel(owner, 'A1NA')

        call UpdateSoulAssumptionTextTag(owner, LoadInteger(HY, GetHandleId(owner), HY_KEY_CHARGE_COUNT), skillLevel)
        call RecalcSoulAssumptionCharges(owner, LoadReal(HY, GetHandleId(owner), HY_KEY_DAMAGE_POOL))

        set t = null
        set owner = null
        return false
    endfunction

    function SoulAssumptionOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local integer ownerHandle = GetHandleId(owner)
        local texttag tt = CreateTextTag()
        local trigger t = CreateTrigger()

        call TriggerRegisterTimerEvent(t, 0.05, true)
        call TriggerAddCondition(t, Condition(function SoulAssumptionOnVisualTick))
        call SaveUnitHandle(HY, GetHandleId(t), HY_KEY_OWNER, owner)

        call SetTextTagText(tt, " ", 0.023)
        call SetTextTagPosUnit(tt, owner, 0)
        call SetTextTagVisibility(tt, GetOwningPlayer(owner) == LocalPlayer)
        call SetTextTagPermanent(tt, true)
        call SaveTextTagHandle(HY, ownerHandle, HY_KEY_TEXTTAG, tt)
        set SoulAssumptionOwners[GetPlayerId(GetOwningPlayer(owner))] = owner
        call SaveReal(HY, ownerHandle, HY_KEY_DAMAGE_POOL, 0 * 1.)
        call RecalcSoulAssumptionCharges(owner, 0)

        set owner = null
        set t = null
        set tt = null
    endfunction

    private function SoulAssumptionDamageDecayOnEvent takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local real recordedDamage = LoadReal(HY, h, HY_KEY_RECORDED_DAMAGE)

        if GetTriggerEventId() != EVENT_UNIT_SPELL_EFFECT or (GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT and GetSpellAbilityId() == 'A1NA') then
            if GetTriggerEventId() != EVENT_UNIT_SPELL_EFFECT then
                call SaveReal(HY, GetHandleId(owner), HY_KEY_DAMAGE_POOL, (LoadReal(HY, GetHandleId(owner), HY_KEY_DAMAGE_POOL) - recordedDamage) * 1.)
            endif
            call RecalcSoulAssumptionCharges(owner, LoadReal(HY, GetHandleId(owner), HY_KEY_DAMAGE_POOL))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set t = null
        set owner = null
        return false
    endfunction

    private function RecordSoulAssumptionDamage takes unit owner returns nothing
        local real poolDamage = LoadReal(HY, GetHandleId(owner), HY_KEY_DAMAGE_POOL)
        local trigger t = null
        local integer h

        if IsDamageValidForProcessing(DEDamage) and (IsPlayerValid(Player(DamagedEventSourcePlayerId)) or DESource == Roshan) then
            set poolDamage = poolDamage + DEDamage
            call SaveReal(HY, GetHandleId(owner), HY_KEY_DAMAGE_POOL, poolDamage * 1.)
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call SaveUnitHandle(HY, h, HY_KEY_OWNER, owner)
            call SaveReal(HY, h, HY_KEY_RECORDED_DAMAGE, DEDamage * 1.)
            call TriggerRegisterTimerEvent(t, 6, false)
            call TriggerRegisterDeathEvent(t, owner)
            call TriggerRegisterUnitEvent(t, owner, EVENT_UNIT_SPELL_EFFECT)
            call TriggerAddCondition(t, Condition(function SoulAssumptionDamageDecayOnEvent))
            call RecalcSoulAssumptionCharges(owner, poolDamage)
        endif

        set t = null
    endfunction

    // 由 DamageSystem.j 伤害事件钩子调用
    function SoulAssumptionDamagedEvent takes nothing returns nothing
        local integer i = 1
        if IsSoulAssumptionDamage or not IsUnitType(DETarget, UNIT_TYPE_HERO) then
            return
        endif
        loop
            if SoulAssumptionOwners[i] != null and IsUnitInRange(SoulAssumptionOwners[i], DETarget, 1400) then
                call RecordSoulAssumptionDamage(SoulAssumptionOwners[i])
            endif
            exitwhen i == 12
            set i = i + 1
        endloop
    endfunction

    function SoulAssumptionMissileOnHit takes nothing returns nothing
        local integer h = GetHandleId(GetTriggeringTrigger())
        local unit caster = TempUnit
        local unit target = MissileHitTargetUnit
        local real damage = LoadReal(HY, h, HY_KEY_MISSILE_DAMAGE)

        set IsSoulAssumptionDamage = true
        call UnitDamageTargetEx(caster, target, 1, damage)
        set IsSoulAssumptionDamage = false

        // 共享莲花球法术反弹（OtherHashTable2 'A3E9'）
        if LoadBoolean(HY, h, HY_KEY_MISSILE_REFLECTED) == false and GetUnitAbilityLevel(target, 'A3E9') == 1 and IsUnitMagicImmune(caster) == false then
            call SaveUnitHandle(OtherHashTable2, 'A3E9', 0, target)
            call SaveUnitHandle(OtherHashTable2, 'A3E9', 1, caster)
            call SaveInteger(OtherHashTable2, 'A3E9', 0, LoadInteger(HY, h, HY_KEY_MISSILE_CHARGES))
            call ExecuteFunc("SoulAssumptionOnReflect")
        endif

        call FlushChildHashtable(HY, h)
        set caster = null
        set target = null
    endfunction

    private function SoulAssumptionRefreshAfterCast takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_OWNER)

        call RecalcSoulAssumptionCharges(caster, LoadReal(HY, GetHandleId(caster), HY_KEY_DAMAGE_POOL))
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)

        set t = null
        set caster = null
        return false
    endfunction

    private function LaunchSoulAssumption takes unit caster, unit target, integer charges, boolean isReflected returns nothing
        local trigger t = LaunchMissileDummyById(caster, target, 'h0BE', "SoulAssumptionMissileOnHit", 1000, false, true)
        local integer h = GetHandleId(t)

        call SaveReal(HY, h, HY_KEY_MISSILE_DAMAGE, (20 + charges * 65) * 1.)
        call SaveInteger(HY, h, HY_KEY_MISSILE_CHARGES, charges)
        call SaveBoolean(HY, h, HY_KEY_MISSILE_REFLECTED, isReflected)
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\AntiMagicShell\\AntiMagicShell.mdl", caster, "chest"))
        call SaveReal(HY, GetHandleId(caster), HY_KEY_DAMAGE_POOL, 0 * 1.)
        call RecalcSoulAssumptionCharges(caster, 0)
        call StartTimedUnitFlag(caster, HY_KEY_COOLDOWN_LOCK, 4)

        set t = CreateTrigger()
        set h = GetHandleId(t)
        call TriggerAddCondition(t, Condition(function SoulAssumptionRefreshAfterCast))
        call TriggerRegisterTimerEvent(t, 4, false)
        call SaveUnitHandle(HY, h, HY_KEY_OWNER, caster)

        set t = null
    endfunction

    function SoulAssumptionOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call LaunchSoulAssumption(GetTriggerUnit(), GetSpellTargetUnit(), LoadInteger(HY, GetHandleId(GetTriggerUnit()), HY_KEY_CHARGE_COUNT), false)
        endif
    endfunction

    function SoulAssumptionOnReflect takes nothing returns nothing
        local unit caster = LoadUnitHandle(OtherHashTable2, 'A3E9', 0)
        local unit target = LoadUnitHandle(OtherHashTable2, 'A3E9', 1)
        local integer charges = LoadInteger(OtherHashTable2, 'A3E9', 0)

        call PlayLotusReflectEffect(caster)
        if UnitHasSpellShield(target) == false then
            call LaunchSoulAssumption(caster, target, charges, true)
        endif

        set caster = null
        set target = null
        call FlushChildHashtable(OtherHashTable2, 'A3E9')
    endfunction

endscope
