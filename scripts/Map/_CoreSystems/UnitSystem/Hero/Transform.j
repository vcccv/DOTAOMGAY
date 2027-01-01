// 修正单位的技能 变身会导致单位非法拥有被动技能
function FixUnitSkillsBug takes unit u returns nothing
	//local integer i = 1
	//local integer lv
	//loop
	//	set lv = GetUnitAbilityLevel(u, PassiveSkill_Learned[i])
	//	if lv == 0 and(GetUnitAbilityLevel(u, PassiveSkill_Real[i])> 0 or GetUnitAbilityLevel(u, PassiveSkill_SpellBook[i])> 0 or GetUnitAbilityLevel(u, PassiveSkill_Buff[i])> 0) then
	//		call UnitRemoveAbility(u, PassiveSkill_Real[i])
	//		call UnitRemoveAbility(u, PassiveSkill_SpellBook[i])
	//		call UnitRemoveAbility(u, PassiveSkill_Buff[i])
	//		call UnitRemoveAbility(u, PassiveSkill_Show[i])
	//	endif
	//	set i = i + 1
	//exitwhen i > PassiveAbilityMaxCount
	//endloop
endfunction

function REX takes integer RXX returns integer
	local integer id = O5X(RXX)
	local string ROX = I2S(2 * id -2)
	local integer l = StringLength(ROX)
	if RXX =='N01H' or RXX =='H600' then
		return 'M500'
	elseif RXX =='N01T' or RXX =='H601' then
		return 'M502'
	elseif RXX =='N01J' or RXX =='H602' then
		return 'M504'
	elseif RXX =='H00F' then
		return 'M506'
	elseif RXX =='H00E' then
		return 'M508'
	elseif RXX =='H00G' then
		return 'M510'
	elseif RXX =='O017' then
		return 'M512'
	elseif RXX =='H06X' then
		return 'M514'
	elseif RXX =='H06Y' then
		return 'M516'
	elseif RXX =='H06W' then
		return 'M518'
	elseif RXX =='N013' then
		return 'M520'
	elseif RXX =='N014' then
		return 'M522'
	elseif RXX =='N015' then
		return 'M524'
	elseif RXX =='E015' then
		return 'M526'
	elseif RXX =='H07I' then
		return 'M528'
	elseif RXX =='Eevm' then
		return 'M530'
	elseif RXX =='E02V' then
		return 'M532'
	elseif RXX =='E02W' then
		return 'M534'
	elseif RXX =='E02U' then
		return 'M536'
	elseif RXX =='H08D' then
		return 'M538'
	elseif RXX =='H08C' then
		return 'M540'
	elseif RXX =='H084' then
		return 'M542'
	elseif RXX =='H08B' then
		return 'M544'
	elseif RXX =='N017' then
		return 'M546'
	elseif RXX =='N02B' then
		return 'M548'
	elseif RXX =='N0MB' then
		return 'M550'
	elseif RXX =='N0MC' then
		return 'M552'
	elseif RXX =='N0MO' then
		return 'M554'
	elseif RXX =='N0MA' then
		return 'M556'
	elseif RXX =='U01X' then
		return 'M558'
	elseif RXX =='QTW2' then
		return 'M562'
	elseif RXX =='QTW3' then
		return 'M564'
	elseif RXX =='KODO' then
		return 'M566'
	elseif RXX =='H00U' then
		return 'M186'
	elseif RXX =='H500' then
		return 'M568'
	elseif RXX =='H501' then
		return 'M570'
	elseif RXX =='H502' then
		return 'M572'
	elseif RXX =='H503' then
		return 'M574'
	elseif RXX =='H504' then
		return 'M576'
	elseif RXX =='H505' then
		return 'M578'
	elseif RXX =='H506' then
		return 'M57A'
	elseif RXX =='H507' then
		return 'M57C'
	endif
	if id == 0 then
		return 0
	endif
	if l == 1 then
		set ROX = "M00" + ROX
	elseif l == 2 then
		set ROX = "M0" + ROX
	elseif l == 3 then
		set ROX = "M" + ROX
	else
		return 0
	endif
	return UDV(ROX)
endfunction
function RRX takes unit u returns integer
	local integer RIX = REX(GetUnitTypeId(u))
	if RIX !='M106'then
		call UnitAddAbility(u,'A04R')
		call UnitAddAbility(u, RIX)
		call UnitRemoveAbility(u, RIX)
		call UnitRemoveAbility(u,'A04R')
	endif
	call FixUnitSkillsBug(u)
	return RIX
endfunction
function RAX takes unit u, integer RIX returns nothing
	if RIX !='M107'then
		call UnitAddAbility(u,'A04R')
		call UnitAddAbility(u, RIX)
		call UnitRemoveAbility(u, RIX)
		call UnitRemoveAbility(u,'A04R')
	endif
	call FixUnitSkillsBug(u)
endfunction
