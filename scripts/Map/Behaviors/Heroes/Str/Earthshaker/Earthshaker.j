scope Earthshaker

    globals
        constant integer HERO_INDEX_EARTHSHAKER = 8
    endglobals

    // 预加载回音击马甲波技能与沟壑关联技能
    function EarthshakerPreloadOnInit takes nothing returns nothing
        call AddAbilityIDToPreloadQueue('A0DM')
        call AddAbilityIDToPreloadQueue('A0SJ')
    endfunction

endscope
