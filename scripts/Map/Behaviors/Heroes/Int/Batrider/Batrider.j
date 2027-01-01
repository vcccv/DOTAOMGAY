scope Batrider

    globals
        constant integer HERO_INDEX_BATRIDER = 96
        // 供 Firefly 与 StickyNapalm 共享，标记当前伤害来源于火焰飞行（半额触发粘性燃油且无视 10 点伤害门槛）
        boolean BatriderFireflyDamaging = false
    endglobals

endscope
