
library OptionsPanelHandler requires OptionsPanelFrame, PlayerSettingsLib, WidescreenSystem
    
    // 同步事件
    private function CheckBoxOnClickSync takes nothing returns nothing
        local Frame   frame = Frame.GetTriggerFrame()
        local integer index = GetSettingsPanelCheckBoxIndex(frame)
        local User    pid   = User[Frame.GetTriggerPlayer()]

        local Frame   highlight = GetSettingsPanelCheckBoxHighLightByIndex(index)
        local boolean enabled   = not PlayerSettings[pid].IsSettingEnable(index)

        call PlayerSettings[pid].EnableSetting(index, enabled)
        if pid == User.LocalId then
            call highlight.SetVisible(enabled)

            if index == PlayerSettings.SHOW_COMMAND_BUTTON_HOTKEY then
                call MHUI_EnableDrawAbilsHotkey(enabled)
            elseif index == PlayerSettings.ENABLE_WIDESCREEN then
                call WidescreenSystem_SetEnabled(enabled)
            elseif index == PlayerSettings.HUD_SIDE_PANELS then
                call WidescreenSystem_SetHudSidePanelsEnabled(enabled)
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
    

    function OptionsPanelHandler_Init takes nothing returns nothing
        call SetCheckBoxData(PlayerSettings.AUTO_SELECT_SUMMONED_UNITS, "自动选择召唤物", /*
        */ "开启后使用召唤类技能(包括镜像)将会自动选取被召唤单位。")

        call SetCheckBoxData(PlayerSettings.DOUBLE_TAP_ABILITY_TO_SELF_CAST, "双击对己施法", /*
        */ "开启后快速双击技能快捷键将对自己释放技能。")

        call SetCheckBoxData(PlayerSettings.TELEPORT_REQUIRES_HOLD_OR_STOP, "传送时选中能量圈", /*
        */ "开启后使用回城卷轴时会额外选中自己的能量圈，防止右键点击取消传送。")

        call SetCheckBoxData(PlayerSettings.SHOW_COMMAND_BUTTON_COOLDOWN  , "显示技能冷却时间", /*
        */ "开启后会显示物品和技能栏的剩余冷却时间。")

        call SetCheckBoxData(PlayerSettings.HOLDING_ALT_SHOWS_NEUTRAL_SPAWNBOXES, "按住ALT键显示野怪刷新范围", /*
        */ "按住ALT键会显示中立生物的刷新范围。")

        call SetCheckBoxData(PlayerSettings.HOLDING_ALT_SHOWS_TOWER_ATTACK_RANGE, "按住ALT键显示防御塔攻击范围", /*
        */ "按住ALT键会显示防御塔的攻击范围。")

        call SetCheckBoxData(PlayerSettings.ENABLE_WIDESCREEN, "宽屏模式", /*
        */ "开启后启用16:9/21:9宽屏视野与界面自适应缩放，关闭则退回4:3视图。(若外部已加载独立宽屏插件则由外部插件接管)")

        call SetCheckBoxData(PlayerSettings.HUD_SIDE_PANELS, "平视显示侧栏", /*
        */ "在这里开关平视显示侧栏。开启时显示底部两侧装饰侧栏，关闭时隐藏侧栏并允许点击侧翼世界区域。")
    endfunction

endlibrary

