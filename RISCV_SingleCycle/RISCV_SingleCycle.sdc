# Timing constraints for RISCV_SingleCycle (Quartus II 13.0 SP1 TimeQuest)
# Supports both simulation top (riscv_sc: port CLK) and DE2 top (riscv_de2: port CLOCK_50 + clkgen)

if {[get_collection_size [get_ports -nowarn CLOCK_50]] > 0} {
    create_clock -name CLOCK_50 -period 20.000 [get_ports {CLOCK_50}]
    create_generated_clock -name CPUCLK -source [get_ports {CLOCK_50}] -divide_by 16 [get_registers {clkgen:inst_clkgen|inst15}]
    set_false_path -from [get_ports {KEY[*] SW[*]}]
    set_false_path -to [get_ports {HEX* LEDR[*]}]
} elseif {[get_collection_size [get_ports -nowarn CLK]] > 0} {
    create_clock -name CLK -period 20.000 [get_ports {CLK}]
}

derive_clock_uncertainty
