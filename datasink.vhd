--Data sink for use in testbenches, follows the tvalid tready protocol, also uses the random staller 
--writes back the received data into a file
--

--	************************************************************************************
--	*					  				  ---------------                          *                        
--	*		        data              	  |		        |                          *
--	*	===============================>> | SINK        |                          *
--	*	  tvalid  ---------------         |             |                          *
--	*	-------->|             | -------->| to  file    |                          *
--	*	  tready |  RANDOM     |          |             |                          *
--	*	<--------|  STALLER    | <--------|             |                          *
--	*	         |             |          |             |                          *
--	*	         |             |          |             |                          *
--	*	         ---------------          ---------------                          *
--	************************************************************************************
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
--use work.rng2.all;

entity datasink is
	generic(
		filename:string:="no file found";
		reffilename:string:="no_file_found";
		check:boolean:=false;
		datawidth:integer:=32
	);
	port(
		clk,resetn:std_ulogic;
		data:in signed(datawidth-1 downto 0);
		tvalid:in std_ulogic;
		tready:out std_ulogic
	);
end entity datasink;


architecture beh of datasink is
signal sig_staller_tvalid_out,sig_staller_tready_in:std_ulogic;
signal written:std_ulogic;
file outfile:text open WRITE_MODE is filename;
file infile:text open READ_MODE is reffilename;
signal sig_eof:boolean:=false;
--DATA FLOW (see Axi Stream Protocol)
begin
process(clk)
variable L:line;
variable refvalue:integer;
variable value:integer;
begin

	if rising_edge(clk) then
		if sig_staller_tvalid_out='1' then --and written='0' then
			write(L,to_integer(data));
			writeline(outfile,L);
			if(check) then 
			value:=to_integer(data);
			readline(infile,L);
			read(L,refvalue);
			assert refvalue=value
				report  integer'image(value) & "/=" & integer'image(refvalue) & "simulation mismatch!! Aborting"
				severity warning;	
			end if;
			if not(endfile(infile)) then
				sig_eof<=false;
			else
				sig_eof<=true;
			end if;
		end if;
	
		
	end if;
end process;


--CONTROL FLOW (see Axi Stream Protocol)
process(clk,resetn)
begin
if resetn='0' then
	written<='0';
elsif clk'event and clk='1' then
	written<=sig_staller_tvalid_out;
end if;
end process;


sig_staller_tready_in<=	'1' when sig_eof = false else
						'0' when sig_eof = true;

--RANDOM STALLER
randy_0: entity work.random_stalls
	generic map(no_dependency_on_enable=>1,seed=>1)
	port map(
		clk=>clk,
		resetn=>resetn,
		random_stalling_enabled=>'1',
		upstream_tvalid=>tvalid,
		upstream_tready=>tready,
		downstream_tvalid=>sig_staller_tvalid_out,
		downstream_tready=>sig_staller_tready_in
	);
end architecture beh;
