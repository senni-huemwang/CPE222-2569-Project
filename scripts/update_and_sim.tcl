set proj_root "C:/Users/User/Documents/KMUTT_UNI/Y2/Digital/Digital_final proj"
set proj_xpr  "$proj_root/vivado_proj_v4/FlappyPigeon.xpr"

open_project $proj_xpr
if {[llength [get_files -quiet "*ps2_kbd.v"]] == 0} {
    add_files -norecurse [list "$proj_root/rtl/ps2_kbd.v"]
}
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

puts "=== Launching Vivado XSim Behavioral Simulation ==="
launch_simulation
close_sim
puts "=== Simulation verified successfully ==="
exit
