scope TwinHeadDragon

    globals
        constant integer HERO_INDEX_TWIN_HEAD_DRAGON = 38
    endglobals

    // 预加载双头龙关联马甲与光环技能
    function TwinHeadDragonPreloadOnInit takes nothing returns nothing
        call AddAbilityIDToPreloadQueue('A0OB')
        call AddAbilityIDToPreloadQueue('A0OC')
        call AddAbilityIDToPreloadQueue('A0OA')
        call AddAbilityIDToPreloadQueue('A0OE')
    endfunction

endscope
