scope PrecisionAura

    //***************************************************************************
    //*
    //*  强击光环
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_TRUE_SHOT = GetHeroSKillIndexBySlot(HERO_INDEX_DROW_RANGER, 3)

        private constant integer PRECISION_AURA_ABILITY_ID = 'A2O2'
        private constant integer PRECISION_AURA_BUFF_ABIL_ID = 'C006'
        private constant integer PRECISION_AURA_BUFF_ID = 'D006'

        private constant integer HY_KEY_OWNER = 0
        private constant integer HY_KEY_STOLEN_FLAG = 10
        private constant integer HY_KEY_OWNER_PLAYER = 10
        private constant integer HY_KEY_TIMER_HANDLE = 'TSHT'
        private constant integer HY_KEY_BONUS_DAMAGE = 344691
        private constant integer HY_KEY_ACTIVE_CREEP_BUFF = 344692

        private group auraEnumGroup = CreateGroup()
        private unit enumOwner = null
        private player enumOwnerPlayer = null
        private integer enumBonusDamage = 0
        private boolean enumAuraActive = false
    endglobals

    private function OnEnumUpdateAllyBonus takes nothing returns boolean
        local unit target = GetFilterUnit()
        local integer prevBonus = 0
        local integer uh = GetHandleId(target)
        local boolean hasBonus = false

        if IsUnitAlly(target, enumOwnerPlayer) and not IsUnitWard(target) and UnitAlive(target) then
            if LoadBoolean(HY, uh, HY_KEY_BONUS_DAMAGE) then
                set prevBonus = LoadInteger(HY, uh, HY_KEY_BONUS_DAMAGE)
                set hasBonus = true
            endif

            if IsUnitIdType(GetUnitTypeId(target), UNIT_TYPE_HERO) then
                if IsUnitType(target, UNIT_TYPE_RANGED_ATTACKER) == IsUnitType(enumOwner, UNIT_TYPE_RANGED_ATTACKER) and IsUnitType(target, UNIT_TYPE_MELEE_ATTACKER) == IsUnitType(enumOwner, UNIT_TYPE_MELEE_ATTACKER) then
                    if hasBonus or GetUnitAbilityLevel(target, PRECISION_AURA_BUFF_ID) > 0 then
                        if enumAuraActive then
                            if prevBonus != enumBonusDamage then
                                call UnitSubStateBonus(target, prevBonus, UNIT_BONUS_ATTACK_DAMAGE)
                                call SaveInteger(HY, uh, HY_KEY_BONUS_DAMAGE, enumBonusDamage)
                                call UnitAddStateBonus(target, enumBonusDamage, UNIT_BONUS_ATTACK_DAMAGE)
                            endif
                        else
                            // WHV 移除定时 Buff
                            call WHV(target, PRECISION_AURA_BUFF_ID)
                            call UnitSubStateBonus(target, prevBonus, UNIT_BONUS_ATTACK_DAMAGE)
                            call SaveInteger(HY, uh, HY_KEY_BONUS_DAMAGE, 0)
                            call SaveBoolean(HY, uh, HY_KEY_BONUS_DAMAGE, false)
                        endif
                    else
                        if enumAuraActive then
                            call SaveInteger(HY, uh, HY_KEY_BONUS_DAMAGE, enumBonusDamage)
                            call SaveBoolean(HY, uh, HY_KEY_BONUS_DAMAGE, true)
                            call UnitAddStateBonus(target, enumBonusDamage, UNIT_BONUS_ATTACK_DAMAGE)
                            call UnitAddAbilityLevel1ToTimed(target, PRECISION_AURA_BUFF_ABIL_ID, PRECISION_AURA_BUFF_ID, -1)
                        endif
                    endif
                else
                    if hasBonus then
                        call UnitSubStateBonus(target, prevBonus, UNIT_BONUS_ATTACK_DAMAGE)
                        call SaveInteger(HY, uh, HY_KEY_BONUS_DAMAGE, 0)
                        call SaveBoolean(HY, uh, HY_KEY_BONUS_DAMAGE, false)
                        call WHV(target, PRECISION_AURA_BUFF_ID)
                    endif
                endif
            else
                if IsUnitType(target, UNIT_TYPE_RANGED_ATTACKER) and not IsUnitType(target, UNIT_TYPE_STRUCTURE) then
                    if hasBonus then
                        if enumAuraActive and LoadInteger(HY, GetHandleId(enumOwner), HY_KEY_ACTIVE_CREEP_BUFF) == 1 then
                            if prevBonus != enumBonusDamage then
                                call SaveInteger(HY, uh, HY_KEY_BONUS_DAMAGE, enumBonusDamage)
                                call UnitSubStateBonus(target, prevBonus, UNIT_BONUS_ATTACK_DAMAGE)
                                call UnitAddStateBonus(target, enumBonusDamage, UNIT_BONUS_ATTACK_DAMAGE)
                            endif
                        else
                            call WHV(target, PRECISION_AURA_BUFF_ID)
                            call UnitSubStateBonus(target, prevBonus, UNIT_BONUS_ATTACK_DAMAGE)
                            call SaveInteger(HY, uh, HY_KEY_BONUS_DAMAGE, 0)
                            call SaveBoolean(HY, uh, HY_KEY_BONUS_DAMAGE, false)
                        endif
                    else
                        if enumAuraActive and LoadInteger(HY, GetHandleId(enumOwner), HY_KEY_ACTIVE_CREEP_BUFF) == 1 then
                            call SaveInteger(HY, uh, HY_KEY_BONUS_DAMAGE, enumBonusDamage)
                            call SaveBoolean(HY, uh, HY_KEY_BONUS_DAMAGE, true)
                            call UnitAddStateBonus(target, enumBonusDamage, UNIT_BONUS_ATTACK_DAMAGE)
                            call UnitAddAbilityLevel1ToTimed(target, PRECISION_AURA_BUFF_ABIL_ID, PRECISION_AURA_BUFF_ID, -1)
                        endif
                    endif
                endif
            endif
        endif

        set target = null
        return false
    endfunction

    private function OnAuraTick takes nothing returns nothing
        local timer expired = GetExpiredTimer()
        local integer h = GetHandleId(expired)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local integer level = GetUnitAbilityLevel(owner, PRECISION_AURA_ABILITY_ID)
        local real maxAttr = GetHeroMaxAttributeValue(owner) * 1.
        local integer bonusDamage = R2I((12 + 6 * level) * maxAttr / 100.)
        // 704 为拉比克当前窃取技能 ID 槽位；失去窃取时需卸载光环计时器
        local boolean lostStolen = LoadBoolean(HY, h, HY_KEY_STOLEN_FLAG) and LoadInteger(HY, GetHandleId(owner), 704) != PRECISION_AURA_ABILITY_ID
        local player prevPlayer = LoadPlayerHandle(HY, h, HY_KEY_OWNER_PLAYER)
        local boolean ownerChanged

        set enumOwner = owner
        set enumOwnerPlayer = GetOwningPlayer(owner)
        set enumBonusDamage = bonusDamage
        set enumAuraActive = true
        set ownerChanged = prevPlayer != enumOwnerPlayer

        if IsUnitDeath(owner) or owner == null or GetUnitTypeId(owner) < 1 or lostStolen or ownerChanged or IsUnitBroken(owner) then
            set enumBonusDamage = 0
            set enumAuraActive = false
        endif
        if ownerChanged then
            set enumOwnerPlayer = prevPlayer
        endif

        call GroupEnumUnitsInRange(auraEnumGroup, 0, 0, 12000, Condition(function OnEnumUpdateAllyBonus))

        if ownerChanged then
            call SavePlayerHandle(HY, h, HY_KEY_OWNER_PLAYER, GetOwningPlayer(owner))
        endif
        if lostStolen then
            call RemoveSavedHandle(HY, GetHandleId(owner), HY_KEY_TIMER_HANDLE)
            call FlushChildHashtable(HY, h)
            call PauseTimer(expired)
            call DestroyTimer(expired)
        endif

        set expired = null
        set owner = null
        set prevPlayer = null
    endfunction

    private function StartAuraTimer takes unit owner returns nothing
        local timer tm = null
        local integer h
        local integer uh = GetHandleId(owner)

        if not HaveSavedHandle(HY, uh, HY_KEY_TIMER_HANDLE) then
            set tm = CreateTimer()
            set h = GetHandleId(tm)
            call TimerStart(tm, .5, true, function OnAuraTick)
            call SaveUnitHandle(HY, h, HY_KEY_OWNER, owner)
            call SaveTimerHandle(HY, uh, HY_KEY_TIMER_HANDLE, tm)
            call SaveBoolean(HY, h, HY_KEY_STOLEN_FLAG, LoadInteger(HY, uh, 704) == PRECISION_AURA_ABILITY_ID)
            call SavePlayerHandle(HY, h, HY_KEY_OWNER_PLAYER, GetOwningPlayer(owner))
            set tm = null
        endif
    endfunction

    // 主动开启强击光环，使全图远程非英雄友军享受 30 秒加成。
    function PrecisionAuraOnSpellEffect takes nothing returns nothing
        call StartTimedUnitFlag(GetTriggerUnit(), HY_KEY_ACTIVE_CREEP_BUFF, 30)
    endfunction

    function PrecisionAuraOnLearn takes nothing returns nothing
        call StartAuraTimer(GetTriggerUnit())
    endfunction

    // 供拉比克窃取强击光环后通过 ExecuteFunc 启动光环计时器
    function PrecisionAuraOnStealStart takes nothing returns nothing
        call StartAuraTimer(TempUnit)
    endfunction

endscope
