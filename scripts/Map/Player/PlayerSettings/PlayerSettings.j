
library PlayerSettingsLib requires PlayerUtils

    struct PlayerSettings extends array

        // //! textmacro PlayerSettingsTextMacro takes args
        //     $args$
        // //! endtextmacro

        //***************************************************************************
        //*
        //*  热键 Hotkeys
        //*
        //***************************************************************************

        // 技能热键
        private static integer array hotkeyList
        static method SetHotkey takes integer index, integer hotkey returns nothing
            local string  value
            local integer i

            // 同一页内移键只保存一次，学习页与施法页相互独立。
            if hotkey > 0 then
                set i = 1
                loop
                    exitwhen i > 12
                    if thistype.hotkeyList[i] == hotkey then
                        set thistype.hotkeyList[i] = -1
                    endif
                    set i = i + 1
                endloop
            endif
            set thistype.hotkeyList[index] = hotkey
            // 重新计算存档
            set i     = 1
            set value = ""
            loop
                exitwhen i > 12
                set value = value + I2S(thistype.hotkeyList[i]) + "#"
                set i = i + 1
            endloop
            
            call DzAPI_Map_SaveServerValue(GetLocalPlayer(), "SHotkey", value)
        endmethod
        static method GetHotkey takes integer index returns integer
            return thistype.hotkeyList[index]
        endmethod

        // 学习技能热键
        private static integer array learnHotkeyList
        static method SetLearnHotkey takes integer index, integer hotkey returns nothing
            local string  value
            local integer i

            // 同一页内移键只保存一次，学习页与施法页相互独立。
            if hotkey > 0 then
                set i = 1
                loop
                    exitwhen i > 12
                    if thistype.learnHotkeyList[i] == hotkey then
                        set thistype.learnHotkeyList[i] = -1
                    endif
                    set i = i + 1
                endloop
            endif
            set thistype.learnHotkeyList[index] = hotkey
            // 重新计算存档
            set i     = 1
            set value = ""
            loop
                exitwhen i > 12
                set value = value + I2S(thistype.learnHotkeyList[i]) + "#"
                set i = i + 1
            endloop
            
            call DzAPI_Map_SaveServerValue(GetLocalPlayer(), "SLearnHotkey", value)
        endmethod
        static method GetLearnHotkey takes integer index returns integer
            return thistype.learnHotkeyList[index]
        endmethod

        private static method StoreOtherHotkey takes nothing returns nothing
            local string value = ""
            set value = value + I2S(thistype.townPortalScrollHotkey) + "#"
            set value = value + I2S(thistype.glyphHotkey           ) + "#"
            call DzAPI_Map_SaveServerValue(GetLocalPlayer(), "SOtherHotkey", value)
        endmethod

        // 回城卷轴热键
        private static integer townPortalScrollHotkey = -1
        static method SetTownPortalScrollHotkey takes integer hotkey returns nothing
            set thistype.townPortalScrollHotkey = hotkey
            call thistype.StoreOtherHotkey()
        endmethod
        static method GetTownPortalScrollHotkey takes nothing returns integer
            return thistype.townPortalScrollHotkey
        endmethod

        // 防御符文热键
        private static integer glyphHotkey = -1
        static method SetGlyphHotkey takes integer hotkey returns nothing
            set thistype.glyphHotkey = hotkey
            call thistype.StoreOtherHotkey()
        endmethod
        static method GetGlyphHotkey takes nothing returns integer
            return thistype.glyphHotkey
        endmethod
        
        static method AnalysisHotkey takes nothing returns nothing
            local boolean array seenCast
            local boolean array seenLearn
            local string  hotkeyValue
            local string  learnHotkeyValue
            local string  otherHotkeyValue
            local integer i
            local integer hotkey

            set hotkeyValue      = DzAPI_Map_GetServerValue(GetLocalPlayer(), "SHotkey")
            set learnHotkeyValue = DzAPI_Map_GetServerValue(GetLocalPlayer(), "SLearnHotkey")
            set otherHotkeyValue = DzAPI_Map_GetServerValue(GetLocalPlayer(), "SOtherHotkey")

            // 兼容旧存档，忽略越界值。同页重复保留第一格，不在读档时重写服务器。
            set i = 1
            loop
                exitwhen i > 12
                set hotkey = S2I(MHString_Split(hotkeyValue, "#", i))
                if hotkey < 'A' or hotkey > 'Z' or seenCast[hotkey] then
                    set hotkey = -1
                else
                    set seenCast[hotkey] = true
                endif
                set thistype.hotkeyList[i] = hotkey
                set hotkey = S2I(MHString_Split(learnHotkeyValue, "#", i))
                if hotkey < 'A' or hotkey > 'Z' or seenLearn[hotkey] then
                    set hotkey = -1
                else
                    set seenLearn[hotkey] = true
                endif
                set thistype.learnHotkeyList[i] = hotkey
                set i = i + 1
            endloop
            set thistype.townPortalScrollHotkey = -1
            set thistype.glyphHotkey = -1
            set hotkey = S2I(MHString_Split(otherHotkeyValue, "#", 1))
            if hotkey >= 'A' and hotkey <= 'Z' and not seenCast[hotkey] and not seenLearn[hotkey] then
                set thistype.townPortalScrollHotkey = hotkey
            endif
            set hotkey = S2I(MHString_Split(otherHotkeyValue, "#", 2))
            if hotkey >= 'A' and hotkey <= 'Z' and not seenCast[hotkey] and not seenLearn[hotkey] and hotkey != thistype.townPortalScrollHotkey then
                set thistype.glyphHotkey = hotkey
            endif
        endmethod



        static integer OPTIONS_MAX_COUNT = 12

        // 启用改键系统
        static integer ENABLE_HOTKEY_SYSTEM                 = 1
        // 简化命令按钮
        static integer HIDE_COMMAND_BUTTON                  = 2
        // 双击对己施法
        static integer DOUBLE_TAP_ABILITY_TO_SELF_CAST      = 3
        // 改键仅限英雄
        static integer CHANGE_KEY_ONLY_HERO                 = 4
        // 自动选择召唤物
        static integer AUTO_SELECT_SUMMONED_UNITS           = 5
        // 传送需求Hold/Stop
        static integer TELEPORT_REQUIRES_HOLD_OR_STOP       = 6
        // Alt显示中立生物生成区域
        static integer HOLDING_ALT_SHOWS_NEUTRAL_SPAWNBOXES = 7
        // Alt显示防御塔攻击范围
        static integer HOLDING_ALT_SHOWS_TOWER_ATTACK_RANGE = 8
        // 显示按钮热键
        static integer SHOW_COMMAND_BUTTON_HOTKEY           = 9
        // 显示冷却时间
        static integer SHOW_COMMAND_BUTTON_COOLDOWN         = 10
        // 宽屏模式
        static integer ENABLE_WIDESCREEN                    = 11
        // 平视显示侧栏
        static integer HUD_SIDE_PANELS                      = 12

        private static boolean array Options [16][500]

        private boolean hotkeySystemState
        method IsSettingEnable takes integer optionIndex returns boolean
            return thistype.Options[this][optionIndex]
        endmethod
        method EnableSetting takes integer optionIndex, boolean enable returns nothing
            local string  value
            local integer i
            set thistype.Options[this][optionIndex] = enable

            if this == User.LocalId then
                // 重新计算存档
                set i     = 1
                set value = ""
                loop
                    exitwhen i > OPTIONS_MAX_COUNT
                    if thistype.Options[this][i] then
                        set value = value + "1"
                    else
                        set value = value + "0"
                    endif
                    set i = i + 1
                endloop

                call DzAPI_Map_SaveServerValue(GetLocalPlayer(), "SOptions", value)
            endif
        endmethod
        
        // 不存档
        method EnableSettingNotStore takes integer optionIndex, boolean enable returns nothing
            set thistype.Options[this][optionIndex] = enable
        endmethod

    endstruct

    private function IsPlayerPlaying takes player whichPlayer returns boolean
        return GetPlayerSlotState(whichPlayer) == PLAYER_SLOT_STATE_PLAYING and GetPlayerController(whichPlayer) == MAP_CONTROL_USER
    endfunction

    function PlayerSettingsLib_Init takes nothing returns nothing
        local integer i
        local integer j
        local string  value

        set i = 0
        loop
            exitwhen i > 15
            call PlayerSettings[i].EnableSettingNotStore(PlayerSettings.ENABLE_WIDESCREEN, true)
            call PlayerSettings[i].EnableSettingNotStore(PlayerSettings.HUD_SIDE_PANELS  , true)
            set i = i + 1
        endloop

        set i = 1
        loop
            exitwhen i > 15

            if IsPlayerPlaying(Player(i)) then
                // 默认开启的选项
                call PlayerSettings[i].EnableSettingNotStore(PlayerSettings.HIDE_COMMAND_BUTTON,                  true)
                call PlayerSettings[i].EnableSettingNotStore(PlayerSettings.DOUBLE_TAP_ABILITY_TO_SELF_CAST,      true)
                call PlayerSettings[i].EnableSettingNotStore(PlayerSettings.AUTO_SELECT_SUMMONED_UNITS,           true)
                call PlayerSettings[i].EnableSettingNotStore(PlayerSettings.TELEPORT_REQUIRES_HOLD_OR_STOP,       true)
                call PlayerSettings[i].EnableSettingNotStore(PlayerSettings.HOLDING_ALT_SHOWS_NEUTRAL_SPAWNBOXES, true)
                call PlayerSettings[i].EnableSettingNotStore(PlayerSettings.HOLDING_ALT_SHOWS_TOWER_ATTACK_RANGE, true)
                call PlayerSettings[i].EnableSettingNotStore(PlayerSettings.SHOW_COMMAND_BUTTON_HOTKEY          , true)
                call PlayerSettings[i].EnableSettingNotStore(PlayerSettings.SHOW_COMMAND_BUTTON_COOLDOWN        , true)
                call PlayerSettings[i].EnableSettingNotStore(PlayerSettings.ENABLE_WIDESCREEN                   , true)
                call PlayerSettings[i].EnableSettingNotStore(PlayerSettings.HUD_SIDE_PANELS                     , true)

                set value = DzAPI_Map_GetServerValue(Player(i), "SOptions")
                if StringLength(value) > 0 then
                    set j = 1
                    loop
                        exitwhen j > PlayerSettings.OPTIONS_MAX_COUNT or j > StringLength(value)
                        if S2I(SubString(value, j - 1, j)) == 1 then
                            call PlayerSettings[i].EnableSettingNotStore(j, true)
                        else
                            call PlayerSettings[i].EnableSettingNotStore(j, false)
                        endif
                        set j = j + 1
                    endloop
                endif
            endif

            set i = i + 1
        endloop


	    call ExecuteFunc("DoubleTapAbilityToSelfCast_Init")
        call ExecuteFunc("HotkeysSystem_Init")
        // 热键初始化
        call PlayerSettings.AnalysisHotkey()
    endfunction

endlibrary
