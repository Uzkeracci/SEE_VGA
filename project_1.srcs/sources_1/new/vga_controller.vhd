----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 26.05.2026 18:28:05
-- Design Name: 
-- Module Name: vga_controller - Behavioral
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
use IEEE.NUMERIC_STD.ALL;

entity vga_controller is
    Port ( 
        clk_100MHz : in  STD_LOGIC; -- Clock nativo della Basys 3
        reset      : in  STD_LOGIC;
        h_sync     : out STD_LOGIC; -- Segnale fisico per il monitor
        v_sync     : out STD_LOGIC; -- Segnale fisico per il monitor
        video_on   : out STD_LOGIC; -- Alto quando siamo nell'area visibile (640x480)
        pixel_x    : out STD_LOGIC_VECTOR (9 downto 0); -- Coordinata X corrente
        pixel_y    : out STD_LOGIC_VECTOR (9 downto 0)  -- Coordinata Y corrente
    );
end vga_controller;

architecture Behavioral of vga_controller is

    -- Costanti di temporizzazione per 640x480 @ 60Hz
    constant HD : integer := 640; -- Area Visibile Orizzontale
    constant HF : integer := 16;  -- Front Porch
    constant HB : integer := 48;  -- Back Porch
    constant HR : integer := 96;  -- Retrace (Sync pulse)
    constant HMAX : integer := HD + HF + HB + HR; -- Totale pixel per riga (800)

    constant VD : integer := 480; -- Area Visibile Verticale
    constant VF : integer := 10;  -- Front Porch
    constant VB : integer := 33;  -- Back Porch
    constant VR : integer := 2;   -- Retrace (Sync pulse)
    constant VMAX : integer := VD + VF + VB + VR; -- Totale righe per frame (525)

    -- Segnali interni
    signal clk_25MHz   : std_logic := '0';
    signal clk_div     : unsigned(1 downto 0) := (others => '0');
    signal h_cnt_reg   : unsigned(9 downto 0) := (others => '0');
    signal v_cnt_reg   : unsigned(9 downto 0) := (others => '0');
    signal h_sync_reg  : std_logic := '0';
    signal v_sync_reg  : std_logic := '0';

begin

    -- 1. Divisore di Clock: da 100MHz a 25MHz (basta un contatore a 2 bit)
    process(clk_100MHz, reset)
    begin
        if reset = '1' then
            clk_div <= (others => '0');
            clk_25MHz <= '0';
        elsif rising_edge(clk_100MHz) then
            clk_div <= clk_div + 1;
            clk_25MHz <= clk_div(1); -- Il bit più significativo oscilla a 25MHz
        end if;
    end process;

    -- 2. Contatori di scansione Orizzontale e Verticale
    process(clk_25MHz, reset)
    begin
        if reset = '1' then
            h_cnt_reg <= (others => '0');
            v_cnt_reg <= (others => '0');
        elsif rising_edge(clk_25MHz) then
            if h_cnt_reg = (HMAX - 1) then
                h_cnt_reg <= (others => '0');
                if v_cnt_reg = (VMAX - 1) then
                    v_cnt_reg <= (others => '0');
                else
                    v_cnt_reg <= v_cnt_reg + 1;
                end if;
            else
                h_cnt_reg <= h_cnt_reg + 1;
            end if;
        end if;
    end process;

    -- 3. Generazione dei segnali di Sincronismo (Attivi Bassi nello standard VGA)
    h_sync_reg <= '0' when (h_cnt_reg >= (HD + HF)) and (h_cnt_reg < (HD + HF + HR)) else '1';
    v_sync_reg <= '0' when (v_cnt_reg >= (VD + VF)) and (v_cnt_reg < (VD + VF + VR)) else '1';

    -- 4. Segnale di validità video (Siamo dentro lo schermo 640x480?)
    video_on <= '1' when (h_cnt_reg < HD) and (v_cnt_reg < VD) else '0';

    -- Output logici verso gli altri moduli dell'FPGA
    h_sync  <= h_sync_reg;
    v_sync  <= v_sync_reg;
    pixel_x <= std_logic_vector(h_cnt_reg);
    pixel_y <= std_logic_vector(v_cnt_reg);

end Behavioral;
