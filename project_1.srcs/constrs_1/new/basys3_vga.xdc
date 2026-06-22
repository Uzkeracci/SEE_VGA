## Clock (Pin W5 sulla Basys 3)
set_property PACKAGE_PIN W5 [get_ports clk_100MHz]							
set_property IOSTANDARD LVCMOS33 [get_ports clk_100MHz]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk_100MHz]
 
## Reset (Pulsante Centrale - Pin U18)
set_property PACKAGE_PIN U18 [get_ports reset]						
set_property IOSTANDARD LVCMOS33 [get_ports reset]

## Filter Enable Switch (Il primo Switch a destra - Pin V17)
set_property PACKAGE_PIN V17 [get_ports filter_en]					
set_property IOSTANDARD LVCMOS33 [get_ports filter_en]

## VGA Outputs
## Rosso
set_property PACKAGE_PIN G19 [get_ports {vga_red[0]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vga_red[0]}]
set_property PACKAGE_PIN H19 [get_ports {vga_red[1]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vga_red[1]}]
set_property PACKAGE_PIN J19 [get_ports {vga_red[2]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vga_red[2]}]
set_property PACKAGE_PIN N19 [get_ports {vga_red[3]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vga_red[3]}]

## Verde
set_property PACKAGE_PIN J17 [get_ports {vga_green[0]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vga_green[0]}]
set_property PACKAGE_PIN H17 [get_ports {vga_green[1]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vga_green[1]}]
set_property PACKAGE_PIN G17 [get_ports {vga_green[2]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vga_green[2]}]
set_property PACKAGE_PIN D17 [get_ports {vga_green[3]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vga_green[3]}]

## Blu
set_property PACKAGE_PIN N18 [get_ports {vga_blue[0]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vga_blue[0]}]
set_property PACKAGE_PIN L18 [get_ports {vga_blue[1]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vga_blue[1]}]
set_property PACKAGE_PIN K18 [get_ports {vga_blue[2]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vga_blue[2]}]
set_property PACKAGE_PIN J18 [get_ports {vga_blue[3]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vga_blue[3]}]

## Sincronismi
set_property PACKAGE_PIN P19 [get_ports h_sync]					
set_property IOSTANDARD LVCMOS33 [get_ports h_sync]
set_property PACKAGE_PIN R19 [get_ports v_sync]					
set_property IOSTANDARD LVCMOS33 [get_ports v_sync]