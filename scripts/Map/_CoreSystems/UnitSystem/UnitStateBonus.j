
library UnitStateBonus requires UnitUtils, UnitAbility

    globals
        constant integer UNIT_BONUS_ATTACK_DAMAGE     = 'AUdb'
        constant integer UNIT_BONUS_ATTACK_SPEED     = 'AUab'
        constant integer UNIT_BONUS_ARMOR      = 'AUeb'
        constant integer UNIT_BONUS_LIFE_REGEM = 'AUlb'
    endglobals

    function GetUnitCastRangeBonus takes unit whichUnit returns real
        return MHUnit_GetSpellRange(whichUnit)
    endfunction
    function UnitAddCastRangeBonus takes unit whichUnit, real bonus returns nothing
        call MHUnit_AddSpellRange(whichUnit, GetUnitCastRangeBonus(whichUnit) + bonus)	
    endfunction

    function UnitGetStateBonus takes unit whichUnit, integer abilId returns real
        if abilId == UNIT_BONUS_ATTACK_SPEED then
            return Table[GetHandleId(whichUnit)].real[abilId] * 100.
        endif
        return Table[GetHandleId(whichUnit)].real[abilId]
    endfunction

    function UnitAddStateBonus takes unit whichUnit, real addValue, integer abilId returns real
        local real    value
        local integer h
        if whichUnit == null then
            return 0.
        endif
        call UnitAddPermanentAbility(whichUnit, abilId)
        if abilId == UNIT_BONUS_ATTACK_SPEED then
            set addValue = (addValue * 1.) * 0.01
        endif
        set h     = GetHandleId(whichUnit)
        set value = Table[h].real[abilId] + addValue
        set Table[h].real[abilId] = value
        call MHAbility_SetLevelDefDataReal(abilId, 1, ABILITY_LEVEL_DEF_DATA_DATA_A, value)
        call IncUnitAbilityLevel(whichUnit, abilId)
        call DecUnitAbilityLevel(whichUnit, abilId)
        if abilId == UNIT_BONUS_LIFE_REGEM then
            call UnitAddAbility(whichUnit, 'AIml')
            call UnitRemoveAbility(whichUnit, 'AIml')
        endif
        return value
    endfunction
    function UnitSetStateBonus takes unit whichUnit, real newValue, integer abilId returns real
        local real    value
        local integer h
        if whichUnit == null then
            return 0.
        endif
        call UnitAddPermanentAbility(whichUnit, abilId)
        if abilId == UNIT_BONUS_ATTACK_SPEED then
            set newValue = (newValue * 1.) * 0.01
        endif
        set h     = GetHandleId(whichUnit)
        set Table[h].real[abilId] = newValue
        call MHAbility_SetLevelDefDataReal(abilId, 1, ABILITY_LEVEL_DEF_DATA_DATA_A, newValue)
        call IncUnitAbilityLevel(whichUnit, abilId)
        call DecUnitAbilityLevel(whichUnit, abilId)
        if abilId == UNIT_BONUS_LIFE_REGEM then
            call UnitAddAbility(whichUnit, 'AIml')
            call UnitRemoveAbility(whichUnit, 'AIml')
        endif
        return newValue
    endfunction
    function UnitSubStateBonus takes unit whichUnit, real reduceValue, integer abilId returns real
        local real    value
        local integer h
        if whichUnit == null then
            return 0.
        endif
        call UnitAddPermanentAbility(whichUnit, abilId)
        if abilId == UNIT_BONUS_ATTACK_SPEED then
            set reduceValue = (reduceValue * 1.) * 0.01
        endif
        set h     = GetHandleId(whichUnit)
        set value = Table[h].real[abilId] - reduceValue
        set Table[h].real[abilId] = value
        call MHAbility_SetLevelDefDataReal(abilId, 1, ABILITY_LEVEL_DEF_DATA_DATA_A, value)
        call IncUnitAbilityLevel(whichUnit, abilId)
        call DecUnitAbilityLevel(whichUnit, abilId)
        if abilId == UNIT_BONUS_LIFE_REGEM then
            call UnitAddAbility(whichUnit, 'AIml')
            call UnitRemoveAbility(whichUnit, 'AIml')
        endif
        return value
    endfunction

    // 百分比移速奖励
    function UnitAddMoveSpeedBonusPercent takes unit whichUnit, real percent returns nothing
        if whichUnit == null then
            return
        endif
        set percent = percent * 0.01
        call MHUnit_SetData(whichUnit, UNIT_DATA_BONUS_MOVESPEED, MHUnit_GetData(whichUnit, UNIT_DATA_BONUS_MOVESPEED) + percent)
    endfunction
    function UnitSubMoveSpeedBonusPercent takes unit whichUnit, real percent returns nothing
        if whichUnit == null then
            return
        endif
        set percent = percent * 0.01
        call MHUnit_SetData(whichUnit, UNIT_DATA_BONUS_MOVESPEED, MHUnit_GetData(whichUnit, UNIT_DATA_BONUS_MOVESPEED) - percent)
    endfunction

    // 基础护甲奖励
    function UnitAddBaseArmorBonus takes unit whichUnit, real addArmor returns nothing
        if whichUnit == null then
            return
        endif
        call MHUnit_SetData(whichUnit, UNIT_DATA_DEF_VALUE, MHUnit_GetData(whichUnit, UNIT_DATA_DEF_VALUE) + addArmor)
    endfunction

    // 技能增强
    globals
        private key SPELL_DAMAGE_AMP
    endglobals
    // 乘数
    function GetUnitSpellDamageAmplificationBonus takes unit whichUnit returns real
        if whichUnit == null then
            return 0.
        endif
        return Table[GetHandleId(whichUnit)].real[SPELL_DAMAGE_AMP]
    endfunction
    function UnitAddSpellDamageAmplificationBonus takes unit whichUnit, real value returns nothing
        if whichUnit == null then
            return
        endif
        set Table[GetHandleId(whichUnit)].real[SPELL_DAMAGE_AMP] = Table[GetHandleId(whichUnit)].real[SPELL_DAMAGE_AMP] + value
    endfunction
    function UnitSubSpellDamageAmplificationBonus takes unit whichUnit, real value returns nothing
        if whichUnit == null then
            return
        endif
        set Table[GetHandleId(whichUnit)].real[SPELL_DAMAGE_AMP] = Table[GetHandleId(whichUnit)].real[SPELL_DAMAGE_AMP] - value
    endfunction

    // 攻击距离奖励
    globals
        private key UNIT_ATTACK_RANGE_BONUS
        private key UNIT_RANGED_ATTACK_RANGE_BONUS
    endglobals
    
    private function DelayUpdateAttackRangeOnExpired takes nothing returns nothing
        local SimpleTick tick      = SimpleTick.GetExpired()
        local unit       whichUnit = SimpleTickTable[tick].unit['u']

        if MHUnit_GetAttackTargetUnit(whichUnit) == null then
            call MHUnit_Stun(whichUnit, true)
            call MHUnit_Stun(whichUnit, false)
        endif

        set whichUnit = null
    endfunction
    // 更新射程后调用，让其重新认知到自己的射程
    function UnitUpdateAttackOrder takes unit whichUnit returns nothing
        local SimpleTick tick
        if MHUnit_GetAttackTargetUnit(whichUnit) == null then
            return
        endif
        set tick = SimpleTick.CreateEx()
        call tick.Start(0., false, function DelayUpdateAttackRangeOnExpired)
        set SimpleTickTable[tick].unit['u'] = whichUnit
    endfunction

    // 攻击距离奖励
    function GetUnitAttackRangeBonus takes unit whichUnit returns real
        return Table[GetHandleId(whichUnit)].real[UNIT_ATTACK_RANGE_BONUS]
    endfunction
    // 攻击距离奖励 远程限定
    function GetUnitRangedAttackRangeBonus takes unit whichUnit returns real
        return Table[GetHandleId(whichUnit)].real[UNIT_RANGED_ATTACK_RANGE_BONUS]
    endfunction

    function UnitUpdateAttackRangeBonus takes unit whichUnit returns nothing
        local real attackRangeBonus
        if whichUnit == null then
            return
        endif
        set attackRangeBonus = GetUnitAttackRangeBonus(whichUnit)
        if not IsUnitMeleeAttacker(whichUnit) then
            set attackRangeBonus = attackRangeBonus + GetUnitRangedAttackRangeBonus(whichUnit)
        endif
        // 物编攻击距离 + 攻击距离奖励
        call MHUnit_SetAtkDataReal(whichUnit, UNIT_ATK_DATA_ATTACK_RANGE1, MHUnit_GetDefDataReal(GetUnitTypeId(whichUnit), UNIT_DEF_DATA_ATTACK_RANGE1) + attackRangeBonus)
        call UnitUpdateAttackOrder(whichUnit)
    endfunction

    function UnitAddAttackRangeBonus takes unit whichUnit, real addValue returns nothing
        local real attackRangeBonus
        if whichUnit == null then
            return
        endif
        set attackRangeBonus = Table[GetHandleId(whichUnit)].real[UNIT_ATTACK_RANGE_BONUS]
        set Table[GetHandleId(whichUnit)].real[UNIT_ATTACK_RANGE_BONUS] = attackRangeBonus + addValue
        call UnitUpdateAttackRangeBonus(whichUnit)
    endfunction
    function UnitReduceAttackRangeBonus takes unit whichUnit, real reduceValue returns nothing
        local real attackRangeBonus
        if whichUnit == null then
            return
        endif
        set attackRangeBonus = Table[GetHandleId(whichUnit)].real[UNIT_ATTACK_RANGE_BONUS]
        set Table[GetHandleId(whichUnit)].real[UNIT_ATTACK_RANGE_BONUS] = attackRangeBonus - reduceValue
        call UnitUpdateAttackRangeBonus(whichUnit)
    endfunction
    function UnitAddAttackRangeRangedAttackerOnlyBonus takes unit whichUnit, real addValue returns nothing
        local real attackRangeBonus
        if whichUnit == null then
            return
        endif
        set attackRangeBonus = Table[GetHandleId(whichUnit)].real[UNIT_RANGED_ATTACK_RANGE_BONUS]
        set Table[GetHandleId(whichUnit)].real[UNIT_RANGED_ATTACK_RANGE_BONUS] = attackRangeBonus + addValue
        call UnitUpdateAttackRangeBonus(whichUnit)
    endfunction
    function UnitSubAttackRangeRangedAttackerOnlyBonus takes unit whichUnit, real reduceValue returns nothing
        local real attackRangeBonus
        if whichUnit == null then
            return
        endif
        set attackRangeBonus = Table[GetHandleId(whichUnit)].real[UNIT_RANGED_ATTACK_RANGE_BONUS]
        set Table[GetHandleId(whichUnit)].real[UNIT_RANGED_ATTACK_RANGE_BONUS] = attackRangeBonus - reduceValue
        call UnitUpdateAttackRangeBonus(whichUnit)
    endfunction

    // 更新属性奖励
    function UnitUpdateStateBonus takes unit whichUnit returns nothing
        call UnitUpdateAttackRangeBonus(whichUnit)
    endfunction

    function UnitAddLifeRegen takes unit whichUnit, real addLifeRegen returns nothing
        call MHUnit_SetData(whichUnit, UNIT_DATA_LIFE_REGEN, MHUnit_GetData(whichUnit, UNIT_DATA_LIFE_REGEN) + addLifeRegen)
    endfunction
    function UnitAddManaRegen takes unit whichUnit, real addManaRegen returns nothing
        call MHUnit_SetData(whichUnit, UNIT_DATA_MANA_REGEN, MHUnit_GetData(whichUnit, UNIT_DATA_MANA_REGEN) + addManaRegen)
    endfunction

endlibrary
