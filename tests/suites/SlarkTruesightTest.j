// 自动化安全测试套件：小鱼人无法反隐 (UnitLimitation.j + MemoryUtils.j + Game.dll 1.27a)
// 覆盖 T0~T9 共 10 组真实施法与高危边界场景，直接断言引擎底层 CDetectedData / CSharedVisionData / Locust 0x08000000 计数与标记位。

scope SlarkTruesightTest initializer Init

    globals
        private timer   TestTimer
        private integer TestStep = 0

        private player  P_SLARK
        private player  P_ENEMY_A
        private player  P_ENEMY_B
        private integer PID_A
        private integer PID_B

        private unit    U_TARGET = null
        private unit    U_CASTER_A = null
        private unit    U_CASTER_B = null

        private real    TEST_X = 0.0
        private real    TEST_Y = 0.0
        private trigger DustEffectTrig = null
        private boolean DustProbeActive = false
    endglobals

    private function Bool2Str takes boolean b returns string
        if b then
            return "1"
        endif
        return "0"
    endfunction

    private function DumpCounters takes string tag, unit u returns nothing
        local integer det1A = TestGetDetectedCount1(u, PID_A)
        local integer det2A = TestGetDetectedCount2(u, PID_A)
        local integer visA  = GetUnitSharedVisionCount(u, PID_A)
        local integer det1B = TestGetDetectedCount1(u, PID_B)
        local integer det2B = TestGetDetectedCount2(u, PID_B)
        local integer visB  = GetUnitSharedVisionCount(u, PID_B)
        local integer bit08 = TestGetLocust0x08Bit(u)
        call TestLog("  [MEM] " + tag + " | A(d1=" + I2S(det1A) + ",d2=" + I2S(det2A) + ",v=" + I2S(visA) + ") B(d1=" + I2S(det1B) + ",d2=" + I2S(det2B) + ",v=" + I2S(visB) + ") bit08=" + I2S(bit08) + " visA=" + Bool2Str(IsUnitVisible(u, P_ENEMY_A)) + " visB=" + Bool2Str(IsUnitVisible(u, P_ENEMY_B)))
    endfunction

    private function OnDustSpellEffectProbe takes nothing returns boolean
        local ability abil
        local integer pBuff
        local integer buffOwner
        if DustProbeActive and GetSpellAbilityId() == 'AItb' and U_TARGET != null then
            set abil = MHUnit_GetAbility(U_TARGET, 'Bdet', false)
            set pBuff = ConvertHandle(abil)
            if pBuff != 0 then
                set buffOwner = ReadRealMemory(pBuff + 0xCC)
            else
                set buffOwner = -999
            endif
            call TestLog("  [PROBE_IN_SPELL_EFFECT] casterPid=" + I2S(GetPlayerId(GetOwningPlayer(GetTriggerUnit()))) + " hasBdet=" + I2S(GetUnitAbilityLevel(U_TARGET, 'Bdet')) + " pBuff=" + MHMath_ToHex(pBuff) + " pBuff+0xCC=" + I2S(buffOwner))
            call DumpCounters("T10.inside_SPELL_EFFECT", U_TARGET)
            set abil = null
        endif
        return false
    endfunction

    private function ResetTargetUnit takes boolean withInvis returns nothing
        if U_TARGET != null then
            call RemoveUnit(U_TARGET)
            set U_TARGET = null
        endif
        set U_TARGET = CreateUnit(P_SLARK, 'H071', TEST_X, TEST_Y, 0.0)
        call SetUnitState(U_TARGET, UNIT_STATE_LIFE, 9999.0)
        call SetUnitMoveSpeed(U_TARGET, 0.0)
        call UnitAddAbility(U_TARGET, 'Abun') // 禁止自动普攻破隐
        if withInvis then
            call UnitAddAbility(U_TARGET, 'A1HW') // 小鱼人真实 0.01s 渐隐技能
        endif
    endfunction

    private function ResetCasters takes nothing returns nothing
        if U_CASTER_A != null then
            call RemoveUnit(U_CASTER_A)
        endif
        if U_CASTER_B != null then
            call RemoveUnit(U_CASTER_B)
        endif
        // 使用本图标准 1000 蓝零前摇施法马甲 e00E
        set U_CASTER_A = CreateUnit(P_ENEMY_A, 'e00E', TEST_X, TEST_Y, 0.0)
        set U_CASTER_B = CreateUnit(P_ENEMY_B, 'e00E', TEST_X, TEST_Y, 0.0)
        call SetUnitState(U_CASTER_A, UNIT_STATE_MANA, 1000.0)
        call SetUnitState(U_CASTER_B, UNIT_STATE_MANA, 1000.0)
        call UnitAddAbility(U_CASTER_A, 'AItb')
        call UnitAddAbility(U_CASTER_A, 'A03W')
        call UnitAddAbility(U_CASTER_A, 'A2K3')
        call UnitAddAbility(U_CASTER_B, 'AItb')
        call UnitAddAbility(U_CASTER_B, 'A03W')
        call UnitAddAbility(U_CASTER_B, 'A2K3')
        call MHAbility_SetLevelDefDataReal('A03W', 1, ABILITY_LEVEL_DEF_DATA_NORMAL_DUR, 20.0)
        call MHAbility_SetLevelDefDataReal('A03W', 1, ABILITY_LEVEL_DEF_DATA_HERO_DUR, 20.0)
        call MHAbility_SetLevelDefDataReal('A2K3', 1, ABILITY_LEVEL_DEF_DATA_NORMAL_DUR, 20.0)
        call MHAbility_SetLevelDefDataReal('A2K3', 1, ABILITY_LEVEL_DEF_DATA_HERO_DUR, 20.0)
    endfunction

    private function OnTestTick takes nothing returns nothing
        local integer detObj
        local integer visObj
        local boolean ord

        set TestStep = TestStep + 1

        // ============================================================
        // STEP 1: T0 + T1 + T2 — 底层计数器自检 + 空指针防御 + 非法参数/下溢防御
        // ============================================================
        if TestStep == 1 then
            call TestLog("=== [T0] Low-level GetUnitDetectedData / GetUnitSharedVisionData self-check ===")
            call ResetTargetUnit(false)
            call TestAssertEqInt("T0.init_det_null", GetUnitDetectedData(U_TARGET), 0, "fresh unit detObj==0")
            call TestAssertEqInt("T0.init_vis_null", GetUnitSharedVisionData(U_TARGET), 0, "fresh unit visObj==0")
            call UnitShareInvisVision(U_TARGET, P_ENEMY_A, 1)
            call UnitShareVisionEx(U_TARGET, P_ENEMY_A)
            call DumpCounters("T0.after_direct_share", U_TARGET)
            call TestAssertTrue("T0.det_obj_created", GetUnitDetectedData(U_TARGET) != 0, "CDetectedData created")
            call TestAssertEqInt("T0.det1_is_1", TestGetDetectedCount1(U_TARGET, PID_A), 1, "det1[A]==1")
            call TestAssertTrue("T0.vis_obj_created", GetUnitSharedVisionData(U_TARGET) != 0, "CSharedVisionData created")
            call TestAssertEqInt("T0.vis_is_1", GetUnitSharedVisionCount(U_TARGET, PID_A), 1, "vis[A]==1")
            call UnitUnShareInvisVision(U_TARGET, P_ENEMY_A, 1)
            call UnitUnShareVisionEx(U_TARGET, P_ENEMY_A)
            call UnitUnShareVisionEx(U_TARGET, P_ENEMY_A) // 故意多减一次，验证下溢拦截！
            call TestAssertEqInt("T0.det1_back_0", TestGetDetectedCount1(U_TARGET, PID_A), 0, "det1[A]==0")
            call TestAssertEqInt("T0.vis_clamped_0", GetUnitSharedVisionCount(U_TARGET, PID_A), 0, "vis[A]==0 (no -1 underflow)")

            call TestLog("=== [T1] Null CDetectedData / CSharedVisionData crash guard ===")
            call ResetTargetUnit(false)
            set detObj = GetUnitDetectedData(U_TARGET)
            set visObj = GetUnitSharedVisionData(U_TARGET)
            call TestAssertEqInt("T1.fresh_det_null", detObj, 0, "fresh unit has no CDetectedData")
            call TestAssertEqInt("T1.fresh_vis_null", visObj, 0, "fresh unit has no CSharedVisionData")
            call UnitUnShareInvisVision(U_TARGET, P_ENEMY_A, -1)
            call UnitUnShareVisionEx(U_TARGET, P_ENEMY_A)
            call TestAssertEqInt("T1.survive_unshare_on_null", GetUnitSharedVisionCount(U_TARGET, PID_A), 0, "no crash, count stays 0")

            call TestLog("=== [T2] Null player / underflow DecTruesight guard ===")
            call UnitShareInvisVision(U_TARGET, null, -1)
            call UnitUnShareInvisVision(U_TARGET, null, -1)
            call UnitShareVisionEx(U_TARGET, null)
            call UnitUnShareVisionEx(U_TARGET, null)
            call UnitDecTruesightImmunityCount(U_TARGET)
            call UnitDecTruesightImmunityCount(U_TARGET)
            call TestAssertTrue("T2.dec_underflow_clamped", not IsUnitTruesightImmunity(U_TARGET), "immunity stays false")
            call UnitIncTruesightImmunityCount(U_TARGET)
            call TestAssertTrue("T2.inc_after_underflow_works", IsUnitTruesightImmunity(U_TARGET), "count cleanly goes 0->1")
            call UnitDecTruesightImmunityCount(U_TARGET)
            call TestAssertTrue("T2.dec_back_to_zero", not IsUnitTruesightImmunity(U_TARGET), "count returns 0")

        // ============================================================
        // STEP 2~5: T3 — 隐身单位('A1HW') + 撒粉('AItb'/'Bdet') 完整生命周期
        // ============================================================
        elseif TestStep == 2 then
            call TestLog("=== [T3] Invis('A1HW') + Dust of Appearance ('AItb'/'Bdet') lifecycle ===")
            call ResetTargetUnit(true)
            call ResetCasters()
            // 先等 0.4s 让 A1HW 完成 0.01s 渐隐

        elseif TestStep == 3 then
            call DumpCounters("T3.invis_before_dust", U_TARGET)
            call TestAssertTrue("T3.initially_invis", not IsUnitVisible(U_TARGET, P_ENEMY_A), "invisible before dust")
            set ord = IssueImmediateOrderById(U_CASTER_A, 852625)
            call TestLog("  [ORDER] T3.dust_order=" + Bool2Str(ord))

        elseif TestStep == 4 then
            call DumpCounters("T3.after_dust", U_TARGET)
            call TestAssertTrue("T3.has_Bdet", GetUnitAbilityLevel(U_TARGET, 'Bdet') > 0, "Bdet applied")
            call TestAssertTrue("T3.det_before_ult", TestGetDetectedCount1(U_TARGET, PID_A) > 0 or TestGetDetectedCount2(U_TARGET, PID_A) > 0, "detected after dust")
            call TestAssertTrue("T3.visible_after_dust", IsUnitVisible(U_TARGET, P_ENEMY_A), "revealed by dust")
            call UnitIncTruesightImmunityCount(U_TARGET)
            call DumpCounters("T3.during_ult", U_TARGET)
            call TestAssertEqInt("T3.det1_during_ult", TestGetDetectedCount1(U_TARGET, PID_A), 0, "det1[A]==0 during ult")
            call TestAssertEqInt("T3.det2_during_ult", TestGetDetectedCount2(U_TARGET, PID_A), 0, "det2[A]==0 during ult")
            call TestAssertEqInt("T3.bit08_during_ult", TestGetLocust0x08Bit(U_TARGET), 1, "0x08000000 set")
            call TestAssertTrue("T3.invis_during_ult", not IsUnitVisible(U_TARGET, P_ENEMY_A), "hidden from enemy A during ult")

        elseif TestStep == 5 then
            call UnitDecTruesightImmunityCount(U_TARGET)
            call DumpCounters("T3.after_ult_end", U_TARGET)
            call TestAssertTrue("T3.det_restored_after_ult", TestGetDetectedCount1(U_TARGET, PID_A) > 0 or TestGetDetectedCount2(U_TARGET, PID_A) > 0, "detection restored after ult")
            call TestAssertEqInt("T3.bit08_cleared", TestGetLocust0x08Bit(U_TARGET), 0, "0x08000000 cleared")
            call UnitRemoveAbility(U_TARGET, 'Bdet')
            call DumpCounters("T3.after_Bdet_removed", U_TARGET)
            call TestAssertEqInt("T3.det1_zero_final", TestGetDetectedCount1(U_TARGET, PID_A), 0, "det1[A]==0 final")
            call TestAssertEqInt("T3.det2_zero_final", TestGetDetectedCount2(U_TARGET, PID_A), 0, "det2[A]==0 final")

        // ============================================================
        // STEP 6~8: T4 — 大招期间被精灵火 ('A03W'/'B029') & 撒粉 ('AItb'/'Bdet') 命中（实测 OnAbilityAdd 时序！）
        // ============================================================
        elseif TestStep == 6 then
            call TestLog("=== [T4] Faerie Fire & Dust applied DURING Shadow Dance (OnAbilityAdd timing check) ===")
            call ResetTargetUnit(false)
            call ResetCasters()
            call UnitIncTruesightImmunityCount(U_TARGET)
            set ord = IssueTargetOrderById(U_CASTER_A, 852149, U_TARGET)
            call TestLog("  [ORDER] T4.faeriefire_order=" + Bool2Str(ord))
            set ord = IssueImmediateOrderById(U_CASTER_B, 852625)
            call TestLog("  [ORDER] T4.dust_B_order=" + Bool2Str(ord))

        elseif TestStep == 7 then
            call DumpCounters("T4.B029_Bdet_added_during_ult", U_TARGET)
            call TestAssertTrue("T4.has_B029", GetUnitAbilityLevel(U_TARGET, 'B029') > 0, "B029(Bfae) applied during ult")
            call TestAssertTrue("T4.has_Bdet", GetUnitAbilityLevel(U_TARGET, 'Bdet') > 0, "Bdet applied during ult")
            call TestAssertEqInt("T4.vis_during_ult", GetUnitSharedVisionCount(U_TARGET, PID_A), 0, "vis[A] suppressed during ult")
            call TestAssertEqInt("T4.det1_A_during_ult", TestGetDetectedCount1(U_TARGET, PID_A), 0, "det1[A] suppressed during ult")
            call TestAssertEqInt("T4.det2_A_during_ult", TestGetDetectedCount2(U_TARGET, PID_A), 0, "det2[A] suppressed during ult")
            call TestAssertEqInt("T4.det1_B_during_ult", TestGetDetectedCount1(U_TARGET, PID_B), 0, "det1[B] suppressed during ult")
            call TestAssertEqInt("T4.det2_B_during_ult", TestGetDetectedCount2(U_TARGET, PID_B), 0, "det2[B] suppressed during ult")

        elseif TestStep == 8 then
            call UnitDecTruesightImmunityCount(U_TARGET)
            call DumpCounters("T4.after_ult_end", U_TARGET)
            call TestAssertEqInt("T4.vis_restored", GetUnitSharedVisionCount(U_TARGET, PID_A), 1, "vis[A]==1 after ult")
            call TestAssertTrue("T4.det_B_restored", TestGetDetectedCount1(U_TARGET, PID_B) > 0 or TestGetDetectedCount2(U_TARGET, PID_B) > 0, "dust B restored after ult")
            call UnitRemoveAbility(U_TARGET, 'B029')
            call UnitRemoveAbility(U_TARGET, 'Bdet')
            call DumpCounters("T4.after_removed", U_TARGET)
            call TestAssertEqInt("T4.vis_zero_final", GetUnitSharedVisionCount(U_TARGET, PID_A), 0, "vis[A]==0 final")
            call TestAssertEqInt("T4.det1_A_zero_final", TestGetDetectedCount1(U_TARGET, PID_A), 0, "det1[A]==0 final")
            call TestAssertEqInt("T4.det2_A_zero_final", TestGetDetectedCount2(U_TARGET, PID_A), 0, "det2[A]==0 final")
            call TestAssertEqInt("T4.det1_B_zero_final", TestGetDetectedCount1(U_TARGET, PID_B), 0, "det1[B]==0 final")
            call TestAssertEqInt("T4.det2_B_zero_final", TestGetDetectedCount2(U_TARGET, PID_B), 0, "det2[B]==0 final")

        // ============================================================
        // STEP 9~12: T5 — 中高危 #3 回归：A 放精灵火 -> 开大 -> B 刷新精灵火 -> 关大 -> 移除
        // ============================================================
        elseif TestStep == 9 then
            call TestLog("=== [T5] Cross-player buff refresh during ult (A->ult->B refresh->end->remove) ===")
            call ResetTargetUnit(false)
            call ResetCasters()
            set ord = IssueTargetOrderById(U_CASTER_A, 852149, U_TARGET)
            call TestLog("  [ORDER] T5.A_faeriefire=" + Bool2Str(ord))

        elseif TestStep == 10 then
            call DumpCounters("T5.after_A_Bfae", U_TARGET)
            call TestAssertEqInt("T5.A_vis_before_ult", GetUnitSharedVisionCount(U_TARGET, PID_A), 1, "vis[A]==1")
            call UnitIncTruesightImmunityCount(U_TARGET)
            call DumpCounters("T5.during_ult_before_B", U_TARGET)
            call TestAssertEqInt("T5.A_vis_suppressed", GetUnitSharedVisionCount(U_TARGET, PID_A), 0, "vis[A]==0")
            set ord = IssueTargetOrderById(U_CASTER_B, 852149, U_TARGET)
            call TestLog("  [ORDER] T5.B_refresh_faeriefire=" + Bool2Str(ord))

        elseif TestStep == 11 then
            call DumpCounters("T5.after_B_refresh_during_ult", U_TARGET)
            call UnitDecTruesightImmunityCount(U_TARGET)
            call DumpCounters("T5.after_ult_end", U_TARGET)
            call UnitRemoveAbility(U_TARGET, 'B029')

        elseif TestStep == 12 then
            call DumpCounters("T5.after_Bfae_removed_final", U_TARGET)
            call TestAssertEqInt("T5.final_A_vis_zero", GetUnitSharedVisionCount(U_TARGET, PID_A), 0, "A vis healed to 0 (no -1 underflow)")
            call TestAssertEqInt("T5.final_B_vis_zero", GetUnitSharedVisionCount(U_TARGET, PID_B), 0, "B vis cleanly 0 (no permanent reveal)")
            call TestAssertEqInt("T5.final_A_det1_zero", TestGetDetectedCount1(U_TARGET, PID_A), 0, "A det1 cleanly 0 (no +1 leak)")
            call TestAssertEqInt("T5.final_B_det1_zero", TestGetDetectedCount1(U_TARGET, PID_B), 0, "B det1 cleanly 0 (no permanent reveal)")
            call TestAssertEqInt("T5.final_A_det2_zero", TestGetDetectedCount2(U_TARGET, PID_A), 0, "A det2 cleanly 0")
            call TestAssertEqInt("T5.final_B_det2_zero", TestGetDetectedCount2(U_TARGET, PID_B), 0, "B det2 cleanly 0")

        // ============================================================
        // STEP 13~15: T6 — 大招期间 Buff 被驱散/移除 (OnAbilityRemove 记账守恒)
        // ============================================================
        elseif TestStep == 13 then
            call TestLog("=== [T6] Buff dispelled/removed DURING ult ===")
            call ResetTargetUnit(false)
            call ResetCasters()
            set ord = IssueTargetOrderById(U_CASTER_A, 852149, U_TARGET)
            call TestLog("  [ORDER] T6.faeriefire=" + Bool2Str(ord))

        elseif TestStep == 14 then
            call UnitIncTruesightImmunityCount(U_TARGET)
            call UnitRemoveAbility(U_TARGET, 'B029')
            call DumpCounters("T6.after_dispel_during_ult", U_TARGET)
            call UnitDecTruesightImmunityCount(U_TARGET)

        elseif TestStep == 15 then
            call DumpCounters("T6.after_ult_end", U_TARGET)
            call TestAssertEqInt("T6.vis_zero", GetUnitSharedVisionCount(U_TARGET, PID_A), 0, "vis[A]==0")
            call TestAssertEqInt("T6.det1_zero", TestGetDetectedCount1(U_TARGET, PID_A), 0, "det1[A]==0")
            call TestAssertEqInt("T6.det2_zero", TestGetDetectedCount2(U_TARGET, PID_A), 0, "det2[A]==0")

        // ============================================================
        // STEP 16~18: T7 — 嵌套重叠触发 (0->1->2->1->0) + 缠绕 ('A0A0'/'BEer')
        // ============================================================
        elseif TestStep == 16 then
            call TestLog("=== [T7] Nested TruesightImmunity (0->1->2->1->0) + Entangling Roots ('BEer') ===")
            call ResetTargetUnit(false)
            call ResetCasters()
            set ord = IssueTargetOrderById(U_CASTER_A, 852171, U_TARGET)
            call TestLog("  [ORDER] T7.roots=" + Bool2Str(ord))

        elseif TestStep == 17 then
            call DumpCounters("T7.after_B0FU", U_TARGET)
            call TestAssertTrue("T7.has_B0FU", GetUnitAbilityLevel(U_TARGET, 'B0FU') > 0, "B0FU(BEer) applied")
            call UnitIncTruesightImmunityCount(U_TARGET)
            call UnitIncTruesightImmunityCount(U_TARGET)
            call UnitDecTruesightImmunityCount(U_TARGET)
            call DumpCounters("T7.nested_count_1", U_TARGET)
            call TestAssertTrue("T7.still_immune_at_1", IsUnitTruesightImmunity(U_TARGET), "still immune at count=1")
            call TestAssertEqInt("T7.det1_still_0", TestGetDetectedCount1(U_TARGET, PID_A), 0, "det1[A]==0 at count=1")
            call UnitDecTruesightImmunityCount(U_TARGET)
            call DumpCounters("T7.nested_count_0", U_TARGET)
            call TestAssertTrue("T7.restored_at_0", not IsUnitTruesightImmunity(U_TARGET), "immunity off at count=0")
            call TestAssertEqInt("T7.det1_restored_1", TestGetDetectedCount1(U_TARGET, PID_A), 1, "det1[A]==1 restored")
            call UnitRemoveAbility(U_TARGET, 'B0FU')

        elseif TestStep == 18 then
            call DumpCounters("T7.after_BEer_removed", U_TARGET)
            call TestAssertEqInt("T7.det1_zero_final", TestGetDetectedCount1(U_TARGET, PID_A), 0, "det1[A]==0 final")
            call TestAssertEqInt("T7.det2_zero_final", TestGetDetectedCount2(U_TARGET, PID_A), 0, "det2[A]==0 final")

        // ============================================================
        // STEP 19~20: T8 — 神谕者自定义缠绕 ('B0GT' / ROOT_BUFF_KEY) 双向时序
        // ============================================================
        elseif TestStep == 19 then
            call TestLog("=== [T8] Oracle custom root ('B0GT' / ROOT_BUFF_KEY) ===")
            call ResetTargetUnit(false)
            call ResetCasters()
            call UnitAddBuffByPolarity(U_CASTER_A, U_TARGET, 'B0GT', 1, 5.0, true, BUFF_LEVEL1)
            call DumpCounters("T8.after_B0GT", U_TARGET)
            call TestAssertEqInt("T8.det1_before_ult", TestGetDetectedCount1(U_TARGET, PID_A), 1, "B0GT shared invis vision")
            call UnitIncTruesightImmunityCount(U_TARGET)
            call DumpCounters("T8.during_ult", U_TARGET)
            call TestAssertEqInt("T8.det1_suppressed", TestGetDetectedCount1(U_TARGET, PID_A), 0, "B0GT suppressed during ult")
            call UnitDecTruesightImmunityCount(U_TARGET)
            call DumpCounters("T8.after_ult", U_TARGET)
            call TestAssertEqInt("T8.det1_restored", TestGetDetectedCount1(U_TARGET, PID_A), 1, "B0GT restored after ult")
            call UnitRemoveAbility(U_TARGET, 'B0GT')

        elseif TestStep == 20 then
            call DumpCounters("T8.after_B0GT_removed", U_TARGET)
            call TestAssertEqInt("T8.det1_zero_final", TestGetDetectedCount1(U_TARGET, PID_A), 0, "B0GT det1==0 final")

        // ============================================================
        // STEP 21~22: T9 — 中危 #4 隐藏态保护 (ShowUnit false) + 大招中死亡
        // ============================================================
        elseif TestStep == 21 then
            call TestLog("=== [T9] Hidden state (ShowUnit false) + Death during ult ===")
            call ResetTargetUnit(false)
            call UnitIncTruesightImmunityCount(U_TARGET)
            call ShowUnit(U_TARGET, false)
            call UnitDecTruesightImmunityCount(U_TARGET)
            call TestAssertEqInt("T9.hidden_keeps_bit08", TestGetLocust0x08Bit(U_TARGET), 1, "0x08000000 preserved while hidden")
            call ShowUnit(U_TARGET, true)
            call TestAssertEqInt("T9.unhidden_clears_bit08", TestGetLocust0x08Bit(U_TARGET), 0, "0x08000000 cleared by engine on ShowUnit(true)")

            call UnitIncTruesightImmunityCount(U_TARGET)
            call KillUnit(U_TARGET)
            call UnitDecTruesightImmunityCount(U_TARGET)
            call TestAssertTrue("T9.death_during_ult_safe", not IsUnitTruesightImmunity(U_TARGET), "survived death + dec cleanly")

        // ============================================================
        // STEP 22~25: T10 — 实测 A 撒粉 -> 开大 -> B 补撒粉 时 SPELL_EFFECT 瞬间内存状态
        // ============================================================
        elseif TestStep == 22 then
            call TestLog("=== [T10] Dust SPELL_EFFECT timing probe (A dust -> ult -> B dust) ===")
            call ResetTargetUnit(true)
            call ResetCasters()
            set DustProbeActive = true

        elseif TestStep == 23 then
            set ord = IssueImmediateOrderById(U_CASTER_A, 852625)
            call TestLog("  [ORDER] T10.A_dust=" + Bool2Str(ord))

        elseif TestStep == 24 then
            call DumpCounters("T10.after_A_dust", U_TARGET)
            call UnitIncTruesightImmunityCount(U_TARGET)
            call DumpCounters("T10.during_ult_before_B_dust", U_TARGET)
            set ord = IssueImmediateOrderById(U_CASTER_B, 852625)
            call TestLog("  [ORDER] T10.B_dust=" + Bool2Str(ord))

        elseif TestStep == 25 then
            set DustProbeActive = false
            call DumpCounters("T10.after_B_dust_during_ult", U_TARGET)
            call TestAssertEqInt("T10.B_suppressed_during_ult", TestGetDetectedCount1(U_TARGET, PID_B), 0, "B dust suppressed at 0.00s during ult")
            call TestAssertTrue("T10.invis_to_B_during_ult", not IsUnitVisible(U_TARGET, P_ENEMY_B), "Slark stays hidden from B during ult")
            call UnitDecTruesightImmunityCount(U_TARGET)
            call DumpCounters("T10.after_ult_end", U_TARGET)
            call TestAssertEqInt("T10.A_restored_after_ult", TestGetDetectedCount1(U_TARGET, PID_A), 1, "A dust restored")
            call TestAssertEqInt("T10.B_restored_after_ult", TestGetDetectedCount1(U_TARGET, PID_B), 1, "B dust restored")
            // 魔兽原生撒粉在双人连粉时产生两份独立 Bdet 实例，循环移除全部 Bdet 验证计数归零
            call UnitRemoveAbility(U_TARGET, 'Bdet')
            call TestLog("  [MEM] T10.after_1st_remove hasBdet=" + I2S(GetUnitAbilityLevel(U_TARGET, 'Bdet')))
            call UnitRemoveAbility(U_TARGET, 'Bdet')
            call DumpCounters("T10.after_all_Bdet_removed", U_TARGET)
            call TestAssertEqInt("T10.final_A_det1_zero", TestGetDetectedCount1(U_TARGET, PID_A), 0, "A det1==0 final")
            call TestAssertEqInt("T10.final_B_det1_zero", TestGetDetectedCount1(U_TARGET, PID_B), 0, "B det1==0 final")

        // ============================================================
        // STEP 26: T11 — 全图其余直接内存读写函数安全回归
        // ============================================================
        elseif TestStep == 26 then
            call TestLog("=== [T11] Repo-wide MemoryUtils safety regression ===")
            call ResetTargetUnit(false)
            // 1) 空句柄/0地址防呆（绝不崩溃）
            call TestAssertTrue("T11.requireTip_zero_safe", UIData_GetCommandButtonRequireTip(0) == "", "null button returns empty")
            call TestAssertEqInt("T11.buffIndicator_zero_safe", GetBuffIndicatorId(0), 0, "null indicator returns 0")
            call TestAssertEqInt("T11.abilityLevel_null_safe", GetAbilityLevel(null), 0, "null ability returns 0")
            call TestAssertEqInt("T11.targetAllow_null_safe", GetAbilityTargetAllow(null), 0, "null ability returns 0")
            call TestAssertTrue("T11.sellCooldown_nonshop_safe", not StartSellUnitCooldown(U_TARGET, 'hfoo', 5.0), "non-shop returns false safely")
            call TestAssertTrue("T11.sellCooldown_null_safe", not StartSellUnitCooldown(null, 'hfoo', 5.0), "null shop returns false safely")

            // 2) CAbility +0x50/+0x4C/+0x20 & CUnit +0x60 读写对称性
            call UnitAddAbility(U_TARGET, 'A03W')
            call TestAssertEqInt("T11.abilityLevel_is_1", GetAbilityLevel(MHUnit_GetAbility(U_TARGET, 'A03W', false)), 1, "CAbility+0x50+1 == 1")
            call TestAssertTrue("T11.targetAllow_nonzero", GetAbilityTargetAllow(MHUnit_GetAbility(U_TARGET, 'A03W', false)) != 0, "CAbility+0x4C valid")
            call AbilityAdd0x20Flag(MHUnit_GetAbility(U_TARGET, 'A03W', false), 0x200)
            call AbilityRemove0x20Flag(MHUnit_GetAbility(U_TARGET, 'A03W', false), 0x200)
            call UnitAdd0x60Flag(U_TARGET, 0x20)
            call TestAssertTrue("T11.unit_0x60_set", MHMath_IsBitSet(ReadRealMemory(ConvertHandle(U_TARGET) + 0x60), 0x20), "CUnit+0x60 bit 0x20 set")
            call UnitRemove0x60Flag(U_TARGET, 0x20)
            call TestAssertTrue("T11.unit_0x60_cleared", not MHMath_IsBitSet(ReadRealMemory(ConvertHandle(U_TARGET) + 0x60), 0x20), "CUnit+0x60 bit 0x20 cleared")

            // 3) BuffUIDef 哈希表查找 (0xBE6DBC/0xBE6DB4/+0x11C) 边界安全
            call TestAssertEqInt("T11.buffUIData_invalid_id", GetBuffUIDataById(0x12345678), 0, "invalid buffId returns 0 safely")
            call TestLog("  [MEM] T11.Bdet_tip=" + GetBuffTipById('Bdet'))

        elseif TestStep == 27 then
            call RemoveUnit(U_TARGET)
            call RemoveUnit(U_CASTER_A)
            call RemoveUnit(U_CASTER_B)
            call DestroyTrigger(DustEffectTrig)
            call TestFinish()
            call PauseTimer(TestTimer)
            call DestroyTimer(TestTimer)
        endif
    endfunction

    private function StartSuite takes nothing returns nothing
        local fogmodifier fm1
        local fogmodifier fm2
        local fogmodifier fm3

        call DestroyTimer(GetExpiredTimer())

        set P_SLARK   = Player(1)
        set P_ENEMY_A = Player(7)
        set P_ENEMY_B = Player(8)
        set PID_A     = GetPlayerId(P_ENEMY_A)
        set PID_B     = GetPlayerId(P_ENEMY_B)

        // 注册神谕者 Q 自定义缠绕 Buff 回调，确保 T8 可独立测试
        call MHGame_DisablePause(true)
        call FortuneEndOnInitializer()

        set fm1 = CreateFogModifierRadius(P_SLARK,   FOG_OF_WAR_VISIBLE, TEST_X, TEST_Y, 1500.0, true, false)
        set fm2 = CreateFogModifierRadius(P_ENEMY_A, FOG_OF_WAR_VISIBLE, TEST_X, TEST_Y, 1500.0, true, false)
        set fm3 = CreateFogModifierRadius(P_ENEMY_B, FOG_OF_WAR_VISIBLE, TEST_X, TEST_Y, 1500.0, true, false)
        call FogModifierStart(fm1)
        call FogModifierStart(fm2)
        call FogModifierStart(fm3)

        call TestInit(OMGAY_TEST_LOG_PATH, OMGAY_TEST_SUITE)
        call TestLog("GameVersion=" + MHGame_GetGameVersion() + " | EnemyCheck(1vs7)=" + Bool2Str(IsPlayerEnemy(P_SLARK, P_ENEMY_A)) + " EnemyCheck(1vs8)=" + Bool2Str(IsPlayerEnemy(P_SLARK, P_ENEMY_B)))

        set DustEffectTrig = CreateTrigger()
        call TriggerRegisterPlayerUnitEvent(DustEffectTrig, P_ENEMY_A, EVENT_PLAYER_UNIT_SPELL_EFFECT, null)
        call TriggerRegisterPlayerUnitEvent(DustEffectTrig, P_ENEMY_B, EVENT_PLAYER_UNIT_SPELL_EFFECT, null)
        call TriggerAddCondition(DustEffectTrig, Condition(function OnDustSpellEffectProbe))

        set TestTimer = CreateTimer()
        call TimerStart(TestTimer, 0.25, true, function OnTestTick)
    endfunction

    private function Init takes nothing returns nothing
        call MHGame_DisablePause(true)
        call TimerStart(CreateTimer(), 0.50, false, function StartSuite)
    endfunction

endscope
