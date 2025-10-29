com:
	vlog -sv -work work dut.sv
	vcom +acc exercise_pack.vhd random_stalls.vhd datasink.vhd datasource.vhd testbench.vhd
com_reg:
	vlog -sv -work work dut_reg.sv
	vcom +acc exercise_pack.vhd random_stalls.vhd datasink.vhd datasource.vhd testbench_reg.vhd
com_pipe:
	vlog -sv -work work dut_pipe.sv
	vcom +acc exercise_pack.vhd random_stalls.vhd datasink.vhd datasource.vhd testbench_pipe.vhd
com_reg_pipe:
	vlog -sv -work work dut_reg_pipe.sv
	vcom +acc exercise_pack.vhd random_stalls.vhd datasink.vhd datasource.vhd testbench_reg_pipe.vhd
sim:
	vsim testbench
sim_reg:
	vsim -voptargs="+acc" testbench_reg
sim_pipe:
	vsim -voptargs="+acc" testbench_pipe
sim_reg_pipe:
	vsim -voptargs="+acc" testbench_reg_pipe
sim_syn:
	@echo "compilar arquivos .v da biblioteca"
	@echo "onde estão os arquivos?"
#	vlog -work work ./syn/results/dut_reg.v
#	vcom +acc exercise_pack.vhd random_stalls.vhd datasink.vhd datasource.vhd testbench_reg.vhd
#	vsim testbench_reg