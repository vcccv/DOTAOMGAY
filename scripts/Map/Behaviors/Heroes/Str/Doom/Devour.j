scope Devour

    //***************************************************************************
    //*
    //*  吞噬
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_DEVOUR = GetHeroSKillIndexBySlot(HERO_INDEX_DOOM, 1)

        // 闪电链
        constant integer CREEPS_CHAIN_LIGHTNING_ABILITY_ID = 'A1OQ'
        // 冰甲
        constant integer CREEPS_ICE_ARMOR_ABILITY_ID = 'A1OR'
        // 雷霆一击
        constant integer CREEPS_THUNDER_CLAP_ABILITY_ID = 'A1OS'
        // 法力燃烧
        constant integer CREEPS_MANA_BURN_ABILITY_ID = 'A1OT'
        // 净化
        constant integer CREEPS_PURGE_ABILITY_ID = 'A1OU'
        // 震荡波
        constant integer CREEPS_SHOCKWAVE_ABILITY_ID = 'A1OV'
        // 医疗
        constant integer CREEPS_HEAL_ABILITY_ID = 'A1OZ'
        // 战争践踏
        constant integer CREEPS_WAR_STOMP_ABILITY_ID = 'A1P0'
        // 飓风
        constant integer CREEPS_HURRICANE_ABILITY_ID = 'A1P4'
        // 复活死尸
        constant integer CREEPS_RAISE_DEAD_ABILITY_ID = 'A1P5'
        // 诱捕
        constant integer CREEPS_ENSNARE_ABILITY_ID = 'A1P6'
        // 投石
        constant integer CREEPS_HURL_BOULDER_ABILITY_ID = 'A36K'

        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_TAG = 231
        private constant integer HY_KEY_TOTAL_HP = 232
    endglobals

    function DoomDevourOnRefreshAbilities takes nothing returns nothing
        local unit owner = TempUnit
        local integer ownerH = GetHandleId(owner)
        local integer abilId1 = LoadInteger(OtherHashTable, ownerH, 'DEVR' + 0)
        local integer abilId2 = LoadInteger(OtherHashTable, ownerH, 'DEVR' + 1)
        local boolean isPassive1 = LoadBoolean(OtherHashTable, ownerH, 'DEVR' + 0)
        local boolean isPassive2 = LoadBoolean(OtherHashTable, ownerH, 'DEVR' + 1)

        if isPassive1 == false then
            call UnitRemoveAbility(owner, abilId1)
            call UnitAddPermanentAbility(owner, abilId1)
        endif
        if isPassive2 == false then
            call UnitRemoveAbility(owner, abilId2)
            call UnitAddPermanentAbility(owner, abilId2)
        endif
        set owner = null
    endfunction

    private function ClearDevouredAbilities takes unit owner returns nothing
        local integer ownerH = GetHandleId(owner)

        call UnitRemoveAbility(owner, LoadInteger(OtherHashTable, ownerH, 'DEVR' + 0))
        call UnitRemoveAbility(owner, LoadInteger(OtherHashTable, ownerH, 'DEVR' + 1))
        call RemoveSavedInteger(OtherHashTable, ownerH, 'DEVR' + 0)
        call RemoveSavedInteger(OtherHashTable, ownerH, 'DEVR' + 1)
        call RemoveSavedBoolean(OtherHashTable, ownerH, 'DEVR' + 0)
        call RemoveSavedBoolean(OtherHashTable, ownerH, 'DEVR' + 1)
    endfunction

    private function GrantCreepAbilities takes unit caster, integer unitTypeId returns nothing
        local integer abilId1 = 0
        local integer abilId2 = 0
        local boolean isPassive1 = false
        local boolean isPassive2 = false
        local integer passiveId1 = 0
        local integer passiveId2 = 0
        local integer casterH = GetHandleId(caster)

        if unitTypeId == 'n0HX' then
            // 蓝鸟
            set abilId1 = CREEPS_CHAIN_LIGHTNING_ABILITY_ID
        elseif unitTypeId == 'nomg' then
            // 蓝胖
            set abilId1 = CREEPS_ICE_ARMOR_ABILITY_ID
        elseif unitTypeId == 'nfpu' then
            // 极地熊怪乌尔萨战士
            set abilId1 = CREEPS_THUNDER_CLAP_ABILITY_ID
            set abilId2 = 'QDP3'
            set isPassive2 = true
            set passiveId2 = 'S00N'
        elseif unitTypeId == 'nstl' then
            // 萨特窃魂者 抽蓝
            set abilId1 = CREEPS_MANA_BURN_ABILITY_ID
        elseif unitTypeId == 'nsat' then
            // 萨特欺诈者 净化
            set abilId1 = CREEPS_PURGE_ABILITY_ID
        elseif unitTypeId == 'nsth' then
            // 萨特地狱使者 波加光环
            set abilId1 = CREEPS_SHOCKWAVE_ABILITY_ID
            set abilId2 = 'QDP0'
            set isPassive2 = true
            set passiveId2 = 'A1OW'
        elseif unitTypeId == 'n00S' then
            // 头狼
            set abilId1 = 'QDP6'
            set passiveId1 = 'A1OX'
            set isPassive1 = true
            set passiveId2 = 'A1OY'
        elseif unitTypeId == 'nkol' then
            // 狗头人工头
            set abilId1 = 'QDP1'
            set passiveId1 = 'S00M'
            set isPassive1 = true
        elseif unitTypeId == 'nfsh' then
            // 森林巨魔牧师 回蓝和加血
            set abilId1 = CREEPS_HEAL_ABILITY_ID
            set abilId2 = 'QDP2'
            set passiveId2 = 'A2AG'
            set isPassive2 = true
        elseif unitTypeId == 'ncnk' then
            // 半人马可汗
            set abilId1 = CREEPS_WAR_STOMP_ABILITY_ID
        elseif unitTypeId == 'ngns' then
            // 豺狼刺客
            set abilId1 = 'QDP4'
            set passiveId1 = 'A1P1'
            set isPassive1 = true
        elseif unitTypeId == 'ngh1' then
            // 鬼魂
            set abilId1 = 'QDP7'
            set passiveId1 = 'A1P7'
            set isPassive1 = true
            set passiveId2 = 'A1PA'
        elseif unitTypeId == 'nowe' then
            // 暴怒的枭兽
            set abilId1 = 'QDP5'
            set passiveId1 = 'A1P3'
            set isPassive1 = true
            set abilId2 = CREEPS_HURRICANE_ABILITY_ID
        elseif unitTypeId == 'ndtw' then
            // 黑暗巨魔首领
            set abilId1 = CREEPS_RAISE_DEAD_ABILITY_ID
            set abilId2 = CREEPS_ENSNARE_ABILITY_ID
        elseif unitTypeId == 'nwlg' then
            // 巨狼
            set abilId1 = 'QDP8'
            set passiveId1 = 'A1OY'
            set isPassive1 = true
        elseif unitTypeId == 'n026' then
            // 泥土傀儡
            set abilId1 = CREEPS_HURL_BOULDER_ABILITY_ID
            set abilId2 = 'A36J'
        elseif unitTypeId == 'n127' then
            // 碎片傀儡
            set abilId1 = CREEPS_HURL_BOULDER_ABILITY_ID
        endif

        if abilId1 != 0 and (LoadInteger(OtherHashTable, casterH, 'DEVR' + 0) != abilId1 or LoadInteger(OtherHashTable, casterH, 'DEVR' + 1) != abilId2) then
            call ClearDevouredAbilities(caster)
            call UnitAddPermanentAbility(caster, abilId1)
            if isPassive1 then
                call SetPlayerAbilityAvailable(GetOwningPlayer(caster), abilId1, false)
                call UnitMakeAbilityPermanent(caster, true, passiveId1)
                call UnitMakeAbilityPermanent(caster, true, passiveId2)
            endif
            if abilId2 != 0 then
                call UnitAddPermanentAbility(caster, abilId2)
                if isPassive2 then
                    call SetPlayerAbilityAvailable(GetOwningPlayer(caster), abilId2, false)
                    call UnitMakeAbilityPermanent(caster, true, passiveId1)
                    call UnitMakeAbilityPermanent(caster, true, passiveId2)
                endif
            endif
            call SaveInteger(OtherHashTable, casterH, 'DEVR' + 0, abilId1)
            call SaveBoolean(OtherHashTable, casterH, 'DEVR' + 0, isPassive1)
            call SaveInteger(OtherHashTable, casterH, 'DEVR' + 1, abilId2)
            call SaveBoolean(OtherHashTable, casterH, 'DEVR' + 1, isPassive2)
        endif
    endfunction

    private function GetDevourProgressText takes real pct returns string
        local string c1 = "|c00ff0303"
        local string bar = "||"
        local string sp = " "
        local string red = c1 + bar + "|r"
        local string result

        if pct > 85 then
            set result = red + sp + red + sp + red + sp + red + sp + red + sp + red + sp + red
        elseif pct > 70 then
            set result = red + sp + red + sp + red + sp + red + sp + red + sp + red + sp + bar
        elseif pct > 55 then
            set result = red + sp + red + sp + red + sp + red + sp + red + sp + bar + sp + bar
        elseif pct > 40 then
            set result = red + sp + red + sp + red + sp + red + sp + bar + sp + bar + sp + bar
        elseif pct > 25 then
            set result = red + sp + red + sp + red + sp + bar + sp + bar + sp + bar + sp + bar
        elseif pct > 10 then
            set result = red + sp + red + sp + bar + sp + bar + sp + bar + sp + bar + sp + bar
        elseif pct > 0 then
            set result = red + sp + bar + sp + bar + sp + bar + sp + bar + sp + bar + sp + bar
        else
            set result = bar + sp + bar + sp + bar + sp + bar + sp + bar + sp + bar + sp + bar
        endif
        return result
    endfunction

    private function OnDevourTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local real totalHp = LoadReal(HY, h, HY_KEY_TOTAL_HP)
        local texttag tag = LoadTextTagHandle(HY, h, HY_KEY_TAG)
        local integer count = GetTriggerEvalCount(trig)
        local real remainHp = RMaxBJ(totalHp - count, 0)

        call SetTextTagText(tag, GetDevourProgressText(100 * remainHp / totalHp), .018)
        call SetTextTagPosUnit(tag, caster, 0)
        call SetTextTagVisibility(tag, IsUnitVisibleToPlayer(caster, LocalPlayer) or IsPlayerObserverEx(LocalPlayer))

        if remainHp == 0 then
            call PlayerAddUnitUnreliableGold(GetOwningPlayer(caster), caster, 25 * level)
        endif
        if remainHp == 0 or GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call SetPlayerAbilityAvailableEx(GetOwningPlayer(caster), 'A10R', true)
            call UnitRemoveAbility(caster, 'A10S')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call DestroyTextTag(tag)
        endif

        set trig = null
        set caster = null
        set tag = null
        return false
    endfunction

    function DoomDevourOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A10R')
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local real totalHp = GetWidgetLife(target)
        local texttag tag = CreateTextTag()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', 0, 0, 0)

        call ALX("SPLK", GetUnitX(caster), GetUnitY(caster), GetUnitX(target), GetUnitY(target), .1, .1, .2, .9, .5)
        call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Orc\\Devour\\DevourEffectArt.mdl", GetUnitX(target), GetUnitY(target)))
        call SetTextTagText(tag, GetDevourProgressText(100), .018)
        call SetTextTagPosUnit(tag, caster, 0)
        call SetTextTagVisibility(tag, IsUnitVisibleToPlayer(caster, LocalPlayer))
        call SetTextTagPermanent(tag, true)

        call SetPlayerAbilityAvailableEx(GetOwningPlayer(caster), 'A10R', false)
        call UnitAddPermanentAbility(caster, 'A10S')
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveTextTagHandle(HY, h, HY_KEY_TAG, tag)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveReal(HY, h, HY_KEY_TOTAL_HP, totalHp * 1.)
        call TriggerRegisterTimerEvent(trig, .05, true)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerAddCondition(trig, Condition(function OnDevourTick))

        call GrantCreepAbilities(caster, GetUnitTypeId(target))
        if IsUnitType(target, UNIT_TYPE_SUMMONED) == false then
            call UnitRemoveBuffs(target, true, true)
        endif
        call UnitRemoveAbility(target, 'Aetl')
        call UnitDamageTargetEx(dummy, target, 4, 100000000)
        call ShowUnit(target, false)

        set trig = null
        set caster = null
        set target = null
        set tag = null
        set dummy = null
    endfunction

    function DoomDevourOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()

        call UnitAddPermanentAbility(owner, 'A10R')
        call SetUnitAbilityLevel(owner, 'A10R', GetUnitAbilityLevel(owner, 'A32Z'))
        set owner = null
    endfunction

endscope
