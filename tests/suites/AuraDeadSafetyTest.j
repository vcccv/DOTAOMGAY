// 自动化回归测试套件：死亡单位修改光环等级崩溃全链路修复验证
// 覆盖：
//   T1: AbilityData.slk QP0B/QP0S 根治修正为 AEev + IsAbilityAuraById 准确判定
//   T2: 复现 #3 回归（6 技能模式第 6 格 'A03Q'/'QP0S' 死亡连升 13->18 级 + 复活补齐）
//   T3: 复现 #4 回归（5 技能模式第 5 格 'A0H4'->Q5E->'A33N'(Aasl lv4) 死亡连升 8->14 级 + 复活自动补升至 4 级）
//   T4: 真实光环被动 'A0DB'->'P083'(AHab lv4)+'QP0B' 死亡升级与复活同步
//   T5: CXX / CNX / UnitAddPermanentAbilitySetLevel 对死亡单位施加多级 Aasl/AOac 零崩溃兜底
//   T6: 非英雄单位死亡挂起延迟升级后直接 RemoveUnit 清理安全

scope AuraDeadSafetyTest initializer Init

    globals
        private timer   TestTimer
        private integer TestStep = 0
        private unit    U_HERO   = null
        private unit    U_TEMP   = null
        private integer PID      = 1
    endglobals

    private function DumpAuraPtr takes string tag, unit u, integer abilId returns nothing
        local ability ab = MHUnit_GetAbility(u, abilId, false)
        local integer pAb = ConvertHandle(ab)
        local integer pProx = 0
        local integer lv = GetUnitAbilityLevel(u, abilId)
        if pAb != 0 then
            set pProx = ReadRealMemory(pAb + 0x94)
        endif
        call TestLog("  [MEM] " + tag + " | alive=" + I2S(R2I(GetWidgetLife(u))) + " lv=" + I2S(lv) + " pAb=" + MHMath_ToHex(pAb) + " [+0x94]=" + MHMath_ToHex(pProx))
        set ab = null
    endfunction

    private function ResetHero takes nothing returns nothing
        if U_HERO != null then
            call RemoveUnit(U_HERO)
            set U_HERO = null
        endif
        set U_HERO = CreateUnit(Player(PID), 'H071', 0.0, 0.0, 0.0)
        set PlayerHeroes[PID] = U_HERO
    endfunction

    private function OnStep takes nothing returns nothing
        local integer idx
        local ability ab
        local integer pAb
        set TestStep = TestStep + 1

        if TestStep == 1 then
            call TestInit(OMGAY_TEST_LOG_PATH, OMGAY_TEST_SUITE)
            if HeroSkill_BaseId[1] == 0 then
                call ExecuteFunc("HeroSkills_Init")
                call ExecuteFunc("HeroPassiveSkills_Init")
            endif

            call TestLog("=== [T1] QP0B/QP0S SLK AEev root fix + IsAbilityAuraById ===")
            call TestAssertEqInt("T1.QP0S_base_AEev", GetAbilityBaseIdById('QP0S'), 'AEev', "QP0S template is AEev")
            call TestAssertEqInt("T1.QP0B_base_AEev", GetAbilityBaseIdById('QP0B'), 'AEev', "QP0B template is AEev")
            call TestAssertTrue("T1.QP0S_not_aura", not IsAbilityAuraById('QP0S'), "QP0S is no longer an aura")
            call TestAssertTrue("T1.QP0B_not_aura", not IsAbilityAuraById('QP0B'), "QP0B is no longer an aura")
            call TestAssertTrue("T1.A33N_is_aura", IsAbilityAuraById('A33N'), "A33N(Aasl) detected as aura")
            call TestAssertTrue("T1.P083_is_aura", IsAbilityAuraById('P083'), "P083(AHab) detected as aura")
            call TestAssertTrue("T1.A0WM_is_aura", IsAbilityAuraById('A0WM'), "A0WM(AOac) detected as aura")
            call TestAssertTrue("T1.A330_is_aura", IsAbilityAuraById('A330'), "A330(AOae) detected as aura")
            call TestAssertTrue("T1.A058_is_aura", IsAbilityAuraById('A058'), "A058(Aoar) detected as aura")
            call TestAssertTrue("T1.AUlb_not_aura", not IsAbilityAuraById('AUlb'), "AUlb(Arel) is CAbilityLifeRegen, not aura")

            // T2 Setup: Repro #3 post-fix (6th skill 'A03Q' / 'QP0S')
            call TestLog("=== [T2] Repro #3 Post-Fix: HeroLevelUp 6th 'A03Q'/'QP0S' dead Lv12->13->18 ===")
            call ResetHero()
            set ExtraSkillsCount = 2
            set Mode__SixSkills = true
            set idx = GetSkillIndexByBaseId('A03Q')
            set PlayerSkillIndices[PID * MAX_SKILL_SLOTS + 5] = 0
            set PlayerSkillIndices[PID * MAX_SKILL_SLOTS + 6] = idx
            set IP[PID * 2 + 1] = 0
            set IP[PID * 2 + 2] = 0
            call SetHeroLevel(U_HERO, 12, false)
            call TimerStart(TestTimer, 0.20, false, function OnStep)

        elseif TestStep == 2 then
            call TestAssertEqInt("T2.alive_QP0S_lv1", GetUnitAbilityLevel(U_HERO, 'QP0S'), 1, "QP0S lv1 at hero lv12")
            call KillUnit(U_HERO)
            call TimerStart(TestTimer, 0.20, false, function OnStep)

        elseif TestStep == 3 then
            // 直接在死亡态把 QP0S/QP0B 升到 3 级 + HeroLevelUp 13->18
            call SetHeroLevel(U_HERO, 13, false)
            call SetHeroLevel(U_HERO, 13, false)
            call SetHeroLevel(U_HERO, 18, false)
            call TestAssertTrue("T2.survived_dead_lv13_18", true, "Survived HeroLevelUp 13->18 while dead")
            call TestAssertEqInt("T2.dead_QP0S_lv3", GetUnitAbilityLevel(U_HERO, 'QP0S'), 3, "QP0S(AEev) upgraded immediately to lv3")
            call ReviveHero(U_HERO, 0.0, 0.0, false)
            call TimerStart(TestTimer, 1.30, false, function OnStep)

        elseif TestStep == 4 then
            call TestAssertEqInt("T2.revived_A03Q_lv3", GetUnitAbilityLevel(U_HERO, 'A03Q'), 3, "A03Q lv3 after revive")
            call TestAssertEqInt("T2.revived_QP0S_lv3", GetUnitAbilityLevel(U_HERO, 'QP0S'), 3, "QP0S lv3 after revive")
            call TestAssertEqInt("T2.revived_P240_lv3", GetUnitAbilityLevel(U_HERO, 'P240'), 3, "P240 lv3 after revive")

            // T3 Setup: Repro #4 post-fix (5th skill 'A0H4' -> Q5E -> 'A33N' Aasl lv4)
            call TestLog("=== [T3] Repro #4 Post-Fix: HeroLevelUp 5th 'A0H4'->Q5E->'A33N'(Aasl) dead Lv7->8->14 ===")
            call ResetHero()
            set ExtraSkillsCount = 1
            set Mode__FiveSkills = true
            set Mode__SixSkills = false
            set idx = GetSkillIndexByBaseId('A0H4')
            set PlayerSkillIndices[PID * MAX_SKILL_SLOTS + 5] = idx
            set PlayerSkillIndices[PID * MAX_SKILL_SLOTS + 6] = 0
            set IP[PID * 2 + 1] = 0
            set IP[PID * 2 + 2] = 0
            call SetHeroLevel(U_HERO, 7, false)
            call TimerStart(TestTimer, 0.20, false, function OnStep)

        elseif TestStep == 5 then
            call DumpAuraPtr("T3.alive_lv7_A33N", U_HERO, 'A33N')
            set ab = MHUnit_GetAbility(U_HERO, 'A33N', false)
            set pAb = ConvertHandle(ab)
            call TestAssertTrue("T3.alive_prox_nonzero", pAb != 0 and ReadRealMemory(pAb + 0x94) != 0, "A33N [+0x94] != 0 while alive")
            set ab = null
            call KillUnit(U_HERO)
            call TimerStart(TestTimer, 0.20, false, function OnStep)

        elseif TestStep == 6 then
            call DumpAuraPtr("T3.dead_lv7_A33N", U_HERO, 'A33N')
            set ab = MHUnit_GetAbility(U_HERO, 'A33N', false)
            set pAb = ConvertHandle(ab)
            call TestAssertEqInt("T3.dead_prox_zero", ReadRealMemory(pAb + 0x94), 0, "A33N [+0x94] == 0 while dead")
            set ab = null
            call SetHeroLevel(U_HERO, 8, false)
            call SetHeroLevel(U_HERO, 11, false)
            call SetHeroLevel(U_HERO, 14, false)
            call TestAssertTrue("T3.survived_dead_lv8_14", true, "Survived HeroLevelUp 8->14 (Q5E A33N) while dead")
            call TestAssertEqInt("T3.dead_A33N_deferred_lv1", GetUnitAbilityLevel(U_HERO, 'A33N'), 1, "A33N stays lv1 while dead (deferred)")
            call ReviveHero(U_HERO, 0.0, 0.0, false)
            call TimerStart(TestTimer, 0.50, false, function OnStep)

        elseif TestStep == 7 then
            call DumpAuraPtr("T3.revived_lv14_A33N", U_HERO, 'A33N')
            call TestAssertEqInt("T3.revived_A33N_lv4", GetUnitAbilityLevel(U_HERO, 'A33N'), 4, "A33N auto-upgraded to lv4 after revive")
            call TestAssertEqInt("T3.revived_A0H4_lv4", GetUnitAbilityLevel(U_HERO, 'A0H4'), 4, "A0H4 lv4 after revive")
            set ab = MHUnit_GetAbility(U_HERO, 'A33N', false)
            set pAb = ConvertHandle(ab)
            call TestAssertTrue("T3.revived_prox_nonzero", pAb != 0 and ReadRealMemory(pAb + 0x94) != 0, "A33N [+0x94] restored after revive")
            set ab = null

            // T4: 真实光环被动 'A0DB' -> 'P083'(AHab lv4) + 'QP0B'(AEev lv3) 死亡升级
            call TestLog("=== [T4] Real Aura Passive 'A0DB'->'P083'(AHab lv4)+'QP0B' dead Lv12->18 ===")
            call ResetHero()
            set ExtraSkillsCount = 2
            set Mode__SixSkills = true
            set idx = GetSkillIndexByBaseId('A0DB')
            set PlayerSkillIndices[PID * MAX_SKILL_SLOTS + 5] = 0
            set PlayerSkillIndices[PID * MAX_SKILL_SLOTS + 6] = idx
            set IP[PID * 2 + 1] = 0
            set IP[PID * 2 + 2] = 0
            call SetHeroLevel(U_HERO, 12, false)
            call TimerStart(TestTimer, 0.20, false, function OnStep)

        elseif TestStep == 8 then
            call KillUnit(U_HERO)
            call TimerStart(TestTimer, 0.20, false, function OnStep)

        elseif TestStep == 9 then
            call SetHeroLevel(U_HERO, 13, false)
            call SetHeroLevel(U_HERO, 18, false)
            call TestAssertTrue("T4.survived_P083_dead_lv18", true, "Survived P083(AHab) + QP0B dead upgrade")
            call ReviveHero(U_HERO, 0.0, 0.0, false)
            call TimerStart(TestTimer, 1.30, false, function OnStep)

        elseif TestStep == 10 then
            call TestAssertEqInt("T4.revived_P083_lv3", GetUnitAbilityLevel(U_HERO, 'P083'), 3, "P083(AHab) synced to lv3 after revive")
            call TestAssertEqInt("T4.revived_QP0B_lv3", GetUnitAbilityLevel(U_HERO, 'QP0B'), 3, "QP0B synced to lv3 after revive")

            // T5: CXX / CNX / UnitAddPermanentAbilitySetLevel 对死亡单位施加多级光环兜底
            call TestLog("=== [T5] CXX / CNX / UnitAddPermanentAbilitySetLevel on DEAD unit ===")
            call ResetHero()
            call KillUnit(U_HERO)
            call TimerStart(TestTimer, 0.20, false, function OnStep)

        elseif TestStep == 11 then
            call CXX(U_HERO, 'A33N', 4, 2.0)
            call CNX(U_HERO, 'A334', 3, 2.0, 'B083')
            call UnitAddPermanentAbilitySetLevel(U_HERO, 'A44K', 4)
            call UnitAddPermanentAbilitySetLevel(U_HERO, 'A0WM', 3)
            call TestAssertEqInt("T5.CXX_skipped_on_dead", GetUnitAbilityLevel(U_HERO, 'A33N'), 0, "CXX skipped on dead unit")
            call TestAssertEqInt("T5.CNX_skipped_on_dead", GetUnitAbilityLevel(U_HERO, 'A334'), 0, "CNX skipped on dead unit")
            call TestAssertEqInt("T5.AddSetLv_A44K_skipped", GetUnitAbilityLevel(U_HERO, 'A44K'), 0, "UnitAddPermanentAbilitySetLevel skipped Aasl on dead")
            call TestAssertEqInt("T5.AddSetLv_A0WM_skipped", GetUnitAbilityLevel(U_HERO, 'A0WM'), 0, "UnitAddPermanentAbilitySetLevel skipped AOac on dead")

            // T6: 非英雄单位死亡挂起延迟升级后被 RemoveUnit 清理安全
            call TestLog("=== [T6] Dead unit deferred aura upgrade + RemoveUnit cleanup ===")
            set U_TEMP = CreateUnit(Player(PID), 'e00E', 100.0, 100.0, 0.0)
            call UnitAddPermanentAbility(U_TEMP, 'A33N')
            call KillUnit(U_TEMP)
            call TimerStart(TestTimer, 0.15, false, function OnStep)

        elseif TestStep == 12 then
            call UnitSetAbilityLevelWhenAlive(U_TEMP, 'A33N', 3)
            call RemoveUnit(U_TEMP)
            set U_TEMP = null
            call TimerStart(TestTimer, 0.45, false, function OnStep)

        elseif TestStep == 13 then
            call TestAssertTrue("T6.removed_unit_tick_cleaned", true, "Deferred tick cleaned up safely after RemoveUnit")
            if U_HERO != null then
                call RemoveUnit(U_HERO)
                set U_HERO = null
            endif
            call TestFinish()
            call DestroyTimer(TestTimer)
            set TestTimer = null
        endif
    endfunction

    private function Init takes nothing returns nothing
        call MHGame_DisablePause(true)
        set TestTimer = CreateTimer()
        call TimerStart(TestTimer, 1.5, false, function OnStep)
    endfunction

endscope
