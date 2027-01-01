scope Backtrack

    // 回到过去闪避判定在 DamageSystem.j 中统一执行，此处开启全局标记
    function BacktrackOnLearn takes nothing returns nothing
        set HaveBacktrack = true
    endfunction

endscope
