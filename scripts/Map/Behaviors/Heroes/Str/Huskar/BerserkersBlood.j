scope BerserkersBlood

    globals
        private constant integer BERSERKERS_BLOOD_ABILITY_ID = 'A0QQ'

        private constant integer HY_KEY_SAVED_AS = 0
        private constant integer HY_KEY_SAVED_MR = 1
        private constant integer HY_KEY_OWNER = 14
        private constant integer HY_KEY_LEFT_FX = 175
        private constant integer HY_KEY_RIGHT_FX = 176
        private constant integer HY_KEY_FX_ACTIVE = 319

        private integer array resistAbilities
    endglobals

    private function UpdateMagicResistAbility takes unit owner, integer resistValue returns nothing
        local integer i = 0
        loop
            if i != resistValue / 3 and GetUnitAbilityLevel(owner, resistAbilities[i]) > 0 then
                call UnitRemoveAbility(owner, resistAbilities[i])
            endif
            set i = i + 1
        exitwhen i > 28
        endloop
        if GetUnitAbilityLevel(owner, resistAbilities[resistValue / 3]) == 0 then
            call UnitAddPermanentAbility(owner, resistAbilities[resistValue / 3])
        endif
    endfunction

    private function OnPollTick takes nothing returns boolean
        local integer h = GetHandleId(GetTriggeringTrigger())
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local real life = GetWidgetLife(owner)
        local integer lifePercent
        local integer stacks
        local integer level = GetUnitAbilityLevel(owner, BERSERKERS_BLOOD_ABILITY_ID)
        local boolean hasFx = LoadBoolean(HY, h, HY_KEY_FX_ACTIVE)
        local integer bonusAS
        local integer bonusMR

        if IsUnitType(owner, UNIT_TYPE_HERO) and level > 0 and IsUnitDeath(owner) == false then
            set lifePercent = R2I(100 * life / GetUnitState(owner, UNIT_STATE_MAX_LIFE))
            set stacks = IMaxBJ(IMinBJ(R2I(100 - lifePercent) / 7, 14), 1)
            set bonusMR = (2 + level) * stacks
            set bonusAS = (6 + 2 * level) * stacks
            if IsUnitBroken(owner) then
                set bonusMR = 0
                set bonusAS = 0
            endif
            if bonusMR != LoadInteger(HY, h, HY_KEY_SAVED_MR) then
                call UpdateMagicResistAbility(owner, bonusMR)
                call SaveInteger(HY, h, HY_KEY_SAVED_MR, bonusMR)
            endif
            if bonusAS != LoadInteger(HY, h, HY_KEY_SAVED_AS) then
                if bonusAS - LoadInteger(HY, h, HY_KEY_SAVED_AS) > 0 then
                    call UnitAddStateBonus(owner, bonusAS - LoadInteger(HY, h, HY_KEY_SAVED_AS), UNIT_BONUS_ATTACK_SPEED)
                else
                    call UnitSubStateBonus(owner, LoadInteger(HY, h, HY_KEY_SAVED_AS) - bonusAS, UNIT_BONUS_ATTACK_SPEED)
                endif
                call SaveInteger(HY, h, HY_KEY_SAVED_AS, bonusAS)
            endif
            if lifePercent < 40 then
                if hasFx == false then
                    call SaveBoolean(HY, h, HY_KEY_FX_ACTIVE, true)
                    call SaveEffectHandle(HY, h, HY_KEY_LEFT_FX, AddSpecialEffectTarget("Abilities\\Spells\\Orc\\TrollBerserk\\HeadhunterWEAPONSLeft.mdl", owner, "left weapon"))
                    call SaveEffectHandle(HY, h, HY_KEY_RIGHT_FX, AddSpecialEffectTarget("effects\\HeadhunterWEAPONSRight_NoSound.mdx", owner, "right weapon"))
                endif
            else
                if hasFx then
                    call SaveBoolean(HY, h, HY_KEY_FX_ACTIVE, false)
                    call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_LEFT_FX))
                    call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_RIGHT_FX))
                endif
            endif
        endif

        set owner = null
        return false
    endfunction

    function BerserkersBloodOnLearn takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)

        call TriggerRegisterTimerEvent(t, .5, true)
        call TriggerAddCondition(t, Condition(function OnPollTick))
        call SaveUnitHandle(HY, h, HY_KEY_OWNER, GetTriggerUnit())
        call SaveBoolean(HY, h, HY_KEY_FX_ACTIVE, false)
        call SaveInteger(HY, h, HY_KEY_SAVED_AS, 0)
        set t = null

        set resistAbilities[1] = 'A2PD'
        set resistAbilities[2] = 'A2PA'
        set resistAbilities[3] = 'A2P9'
        set resistAbilities[4] = 'A2P8'
        set resistAbilities[5] = 'A2PE'
        set resistAbilities[6] = 'A2PC'
        set resistAbilities[7] = 'A2PB'
        set resistAbilities[8] = 'A2OW'
        set resistAbilities[9] = 'A2OX'
        set resistAbilities[10] = 'A2OY'
        set resistAbilities[11] = 'A2P0'
        set resistAbilities[12] = 'A2P1'
        set resistAbilities[13] = 'A2P2'
        set resistAbilities[14] = 'A2P7'
        set resistAbilities[15] = 'A2P6'
        set resistAbilities[16] = 'A2P5'
        set resistAbilities[17] = 'A2P4'
        set resistAbilities[18] = 'A2P3'
        set resistAbilities[19] = 'A2OZ'
        set resistAbilities[20] = 'A2PF'
        set resistAbilities[21] = 'A2PG'
        set resistAbilities[22] = 'A2T8'
        set resistAbilities[23] = 'A2T9'
        set resistAbilities[24] = 'A2T7'
        set resistAbilities[25] = 'A46N'
        set resistAbilities[26] = 'A46O'
        set resistAbilities[27] = 'A46P'
        set resistAbilities[28] = 'A46Q'
        call SetAllPlayerAbilityUnavailable(resistAbilities[1])
        call SetAllPlayerAbilityUnavailable(resistAbilities[2])
        call SetAllPlayerAbilityUnavailable(resistAbilities[3])
        call SetAllPlayerAbilityUnavailable(resistAbilities[4])
        call SetAllPlayerAbilityUnavailable(resistAbilities[5])
        call SetAllPlayerAbilityUnavailable(resistAbilities[6])
        call SetAllPlayerAbilityUnavailable(resistAbilities[7])
        call SetAllPlayerAbilityUnavailable(resistAbilities[8])
        call SetAllPlayerAbilityUnavailable(resistAbilities[9])
        call SetAllPlayerAbilityUnavailable(resistAbilities[10])
        call SetAllPlayerAbilityUnavailable(resistAbilities[11])
        call SetAllPlayerAbilityUnavailable(resistAbilities[12])
        call SetAllPlayerAbilityUnavailable(resistAbilities[13])
        call SetAllPlayerAbilityUnavailable(resistAbilities[14])
        call SetAllPlayerAbilityUnavailable(resistAbilities[15])
        call SetAllPlayerAbilityUnavailable(resistAbilities[16])
        call SetAllPlayerAbilityUnavailable(resistAbilities[17])
        call SetAllPlayerAbilityUnavailable(resistAbilities[18])
        call SetAllPlayerAbilityUnavailable(resistAbilities[19])
        call SetAllPlayerAbilityUnavailable(resistAbilities[20])
        call SetAllPlayerAbilityUnavailable(resistAbilities[21])
        call SetAllPlayerAbilityUnavailable(resistAbilities[22])
        call SetAllPlayerAbilityUnavailable(resistAbilities[23])
        call SetAllPlayerAbilityUnavailable(resistAbilities[24])
        call SetAllPlayerAbilityUnavailable(resistAbilities[25])
        call SetAllPlayerAbilityUnavailable(resistAbilities[26])
        call SetAllPlayerAbilityUnavailable(resistAbilities[27])
        call SetAllPlayerAbilityUnavailable(resistAbilities[28])
    endfunction

endscope
