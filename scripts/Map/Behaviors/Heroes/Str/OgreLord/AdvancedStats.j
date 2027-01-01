scope AdvancedStats

    // 高级黄点 A440
    function AdvancedStatsOnLearn takes nothing returns nothing
        local integer i
        local integer k
        if IsUnitType(GetTriggerUnit(), UNIT_TYPE_HERO) then
            set i = GetHeroMainAttributesType(GetTriggerUnit())
            if GetUnitAbilityLevel(GetTriggerUnit(),'A440')> 1 then
                set k = 10
            else
                set k = 15
            endif
            if i == HERO_ATTRIBUTE_INT then
                call SetHeroInt(GetTriggerUnit(), GetHeroInt(GetTriggerUnit(), false) + k, true)
            elseif i == HERO_ATTRIBUTE_AGI then
                call SetHeroAgi(GetTriggerUnit(), GetHeroAgi(GetTriggerUnit(), false) + k, true)
            elseif i == HERO_ATTRIBUTE_STR then
                call SetHeroStr(GetTriggerUnit(), GetHeroStr(GetTriggerUnit(), false) + k, true)
            endif
        endif
    endfunction

    private function TryExecute takes unit sourceUnit, unit targetUnit returns nothing
        if IsUnitType(targetUnit, UNIT_TYPE_HERO) == false and IsUnitType(targetUnit, UNIT_TYPE_ANCIENT) == false and IsUnitIllusion(targetUnit) == false and GetUnitPseudoRandom(sourceUnit,'A43Z', 10) then
            call UnitDamageTargetEx(sourceUnit, targetUnit, 1, 10000)
        endif
    endfunction

    function AdvancedStatsOnAttack takes nothing returns nothing
        if GetUnitAbilityLevel(DESource,'A43Z')> 0 and not IsUnitBroken(DESource) then
            call TryExecute(DESource, DETarget)
        endif
    endfunction

    function AdvancedStatsOnInit takes nothing returns nothing
        call RegisterUnitAttackFunc("AdvancedStatsOnAttack", 3)
    endfunction

endscope
