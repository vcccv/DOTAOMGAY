function IRX takes player whichPlayer, string EZX returns nothing
	local sound s = CreateSound(EZX, false, false, false, 10, 10, "DefaultEAXON")
	if (LocalPlayer== whichPlayer) then
		call StartSound(s)
	endif
	call KillSoundWhenDone(s)
	set s = null
endfunction

function PlaySoundAtPosition takes sound whichSound, real x, real y returns nothing
	call SetSoundPosition(whichSound, x, y, 0)
	call SetSoundVolume(whichSound, 127)
	set bj_lastPlayedSound = whichSound
	if (whichSound != null) then
		call StartSound(whichSound)
	endif
endfunction

function BWX takes sound whichSound returns nothing
	if whichSound != null then
		if T3[LocalPlayerId]== false then
			call StartSound(whichSound)
		endif
	endif
endfunction
function BYX takes sound whichSound, player BZX returns nothing
	if LocalPlayer== BZX and T3[GetPlayerId(BZX)]== false then
		call StartSound(whichSound)
	endif
endfunction

function CJX takes string CKX returns nothing
	local sound CLX = CreateSound(CKX, false, false, false, 10, 10, "")
	call SetSoundVolume(CLX, 0)
	call StartSound(CLX)
	call KillSoundWhenDone(CLX)
	set CLX = null
endfunction
