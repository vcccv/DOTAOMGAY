// 只在独立的单机测试地图中运行。直接验证客户端物编和标题，不依赖玩家存档。
scope HotkeyBindingsTest initializer Init
    globals
        private boolean blockedDuringLoad = false
    endglobals

    private function Apply takes string label, integer id, integer value, integer mode returns nothing
        call BeginLocalHotkeyChange()
        call TestAssertTrue(label, QueueLocalHotkey(id, value, mode) and CommitLocalHotkeys(), "")
    endfunction

    private function CheckKey takes string label, integer id, integer field, integer value returns nothing
        call TestAssertEqInt(label, GetAbilityIntegerFieldById(id, field), value, "")
    endfunction

    private function Run takes nothing returns nothing
        local string original = GetAbilityStringLevelFieldById('A1SW', 4, ABILITY_LEVEL_DEF_DATA_TIP)
        call DestroyTimer(GetExpiredTimer())
        call TestInit(OMGAY_TEST_LOG_PATH, OMGAY_TEST_SUITE)
        call TestLog("GameVersion=" + MHGame_GetGameVersion())
        call TestAssertTrue("input blocked before UI creation", blockedDuringLoad, "")
        call TestAssertTrue("gameplay ready after UI creation", not SettingsPanelBlocksGameplayInput(), "")
        // 正式地图在选择模式时注册。独立测试图第 1 秒尚未选模式，按原顺序装入依赖。
        call TestLog("before mode: upgrades=" + I2S(ScepterUpgradeMaxCount) + " toggles=" + I2S(ToggleSkill.COUNT))
        if HeroSkill_BaseId[1] == 0 then
            call ExecuteFunc("HeroSkills_Init")
            call ExecuteFunc("HeroPassiveSkills_Init")
        endif
        if ScepterUpgradeMaxCount == 0 then
            call ExecuteFunc("HeroSkillsAghanimScepterUpgrade_Init")
        endif
        if ToggleSkill.COUNT == 0 then
            call ExecuteFunc("ToggleSkills_Init")
        endif
        call TestAssertTrue("scepter registered", GetScepterUpgradeIndexById('A1UZ') > 0, "")
        call TestAssertTrue("second wheel registered", ToggleSkill.GetIndexById('A43P') > 0, "")
        call CheckKey("default cast", 'A1SW', ABILITY_DEF_DATA_HOTKEY, 'D')
        call Apply("assign cast", 'A1SW', 'Q', HOTKEY_CAST)
        call CheckKey("cast changed", 'A1SW', ABILITY_DEF_DATA_HOTKEY, 'Q')
        call CheckKey("learning unchanged", 'A1SW', ABILITY_DEF_DATA_RESEARCH_HOTKEY, 'D')
        call TestAssertTrue("level 4 title", MHString_Find(GetAbilityStringLevelFieldById('A1SW', 4, ABILITY_LEVEL_DEF_DATA_TIP), "[|cffffcc00Q|r]", 0) >= 0, "")
        call Apply("release cast", 'A1SW', 0, HOTKEY_CAST)
        call CheckKey("restore default", 'A1SW', ABILITY_DEF_DATA_HOTKEY, 'D')
        call TestAssertTrue("restore exact title", GetAbilityStringLevelFieldById('A1SW', 4, ABILITY_LEVEL_DEF_DATA_TIP) == original, "")
        call Apply("chat W", 'A1SW', 'W', HOTKEY_CHAT)
        call Apply("fixed cast Q", 'A1SW', 'Q', HOTKEY_CAST)
        call Apply("fixed learning E", 'A1SW', 'E', HOTKEY_LEARN)
        call Apply("clear cast only", 'A1SW', 0, HOTKEY_CAST)
        call CheckKey("restore chat", 'A1SW', ABILITY_DEF_DATA_HOTKEY, 'W')
        call CheckKey("keep fixed learn", 'A1SW', ABILITY_DEF_DATA_RESEARCH_HOTKEY, 'E')
        call Apply("clear learning", 'A1SW', 0, HOTKEY_LEARN)
        call CheckKey("learn to chat", 'A1SW', ABILITY_DEF_DATA_RESEARCH_HOTKEY, 'W')
        call TestAssertTrue("learn title", MHString_Find(GetAbilityStringFieldById('A1SW', ABILITY_DEF_DATA_RESEARCH_TIP), "[|cffffcc00W|r]", 0) >= 0, "")
        call BeginLocalHotkeyChange()
        call TestAssertTrue("invalid letter", not QueueLocalHotkey('A1SW', -1, HOTKEY_CHAT), "")
        call TestAssertTrue("reject empty", not QueueLocalHotkey(0, 'Q', HOTKEY_CAST), "")
        call CheckKey("no side effect", 'A1SW', ABILITY_DEF_DATA_HOTKEY, 'W')
        call Apply("toggle from off", 'A418', 'J', HOTKEY_CHAT)
        call CheckKey("toggle on", 'A1C0', ABILITY_DEF_DATA_HOTKEY, 'J')
        call CheckKey("toggle off", 'A1C0', ABILITY_DEF_DATA_UNHOTKEY, 'J')
        call TestAssertTrue("off title", MHString_Find(GetAbilityStringLevelFieldById('A1C0', 1, ABILITY_LEVEL_DEF_DATA_UN_TIP), "[|cffffcc00J|r]", 0) >= 0, "")
        call Apply("axes", 'A21M', 'K', HOTKEY_CHAT)
        call CheckKey("axes separate learning", 'A21L', ABILITY_DEF_DATA_RESEARCH_HOTKEY, 'K')
        call CheckKey("melee independent", 'A21N', ABILITY_DEF_DATA_HOTKEY, 'F')
        call Apply("passive", 'P247', 'X', HOTKEY_CHAT)
        call CheckKey("passive learn", 'A086', ABILITY_DEF_DATA_RESEARCH_HOTKEY, 'X')
        call TestAssertTrue("passive no cast", GetAbilityHotkeyById('P247') != 'X', "")
        call Apply("day to night", 'A08c', 'L', HOTKEY_CHAT)
        call CheckKey("night", 'A08Q', ABILITY_DEF_DATA_HOTKEY, 'L')
        call CheckKey("fear learning", 'A08E', ABILITY_DEF_DATA_RESEARCH_HOTKEY, 'L')
        call Apply("scepter to base", 'A1UZ', 'Z', HOTKEY_CHAT)
        call CheckKey("base strike", 'A080', ABILITY_DEF_DATA_HOTKEY, 'Z')
        call Apply("second wheel", 'A43P', 'B', HOTKEY_CHAT)
        call CheckKey("throw second wheel", 'A43Q', ABILITY_DEF_DATA_HOTKEY, 'B')
        call CheckKey("first wheel unchanged", 'A2E5', ABILITY_DEF_DATA_HOTKEY, 'C')
        call TestFinish()
    endfunction

    private function Init takes nothing returns nothing
        set blockedDuringLoad = SettingsPanelBlocksGameplayInput()
        call MHGame_DisablePause(true)
        call TimerStart(CreateTimer(), 1., false, function Run)
    endfunction
endscope
