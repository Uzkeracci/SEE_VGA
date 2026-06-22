----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.05.2026 19:00:17
-- Design Name: 
-- Module Name: sobel_filter - Behavioral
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

entity sobel_filter is
    Port (
        clk        : in  STD_LOGIC;
        reset      : in  STD_LOGIC;
        video_on   : in  STD_LOGIC;
        pixel_in   : in  STD_LOGIC_VECTOR (7 downto 0);
        pixel_out  : out STD_LOGIC_VECTOR (7 downto 0)
    );
end sobel_filter;

architecture Behavioral of sobel_filter is

    type line_buffer_type is array (0 to 127) of unsigned(7 downto 0);
    signal line_buffer_1 : line_buffer_type := (others => (others => '0'));
    signal line_buffer_2 : line_buffer_type := (others => (others => '0'));
    
    signal col_ptr : integer range 0 to 127 := 0;

    -- Registri matrice 3x3
    signal r1_c1, r1_c2, r1_c3 : integer := 0;
    signal r2_c1, r2_c2, r2_c3 : integer := 0;
    signal r3_c1, r3_c2, r3_c3 : integer := 0;

    -- CONTATORI INTERNI PER IL PADDING (Nuovi!)
    -- Ci dicono esattamente dove si trova il centro della matrice 3x3 nell'immagine 128x128
    signal img_x : integer range 0 to 127 := 0;
    signal img_y : integer range 0 to 127 := 0;

begin

    -- 1. PROCESSO LINE BUFFERS, SHIFT REGISTERS E COORDINATE INTERNE
    process(clk, reset)
    begin
        if reset = '1' then
            col_ptr <= 0;
            img_x   <= 0;
            img_y   <= 0;
            r1_c1 <= 0; r1_c2 <= 0; r1_c3 <= 0;
            r2_c1 <= 0; r2_c2 <= 0; r2_c3 <= 0;
            r3_c1 <= 0; r3_c2 <= 0; r3_c3 <= 0;
        elsif rising_edge(clk) then
            if video_on = '1' then
                
                -- Caricamento nello shift register
                r3_c3 <= to_integer(unsigned(pixel_in));
                r2_c3 <= to_integer(line_buffer_1(col_ptr));
                r1_c3 <= to_integer(line_buffer_2(col_ptr));

                -- Spostamento nei Line Buffer
                line_buffer_2(col_ptr) <= line_buffer_1(col_ptr);
                line_buffer_1(col_ptr) <= unsigned(pixel_in);

                -- Avanzamento puntatore di memoria
                if col_ptr = 127 then
                    col_ptr <= 0;
                else
                    col_ptr <= col_ptr + 1;
                end if;

                -- Gestione delle coordinate locali all'interno della ROM 128x128
                if img_x = 127 then
                    img_x <= 0;
                    if img_y = 127 then
                        img_y <= 0;
                    else
                        img_y <= img_y + 1;
                    end if;
                else
                    img_x <= img_x + 1;
                end if;

                -- Sliding Window shift
                r1_c1 <= r1_c2; r1_c2 <= r1_c3;
                r2_c1 <= r2_c2; r2_c2 <= r2_c3;
                r3_c1 <= r3_c2; r3_c2 <= r3_c3;
            end if;
        end if;
    end process;

    -- 2. PROCESSO SOBEL CON EDGE PADDING
    process(clk, reset)
        variable Gx : integer := 0;
        variable Gy : integer := 0;
        variable G  : integer := 0;
    begin
        if reset = '1' then
            pixel_out <= (others => '0');
        elsif rising_edge(clk) then
            if video_on = '1' then
                
                -- CONDIZIONE DI PADDING: Se siamo sul bordo esterno del quadrato da 128x128,
                -- la matrice 3x3 è parzialmente incompleta. Forziamo l'uscita a NERO.
                if (img_x = 0 or img_x = 127 or img_y = 0 or img_y = 127) then
                    pixel_out <= "00000000";
                else
                    -- Maschera Sobel Orizzontale (Gx)
                    Gx := (r1_c3 - r1_c1) + (2 * r2_c3 - 2 * r2_c1) + (r3_c3 - r3_c1);

                    -- Maschera Sobel Verticale (Gy)
                    Gy := (r1_c1 + 2 * r1_c2 + r1_c3) - (r3_c1 + 2 * r3_c2 + r3_c3);

                    -- Valore assoluto |Gx| + |Gy|
                    if Gx < 0 then Gx := -Gx; end if;
                    if Gy < 0 then Gy := -Gy; end if;
                    G := Gx + Gy;

                    -- Thresholding
                    if G > 150 then 
                        pixel_out <= "11111111"; -- Bianco (Bordo rilevato correttamente)
                    else
                        pixel_out <= "00000000"; -- Nero
                    end if;
                end if;
            else
                pixel_out <= (others => '0');
            end if;
        end if;
    end process;

end Behavioral;