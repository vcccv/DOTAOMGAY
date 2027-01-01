function DestroyTimerAndFlushHT_P takes timer t returns nothing
	call PauseTimer(t)
	call FlushChildHashtable(ObjectHashTable, GetHandleId(t))
	call DestroyTimer(t)
endfunction

function DestroyTimerAndFlushHT_HY takes timer t returns nothing
	call PauseTimer(t)
	call FlushChildHashtable(HY,(GetHandleId(t)))
	call DestroyTimer(t)
endfunction
