----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 26.05.2026 18:32:23
-- Design Name: 
-- Module Name: tb_vga_controller - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_vga_controller is
-- Vuoto
end tb_vga_controller;

architecture Behavioral of tb_vga_controller is

    component vga_image_top
        Port ( 
            clk_100MHz : in  STD_LOGIC;
            reset      : in  STD_LOGIC;
            h_sync     : out STD_LOGIC;
            v_sync     : out STD_LOGIC;
            vga_red    : out STD_LOGIC_VECTOR (3 downto 0);
            vga_green  : out STD_LOGIC_VECTOR (3 downto 0);
            vga_blue   : out STD_LOGIC_VECTOR (3 downto 0)
        );
    end component;

    signal clk_tb   : std_logic := '0';
    signal rst_tb   : std_logic := '1';
    signal h_sync_tb: std_logic;
    signal v_sync_tb: std_logic;
    signal r_tb      : std_logic_vector(3 downto 0);
    signal g_tb      : std_logic_vector(3 downto 0);
    signal b_tb      : std_logic_vector(3 downto 0);

begin

    uut: vga_image_top PORT MAP (
          clk_100MHz => clk_tb,
          reset      => rst_tb,
          h_sync     => h_sync_tb,
          v_sync     => v_sync_tb,
          vga_red    => r_tb,
          vga_green  => g_tb,
          vga_blue   => b_tb
        );

    -- Clock a 100MHz (periodo 10ns)
    clk_process : process
    begin
        clk_tb <= '0';
        wait for 5 ns;
        clk_tb <= '1';
        wait for 5 ns;
    end process;

    -- Processo di stimolo del reset
    stim_proc: process
    begin		
        rst_tb <= '1';
        wait for 100 ns;	
        rst_tb <= '0';     
        wait;              
    end process;

end Behavioral;