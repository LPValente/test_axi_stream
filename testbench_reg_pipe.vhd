library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
library work;
use work.exercise_pack.all;
library work;
--use work.rng2.all;
library work;
use work.all;


entity testbench_reg_pipe is 
end entity testbench_reg_pipe;


architecture test of testbench_reg_pipe is 
signal clk,resetn:std_ulogic;
signal sig_A_tdata:signed32;
signal sig_result_tdata:signed32;
signal sig_A_tvalid,sig_A_tready:std_ulogic;
signal sig_result_tvalid,sig_result_tready:std_ulogic;
begin


resetn<='1','0' after 100 ns, '1' after 400 ns;
--clock process
process
	begin
	clk<='0';
	wait for 6600 ps;
	clk<='1';
	wait for 6600 ps;
end process;
	
datasource_a: entity work.datasource(beh)
	generic map(rnd_enable=>false,filename=>"A.dat",datawidth=>32)
	port map(
		clk=>clk,resetn=>resetn,
		data=>sig_A_tdata,
		tvalid=>sig_A_tvalid,
		tready=>sig_A_tready
	);



DUT: entity work.dut_reg_pipe(wrapper_packed_beh)
port map(
	A=>sig_A_tdata,
	A_tvalid=>sig_A_tvalid,
	A_tready=>sig_A_tready,
	result=>sig_result_tdata,
	result_tvalid=>sig_result_tvalid,
	result_tready=>sig_result_tready,
	clk=>clk,resetn=>resetn
);


--sig_A_tready<=sig_result_tready;
--sig_result_tvalid<=sig_A_tvalid;
--sig_result_tdata<=sig_A_tdata;

datasink_result:entity work.datasink
	generic map(filename=>"result.dat",reffilename=>"result_reg_ref.dat",check=>true,datawidth=>32)
	port map(
		clk=>clk,resetn=>resetn,
		data=>sig_result_tdata,
		tvalid=>sig_result_tvalid,
		tready=>sig_result_tready
	);

end architecture;


