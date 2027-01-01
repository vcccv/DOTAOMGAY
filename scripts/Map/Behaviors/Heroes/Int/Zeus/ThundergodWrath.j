scope ThundergodWrath

    //***************************************************************************
    //*
    //*  雷神之怒
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_THUNDERGOD_WRATH = GetHeroSKillIndexBySlot(HERO_INDEX_ZEUS, 4)

        private constant integer THUNDERGOD_WRATH_ABILITY_ID = 'A29G'
        private constant integer THUNDERGOD_WRATH_DUMMY_ID = 'e000'
        private constant integer THUNDERGOD_WRATH_GROUND_DUMMY_ID = 'e00C'
        private constant integer THUNDERGOD_WRATH_NORMAL_BOLT_ID = 'A06L'
        private constant integer THUNDERGOD_WRATH_SCEPTER_BOLT_ID = 'A07C'
        private constant integer THUNDERGOD_WRATH_VISUAL_ABIL_ID = 'A3FR'
    endglobals

    private function StrikeTargetHero takes unit caster, unit target, integer level returns nothing
        local real x = GetUnitX(target)
        local real y = GetUnitY(target)
        local unit dummy = CreateUnit(GetOwningPlayer(caster), THUNDERGOD_WRATH_DUMMY_ID, x, y, 0)
        local unit groundDummy = null
        local integer boltAbilId = THUNDERGOD_WRATH_NORMAL_BOLT_ID

        if GetSpellAbilityId() != THUNDERGOD_WRATH_ABILITY_ID then
            set boltAbilId = THUNDERGOD_WRATH_SCEPTER_BOLT_ID
        endif

        call UnitAddAbility(dummy, 'Aloc')
        call UnitApplyTimedLife(dummy, 'BTLF', 3.)
        call UnitAddAbility(dummy, boltAbilId)
        call SetUnitAbilityLevel(dummy, boltAbilId, level)

        // 目标免疫真视或无法被选中时劈在脚下地面
        if IsUnitTruesightImmunity(target) or not IssueTargetOrderById(dummy, 852119, target) then
            set groundDummy = CreateUnit(GetOwningPlayer(caster), THUNDERGOD_WRATH_GROUND_DUMMY_ID, x, y, 0)
            call UnitApplyTimedLife(groundDummy, 'BTLF', .2)
            call UnitAddAbility(groundDummy, 'Aetl')
            call IssueTargetOrderById(dummy, 852119, groundDummy)
            call DestroyEffect(AddSpellEffectById(THUNDERGOD_WRATH_VISUAL_ABIL_ID, EFFECT_TYPE_TARGET, x, y))
        endif

        set dummy = null
        set groundDummy = null
    endfunction

    function ThundergodWrathOnSpellEffect takes nothing returns nothing
        local group g = AllocationGroup(297)
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local player ownerPlayer = GetOwningPlayer(caster)
        local unit first

        call GroupEnumUnitsInRect(g, bj_mapInitialPlayableArea, null)
        loop
            set first = FirstOfGroup(g)
            exitwhen first == null
            call GroupRemoveUnit(g, first)

            // 敌对存活英雄，排除米波复制体（H00J）与冰晶爆轰马甲（H0B8）
            if IsUnitAlive(first) and IsUnitType(first, UNIT_TYPE_HERO) and IsUnitEnemy(first, ownerPlayer) /*
                */ and GetUnitTypeId(first) != 'H00J' and GetUnitTypeId(first) != 'H0B8' then
                call StrikeTargetHero(caster, first, level)
            endif
        endloop

        call DeallocateGroup(g)

        set g = null
        set caster = null
        set ownerPlayer = null
        set first = null
    endfunction

endscope
