--Data source for use in testbenches, follows the tvalid tready protocol, also uses the random staller 
--rnd_enable=true generates random number 
--rnd_enable=false read the integers from a file

--	***********************************************************************************
--	*		---------------                                                   *
--	*		|	          |	        data                                      *
--	*		| SOURCE      |===============================>>                  *
--	*		|             |          ---------------  tvalid                   *
--	*		| from file   | -------->|             | -------->                *
--	*		|  or rnd     |          |  RANDOM     |  tready                  *
--	*		|             | <--------|  STALLER    | <--------                *
--	*		|             |          |             |                          *
--	*		|             |          |             |                          *
--	*		---------------          ---------------                          *
--	***********************************************************************************

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
--use work.rng2.all;

entity datasource is
	generic(
		rnd_enable:boolean;
		filename:string:="no file found";
		datawidth:integer:=32
	);
	port(
		clk,resetn:std_ulogic;
		data:out signed(datawidth-1 downto 0);
		tvalid:out std_ulogic;
		tready:in std_ulogic
	);
end entity datasource;


architecture beh of datasource is
signal tvalid_int:std_ulogic; --internal copy of valid
signal sig_staller_tready_out,sig_mstl_tready_in,sig_mstl_tvalid_out,sig_mstl_tready_out:std_ulogic;
signal datain_mstl:signed(datawidth-1 downto 0);
signal dataout:signed(datawidth-1 downto 0);
signal sig_eof:boolean:=false;
signal value_read:std_ulogic;
begin
--DATA FLOW (see Axi Stream Protocol)
--process(clk,resetn)
process(clk,resetn)
variable L:line;
file infile:text is filename;
variable dataread:integer;
--variable unf_burst  : Uniform;
begin

	if resetn'event and  resetn='0' then
		--if(rnd_enable) then
        --		unf_burst := InitUniform(5, 0.0, 2147483647.0);
		--end if;
		value_read<='0';
	elsif (clk'event and clk='1') then
		if sig_mstl_tready_out='1'  then
			--if(rnd_enable) then
        	--		GenRnd(unf_burst); dataread := integer (unf_burst.rnd);
			--		dataout<=to_signed(dataread,datawidth);
			--else 
				if not(endfile(infile)) then
					readline(infile,L);
					read(L,dataread);
					dataout<=to_signed(dataread,datawidth);
					value_read<='1';
				else
					sig_eof<=true;
					report "End of File.   Test Done."  severity failure ;
					
				end if;
			--end if;
		end if;
	end if;

end process;

process(clk)
begin
	if rising_edge(clk) then
		if value_read='1' and (sig_mstl_tready_out='1') Then
			data<=dataout;
		end if;
	end if;
end process;


--CONTROL FLOW (see Axi Stream Protocol)
process(clk,resetn)
begin
	if resetn='0' then
		tvalid_int<='0';
	elsif rising_edge(clk) then
		if(not sig_eof) then --a condition to check EOF so that simulation stops
			if sig_mstl_tready_out='1'  then
				tvalid_int<=value_read;
			end if;
		else 
			tvalid_int<='0';
		end if;
	end if;

end process;

randy_0: entity work.random_stalls
	--generic map()
	generic map(no_dependency_on_enable=>0,seed=>100)
	port map(
		clk=>clk,
		resetn=>resetn,
		random_stalling_enabled=>'1',
		upstream_tvalid=>tvalid_int,
		upstream_tready=>sig_mstl_tready_out,
		downstream_tvalid=>tvalid,
		downstream_tready=>tready
	);

end architecture beh;


