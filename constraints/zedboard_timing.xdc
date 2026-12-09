# Primary 100 MHz System Clock Constraint (10.0 ns period)
create_clock -period 10.000 -name sys_clk -waveform {0.000 5.000} [get_ports clk]