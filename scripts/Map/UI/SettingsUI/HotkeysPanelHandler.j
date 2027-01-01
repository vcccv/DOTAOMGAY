
library HotkeysPanelHandler requires HotkeysPanelFrame, TownPortalScrollHandler, PlayerSettingsLib, UnitInfoUpdate

    globals
        private constant integer CHANGE_STATE_NONE                      = 0
        private constant integer CHANGE_STATE_HOTKEY                    = 1
        private constant integer CHANGE_STATE_LEARN_HOTKEY              = 2
        private constant integer CHANGE_STATE_TOWN_PORTAL_SCROLL_HOTKEY = 3
        private constant integer CHANGE_STATE_GLYPH_HOTKEY              = 4


        private integer ChangeHotKeyState = CHANGE_STATE_NONE
        private Frame   FocusFrame

        private integer array FrameIndex

    endglobals

    function SetTownPortalScrollHotkey takes integer hotkey returns nothing
        call SetSettingsPanelTownPortalScrollHotkeyButtonHotkey(hotkey)
        call SetTownPortalScrollButtonHotkey(hotkey)
        call PlayerSettings.SetTownPortalScrollHotkey(hotkey)
    endfunction

    function SetGlyphHotkey takes integer hotkey returns nothing
        call SetSettingsPanelGlyphHotkeyButtonHotkey(hotkey)
        call SetGlyphButtonHotkey(hotkey)
        call PlayerSettings.SetGlyphHotkey(hotkey)
    endfunction

    private function EnableAllHotkeyButton takes boolean enable returns nothing
        local integer i

        set i = 1
        loop
            exitwhen i > 12
            call GetSettingsPanelHotkeyButton(i, false).SetEnable(enable)
            call GetSettingsPanelHotkeyButton(i, true ).SetEnable(enable)
            set i = i + 1
        endloop

        call SetSettingsPanelTownPortalScrollHotkeyButtonState(enable)
        call SetSettingsPanelGlyphHotkeyButtonState(enable)
    endfunction

    function HotkeysPanelButtonOnClickASync takes nothing returns nothing
        local Frame   frame = Frame.GetTriggerFrame()

        call EnableAllHotkeyButton(false)
        call MHUI_PlayNativeSound("GlueScreenClick")

        set ChangeHotKeyState = CHANGE_STATE_HOTKEY
        set FocusFrame        = frame
    endfunction

    function HotkeysPanelLearnButtonOnClickASync takes nothing returns nothing
        local Frame   frame = Frame.GetTriggerFrame()

        call EnableAllHotkeyButton(false)
        call MHUI_PlayNativeSound("GlueScreenClick")

        set ChangeHotKeyState = CHANGE_STATE_LEARN_HOTKEY
        set FocusFrame        = frame
    endfunction

    function HotkeysPanelTownPortalScrollHotkeyOnClickASync takes nothing returns nothing
        local Frame   frame = Frame.GetTriggerFrame()

        call EnableAllHotkeyButton(false)

        set ChangeHotKeyState = CHANGE_STATE_TOWN_PORTAL_SCROLL_HOTKEY
        set FocusFrame        = frame
    endfunction
    
    function HotkeysPanelGlyphHotkeyOnClickASync takes nothing returns nothing
        local Frame   frame = Frame.GetTriggerFrame()

        call EnableAllHotkeyButton(false)

        set ChangeHotKeyState = CHANGE_STATE_GLYPH_HOTKEY
        set FocusFrame        = frame
    endfunction

    // Esc、退出和切页只取消录入，Del/Backspace 才明确移除当前覆盖。
    function CancelLocalHotkeyInput takes nothing returns nothing
        if ChangeHotKeyState != CHANGE_STATE_NONE then
            call EnableAllHotkeyButton(true)
            set FocusFrame = 0
            set ChangeHotKeyState = CHANGE_STATE_NONE
        endif
    endfunction

    private function DrawBindings takes nothing returns nothing
        local integer i = 1
        loop
            exitwhen i > 12
            call GetSettingsPanelHotkeyButton(i, false).SetText(SettingsHotkeyLabel(PlayerSettings.GetHotkey(i)))
            call GetSettingsPanelHotkeyButton(i, true).SetText(SettingsHotkeyLabel(PlayerSettings.GetLearnHotkey(i)))
            set i = i + 1
        endloop
    endfunction

    private function IsSpecialConflict takes integer value returns boolean
        local integer i = 1
        if value == -1 then
            return false
        endif
        if ChangeHotKeyState != CHANGE_STATE_TOWN_PORTAL_SCROLL_HOTKEY and value == PlayerSettings.GetTownPortalScrollHotkey() then
            return true
        endif
        if ChangeHotKeyState != CHANGE_STATE_GLYPH_HOTKEY and value == PlayerSettings.GetGlyphHotkey() then
            return true
        endif
        if ChangeHotKeyState == CHANGE_STATE_TOWN_PORTAL_SCROLL_HOTKEY or ChangeHotKeyState == CHANGE_STATE_GLYPH_HOTKEY then
            loop
                exitwhen i > 12
                if PlayerSettings.GetHotkey(i) == value or PlayerSettings.GetLearnHotkey(i) == value then
                    return true
                endif
                set i = i + 1
            endloop
        endif
        return false
    endfunction

    public function OnKeyDownASync takes integer pressedKey returns boolean
        if ChangeHotKeyState == CHANGE_STATE_NONE then
            return true
        endif
        call MHEvent_SetKey(-1)
        if pressedKey == OSKEY_ESCAPE then
            call CancelLocalHotkeyInput()
            return false
        endif
        if pressedKey == OSKEY_DELETE or pressedKey == OSKEY_BACKSPACE then
            set pressedKey = -1
        elseif pressedKey < 'A' or pressedKey > 'Z' then
            call SendErrorMessage("请按 A～Z，Del 清空，Esc 取消。")
            return false
        endif
        if IsSpecialConflict(pressedKey) then
            call SendErrorMessage("回城和防御符文需要独立的按键。请换一个字母或按 Esc 取消。")
            return false
        endif
        if ChangeHotKeyState == CHANGE_STATE_HOTKEY then
            call PlayerSettings.SetHotkey(FrameIndex[FocusFrame], pressedKey)
        elseif ChangeHotKeyState == CHANGE_STATE_LEARN_HOTKEY then
            call PlayerSettings.SetLearnHotkey(FrameIndex[FocusFrame], pressedKey)
        elseif ChangeHotKeyState == CHANGE_STATE_TOWN_PORTAL_SCROLL_HOTKEY then
            call SetTownPortalScrollHotkey(pressedKey)
        elseif ChangeHotKeyState == CHANGE_STATE_GLYPH_HOTKEY then
            call SetGlyphHotkey(pressedKey)
        endif
        call CancelLocalHotkeyInput()
        call DrawBindings()
        call RefreshLocalCommandHotkeys()
        return false
    endfunction

    // 同步事件
    private function CheckBoxOnClickSync takes nothing returns nothing
        local Frame   frame = Frame.GetTriggerFrame()
        local integer index = GetSettingsPanelCheckBoxIndex(frame)
        local User    pid   = User[Frame.GetTriggerPlayer()]

        local Frame   highlight = GetSettingsPanelCheckBoxHighLightByIndex(index)

        call PlayerSettings[pid].EnableSetting(index, not PlayerSettings[pid].IsSettingEnable(index))
        if pid == User.LocalId then
            call highlight.SetVisible(PlayerSettings[pid].IsSettingEnable(index))
            if index == PlayerSettings.SHOW_COMMAND_BUTTON_HOTKEY then
                call MHUI_EnableDrawAbilsHotkey(PlayerSettings[pid].IsSettingEnable(index))
            elseif index == PlayerSettings.ENABLE_HOTKEY_SYSTEM or index == PlayerSettings.CHANGE_KEY_ONLY_HERO then
                call RefreshLocalCommandHotkeys()
            endif
        endif
    endfunction

    // 异步事件
    private function CheckBoxOnClickASync takes nothing returns boolean
        local Frame   frame = Frame.GetTriggerFrame()
        local integer index = GetSettingsPanelCheckBoxIndex(frame)

        local Frame   highlight = GetSettingsPanelCheckBoxHighLightByIndex(index)


        call highlight.SetVisible(not highlight.IsVisible())
        return true
    endfunction

    private function SetCheckBoxData takes integer index, string tip, string ubertip returns nothing
        call SettingsPanelCheckBoxSetTextByIndex(index, tip)
        call SettingsPanelCheckBoxSetActivatByIndex(index, PlayerSettings[User.LocalId].IsSettingEnable(index))
        call SettingsPanelCheckBoxSetTooltipByIndex(index, tip, ubertip)
        
        call GetSettingsPanelCheckBoxByIndex(index).RegisterEventByCode(EVENT_ID_FRAME_MOUSE_CLICK, function CheckBoxOnClickASync, false)
        call GetSettingsPanelCheckBoxByIndex(index).RegisterEventByCode(EVENT_ID_FRAME_MOUSE_CLICK, function CheckBoxOnClickSync , true)
    endfunction
    
    function HotkeysPanelHandler_Init takes nothing returns nothing
        local integer i
        local Frame   frame

        set i = 1
        loop
            exitwhen i > 12
            
            set frame = GetSettingsPanelHotkeyButton(i, false)
            set FrameIndex[frame] = i
            call frame.RegisterEventByCode(EVENT_ID_FRAME_MOUSE_CLICK, function HotkeysPanelButtonOnClickASync, false)
            call frame.SetText(SettingsHotkeyLabel(PlayerSettings.GetHotkey(i)))

            set frame = GetSettingsPanelHotkeyButton(i, true )
            set FrameIndex[frame] = i
            call frame.RegisterEventByCode(EVENT_ID_FRAME_MOUSE_CLICK, function HotkeysPanelLearnButtonOnClickASync, false)
            call frame.SetText(SettingsHotkeyLabel(PlayerSettings.GetLearnHotkey(i)))

            set i = i + 1
        endloop

        call GetSettingsPanelTownPortalScrollHotkeyButton().RegisterEventByCode(EVENT_ID_FRAME_MOUSE_CLICK, function HotkeysPanelTownPortalScrollHotkeyOnClickASync, false)
        call GetSettingsPanelGlyphHotkeyButton().RegisterEventByCode(EVENT_ID_FRAME_MOUSE_CLICK, function HotkeysPanelGlyphHotkeyOnClickASync, false)

        call SetSettingsPanelTownPortalScrollHotkeyButtonHotkey(PlayerSettings.GetTownPortalScrollHotkey())
        call SetTownPortalScrollButtonHotkey(PlayerSettings.GetTownPortalScrollHotkey())

        call SetSettingsPanelGlyphHotkeyButtonHotkey(PlayerSettings.GetGlyphHotkey())
        call SetGlyphButtonHotkey(PlayerSettings.GetGlyphHotkey())

        call MHUI_EnableDrawAbilsHotkey(PlayerSettings[User.LocalId].IsSettingEnable(PlayerSettings.SHOW_COMMAND_BUTTON_HOTKEY))
        // 复选框
        call SetCheckBoxData(PlayerSettings.ENABLE_HOTKEY_SYSTEM           , "启用改键系统", /*
        */ "固定格优先。按 A～Z 设置，Esc 取消，Del 或退格清空。清空或停用后恢复本局改键，没有改过则用地图默认。商店的固定格是额外购买键，商品提示保留默认键。")

        call SetCheckBoxData(PlayerSettings.HIDE_COMMAND_BUTTON            , "简化命令按钮", /*
        */ "隐藏除了攻击以外的基础命令按钮，增加可用的命令按钮数量。")

        //call SetCheckBoxData(PlayerSettings.DOUBLE_TAP_ABILITY_TO_SELF_CAST, "双击对己施法", /*
        //*/ "开启后快速双击技能快捷键将对自己释放技能。")

        call SetCheckBoxData(PlayerSettings.CHANGE_KEY_ONLY_HERO           , "改键仅限英雄", /*
        */ "开启后改键系统仅对英雄单位生效。")
        
        call SetCheckBoxData(PlayerSettings.SHOW_COMMAND_BUTTON_HOTKEY     , "显示按钮热键", /*
        */ "开启后显示命令按钮热键在按钮左上方。")
        
    endfunction

endlibrary
