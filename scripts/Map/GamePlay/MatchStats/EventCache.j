function StoreDrCacheDataToPlayer takes player p, string key, integer value returns nothing
	local string id = I2S(GetPlayerId(p))
	call StoreInteger(DrCache, id, key, value)
	if IsPlayerPlaying(HostPlayer) == false then
		call GetHostPlayer()
	endif
	if LocalPlayer == HostPlayer then
		call SyncStoredInteger(DrCache, id, key)
	endif
endfunction
function StoreDrCacheData takes string key, integer value returns nothing
	call StoreInteger(DrCache, "Data", key, value)
	if IsPlayerPlaying(HostPlayer) == false then
		call GetHostPlayer()
	endif
	if LocalPlayer == HostPlayer then
		call SyncStoredInteger(DrCache, "Data", key)
	endif
endfunction
