
scope Tidebringer

    globals
        constant integer SKILL_INDEX_TIDEBRINGER = GetHeroSKillIndexBySlot(HERO_INDEX_KUNKKA, 2)

        private constant integer HY_KEY_OWNER = 0
        private constant integer HY_KEY_LEVEL = 1
    endglobals

    // A13T 和 A522 数据互换，重生即可管理技能 CD
    private function OnReviveRestore takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer uh = GetHandleId(owner)
        if UnitAlive(owner) then
            call UnitAddStateBonus(owner, 15 * level + 5, UNIT_BONUS_ATTACK_DAMAGE)
            call UnitAddPermanentAbility(owner, 'A147')
            call SetUnitAbilityLevel(owner, 'A146', level)
            call UnitMakeAbilityPermanent(owner, true, 'A146')

            call SaveBoolean(ExtraHT, uh, HTKEY_SKILL_TIDEBRINGER, true)
            call SaveEffectHandle(ExtraHT, uh, HTKEY_SKILL_TIDEBRINGER, AddSpecialEffectTarget("effects\\WaterHands.mdx", owner, GetHeroWeaponAttachPointName(owner)))
            call DestroyTrigger(trig)
            call FlushChildHashtable(HY, h)
        endif
        set trig = null
        set owner = null
        return false
    endfunction

    // 冷却结束后重新挂上潮汐使者增益
    private function OnCooldownExpired takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local trigger trig = null
        local unit owner = LoadUnitHandle(HY, GetHandleId(tm), HY_KEY_OWNER)
        local integer level = GetUnitAbilityLevel(owner, 'A13T')
        local integer uh = GetHandleId(owner)
        if not UnitAlive(owner) then
            set trig = CreateTrigger()
            call TriggerRegisterTimerEvent(trig, 1, true)
            call TriggerAddCondition(trig, Condition(function OnReviveRestore))
            call SaveUnitHandle(HY, GetHandleId(trig), HY_KEY_OWNER, owner)
            call SaveInteger(HY, GetHandleId(trig), HY_KEY_LEVEL, level)
            set trig = null
        else
            call UnitAddStateBonus(owner, 15 * level + 5, UNIT_BONUS_ATTACK_DAMAGE)
            call UnitAddPermanentAbility(owner, 'A147')
            call SetUnitAbilityLevel(owner, 'A146', level)
            call UnitMakeAbilityPermanent(owner, true, 'A146')
            call SaveBoolean(ExtraHT, uh, HTKEY_SKILL_TIDEBRINGER, true)
            call SaveEffectHandle(ExtraHT, uh, HTKEY_SKILL_TIDEBRINGER, AddSpecialEffectTarget("effects\\WaterHands.mdx", owner, GetHeroWeaponAttachPointName(owner)))
        endif
        call DestroyTimerAndFlushHT_P(tm)
        set tm = null
        set owner = null
    endfunction

    private function ApplyRangedCleave takes unit attacker, unit target, real attackDmg, integer level returns nothing
        local real x1 = GetUnitX(attacker)
        local real y1 = GetUnitY(attacker)
        local real range = 500 + 100 * (level / 4)
        local real angle = GetUnitFacing(attacker) * bj_DEGTORAD
        local real x2 = x1 + range * Cos(angle)
        local real y2 = y1 + range * Sin(angle)
        local real targetArmor = GetUnitState(target, UNIT_STATE_ARMOR)
        local real reduceRatio = 1
        local unit first = null
        local group g = AllocationGroup(182)
        // 逆推税前伤害
        if IsUnitDefenseTypeFort(target) then
            set attackDmg = attackDmg * 2
        endif
        if targetArmor >= 0 then
            set reduceRatio = 0.06 * targetArmor / (0.06 * targetArmor + 1)
            set reduceRatio = 1 - reduceRatio
        elseif targetArmor < 0 then
            set reduceRatio = 2 - Pow(1 - 0.06, -targetArmor)
        endif
        set attackDmg = attackDmg / reduceRatio
        if IsUnitIllusion(target) then
            set attackDmg = attackDmg / GetIllusionDamageTaken(target)
        endif
        if not Mode__RearmCombos then
            set attackDmg = attackDmg * .8
        endif
        call GroupEnumUnitsInArea(g, x2, y2, range, null)
        // 移除主目标防止造成二次伤害
        call GroupRemoveUnit(g, target)
        loop
            set first = FirstOfGroup(g)
            exitwhen first == null
            call GroupRemoveUnit(g, first)
            // 敌对、非守卫、非建筑、存活
            if IsUnitEnemy(first, GetOwningPlayer(attacker)) and not IsUnitWard(first) and not IsUnitType(first, UNIT_TYPE_STRUCTURE) and UnitAlive(first) then
                // 远程分裂与原生分裂一致，使用加强伤害，不再按副目标护甲二次减免。
                call UnitDamageTargetEx(attacker, first, 8, attackDmg)
                call DestroyEffect(AddSpecialEffectTarget("Abilities\\Weapons\\WaterElementalMissile\\WaterElementalMissile.mdl", first, "chest"))
            endif
        endloop
        call DeallocateGroup(g)
        set g = null
        set first = null
    endfunction

    private function IsAvailable takes unit attacker returns boolean
        return YDWEGetUnitAbilityState(attacker, HeroSkill_BaseId[SKILL_INDEX_TIDEBRINGER], 1) == 0
    endfunction

    private function TriggerCleave takes unit attacker, unit target, real attackDmg returns nothing
        local integer uh = GetHandleId(attacker)
        local integer level = GetUnitAbilityLevel(attacker, HeroSkill_BaseId[SKILL_INDEX_TIDEBRINGER])
        local real cooldown = 16 - 3 * level
        local integer tmId = TimerStartSingle(cooldown, function OnCooldownExpired)
        call SaveUnitHandle(HY, tmId, HY_KEY_OWNER, attacker)
        // 移除潮汐使者待命效果
        call SaveBoolean(ExtraHT, uh, HTKEY_SKILL_TIDEBRINGER, false)
        call DestroyTimerAndFlushHT_P(LoadTimerHandle(ExtraHT, uh, HTKEY_SKILL_TIDEBRINGER))
        call DestroyEffect(LoadEffectHandle(ExtraHT, uh, HTKEY_SKILL_TIDEBRINGER))
        call RemoveSavedHandle(ExtraHT, uh, HTKEY_SKILL_TIDEBRINGER)

        call UnitSubStateBonus(attacker, level * 15 + 5, UNIT_BONUS_ATTACK_DAMAGE)
        call UnitRemoveAbility(attacker, 'A147')
        call StartUnitAbilityCooldown(attacker, HeroSkill_BaseId[SKILL_INDEX_TIDEBRINGER])

        if IsUnitType(attacker, UNIT_TYPE_RANGED_ATTACKER) then
            call ApplyRangedCleave(attacker, target, attackDmg, level)
        endif
    endfunction

    // 潮汐使者攻击命中回调
    function TidebringerOnAttackHit takes nothing returns nothing
        local integer uh = GetHandleId(DESource)
        if IsAvailable(DESource) and LoadBoolean(ExtraHT, uh, HTKEY_SKILL_TIDEBRINGER) and IsUnitEnemy(DESource, GetOwningPlayer(DETarget)) and (IsUnitType(DESource, UNIT_TYPE_MELEE_ATTACKER) or not IsUnitIllusion(DETarget)) then
            call TriggerCleave(DESource, DETarget, DEDamage)
        endif
    endfunction

    function TidebringerOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("TidebringerOnAttackHit", 1)
    endfunction

    // 潮汐使者学习/升级
    function TidebringerOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local integer uh = GetHandleId(owner)
        local boolean isBroken = IsUnitBroken(owner)
        // 已有水刀且未破被动时直接追加每级 +15 攻击力
        if LoadBoolean(ExtraHT, uh, HTKEY_SKILL_TIDEBRINGER) and not isBroken then
            call UnitAddStateBonus(owner, 15, UNIT_BONUS_ATTACK_DAMAGE)
        elseif GetUnitAbilityLevel(owner, 'A13T') == 1 then
            if not isBroken then
                call UnitAddStateBonus(owner, 15 + 5, UNIT_BONUS_ATTACK_DAMAGE)
                call SaveEffectHandle(ExtraHT, uh, HTKEY_SKILL_TIDEBRINGER, AddSpecialEffectTarget("effects\\WaterHands.mdx", owner, GetHeroWeaponAttachPointName(owner)))
            endif
            call SaveBoolean(ExtraHT, uh, HTKEY_SKILL_TIDEBRINGER, true)
            if not isBroken then
                if IsUnitType(owner, UNIT_TYPE_MELEE_ATTACKER) then
                    call UnitAddPermanentAbility(owner, 'A147')
                    call UnitMakeAbilityPermanent(owner, true, 'A146')
                endif
            endif
        endif
        call SetUnitAbilityLevel(owner, 'A146', GetUnitAbilityLevel(owner, 'A13T'))
        set owner = null
    endfunction

endscope
