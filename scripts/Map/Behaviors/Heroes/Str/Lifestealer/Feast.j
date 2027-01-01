scope Feast

    globals
        private constant integer HT_KEY_OWNER = 0
        private constant integer HT_KEY_BONUS_DAMAGE = 0
        private constant integer HT_KEY_TIMER = 'A0SS'
    endglobals

    private function IsValidTarget takes nothing returns boolean
        return IsUnitEnemy(DESource, GetOwningPlayer(DETarget)) and GetUnitAbilityLevel(DESource, 'A0SS') > 0 and GetUnitTypeId(DETarget) != 'n00L' and GetUnitTypeId(DETarget) != 'n0F5' and IsUnitFamiliarById(GetUnitTypeId(DETarget)) == false and not IsUnitBroken(DESource) and IsUnitType(DETarget, UNIT_TYPE_STRUCTURE) == false and not IsUnitWard(DETarget)
    endfunction

    private function HealAttacker takes unit attacker, unit target returns nothing
        local integer level = GetUnitAbilityLevel(attacker, 'A0SS')
        local real healAmount
        if not Mode__BalanceOff and IsUnitType(attacker, UNIT_TYPE_RANGED_ATTACKER) then
            set healAmount = (.0175 + .01 * level) * GetWidgetLife(target)
        else
            set healAmount = (.03 + .01 * level) * GetWidgetLife(target)
        endif
        call SetWidgetLife(attacker, healAmount + GetWidgetLife(attacker))
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\VampiricAura\\VampiricAuraTarget.mdl", attacker, "origin"))
    endfunction

    private function OnBonusDamageExpire takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        call UnitSubStateBonus(LoadUnitHandle(ObjectHashTable, h, HT_KEY_OWNER), LoadInteger(ObjectHashTable, h, HT_KEY_BONUS_DAMAGE), UNIT_BONUS_ATTACK_DAMAGE)
        call RemoveSavedHandle(ObjectHashTable, GetHandleId(LoadUnitHandle(ObjectHashTable, h, HT_KEY_OWNER)), HT_KEY_TIMER)
        call FlushChildHashtable(ObjectHashTable, h)
        call DestroyTimer(t)
        set t = null
    endfunction

    private function ApplyBonusDamage takes unit attacker, unit target, integer level returns nothing
        local timer t
        local integer h
        local integer bonus
        local real targetLife = GetWidgetLife(target)
        local boolean hasTimer = HaveSavedHandle(ObjectHashTable, GetHandleId(attacker), HT_KEY_TIMER)
        if hasTimer then
            set t = LoadTimerHandle(ObjectHashTable, GetHandleId(attacker), HT_KEY_TIMER)
            set h = GetHandleId(t)
        else
            set t = CreateTimer()
            set h = GetHandleId(t)
            call SaveTimerHandle(ObjectHashTable, GetHandleId(attacker), HT_KEY_TIMER, t)
            call SaveUnitHandle(ObjectHashTable, h, HT_KEY_OWNER, attacker)
        endif
        call TimerStart(t, 2, false, function OnBonusDamageExpire)
        if not Mode__BalanceOff and IsUnitType(attacker, UNIT_TYPE_RANGED_ATTACKER) then
            set bonus = R2I((.0175 + .01 * level) * targetLife)
        else
            set bonus = R2I((.03 + .01 * level) * targetLife)
        endif
        if hasTimer then
            if bonus != LoadInteger(ObjectHashTable, h, HT_KEY_BONUS_DAMAGE) then
                call UnitAddStateBonus(attacker, bonus - LoadInteger(ObjectHashTable, h, HT_KEY_BONUS_DAMAGE), UNIT_BONUS_ATTACK_DAMAGE)
            endif
        else
            call UnitAddStateBonus(attacker, bonus, UNIT_BONUS_ATTACK_DAMAGE)
        endif
        call SaveInteger(ObjectHashTable, h, HT_KEY_BONUS_DAMAGE, bonus)
        call SaveUnitHandle(ObjectHashTable, h, HT_KEY_OWNER, attacker)
        set t = null
    endfunction

    function FeastOnPreAttackDamage takes nothing returns nothing
        if IsValidTarget() then
            call ApplyBonusDamage(DESource, DETarget, GetUnitAbilityLevel(DESource, 'A0SS'))
        endif
    endfunction

    function FeastOnAttackDamage takes nothing returns nothing
        if IsValidTarget() then
            call HealAttacker(DESource, DETarget)
        endif
    endfunction

    function FeastOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("FeastOnAttackDamage", 3)
        call RegisterUnitAttackFunc("FeastOnPreAttackDamage", -2)
    endfunction

endscope
