
---------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package exercise_pack is 

	subtype signed32 is signed(31 downto 0);
	subtype signed8 is signed(7 downto 0);
	type imgsigned32 is
	record
		data:signed32;
		valid:std_ulogic;
	end record;
	type imgsigned8 is
	record
		data:signed8;
		valid:std_ulogic;
	end record;
	function truncate(A:signed(39 downto 0)) return signed32 ;
end package exercise_pack;

package body exercise_pack is 
	constant max_int:signed(31 downto 0):= to_signed(2147483647,32);
	constant min_int:signed(31 downto 0):= to_signed(-2147483648,32);
	
	function truncate(A:signed(39 downto 0)) return signed32 is
	begin
		if (A > max_int) then 
			return max_int;
		elsif (A< min_int) then 
			return min_int;
		else 
			return A(31 downto 0);
		end if;
		return to_signed(0,32);
	end function truncate;
	
end package body exercise_pack;
---------------------------------------------------------------------------------
