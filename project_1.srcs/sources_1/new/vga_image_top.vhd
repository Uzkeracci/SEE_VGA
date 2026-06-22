----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.05.2026 18:15:35
-- Design Name: 
-- Module Name: vga_image_top - Behavioral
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

entity vga_image_top is
    Port ( 
        clk_100MHz : in  STD_LOGIC;
        reset      : in  STD_LOGIC;
        filter_en  : in  STD_LOGIC; -- Interruttore della Basys 3
        h_sync     : out STD_LOGIC;
        v_sync     : out STD_LOGIC;
        vga_red    : out STD_LOGIC_VECTOR (3 downto 0);
        vga_green  : out STD_LOGIC_VECTOR (3 downto 0);
        vga_blue   : out STD_LOGIC_VECTOR (3 downto 0)
    );
end vga_image_top;

architecture Structural of vga_image_top is

    -- Componenti interni
    component vga_controller
        Port ( 
            clk_100MHz : in  STD_LOGIC;
            reset      : in  STD_LOGIC;
            h_sync     : out STD_LOGIC;
            v_sync     : out STD_LOGIC;
            video_on   : out STD_LOGIC;
            pixel_x    : out STD_LOGIC_VECTOR (9 downto 0);
            pixel_y    : out STD_LOGIC_VECTOR (9 downto 0)
        );
    end component;

    component image_rom
        PORT (
            clka  : IN STD_LOGIC;
            addra : IN STD_LOGIC_VECTOR(13 DOWNTO 0);
            douta : OUT STD_LOGIC_VECTOR(7 DOWNTO 0)
        );
    end component;

    component sobel_filter
        Port (
            clk        : in  STD_LOGIC;
            reset      : in  STD_LOGIC;
            video_on   : in  STD_LOGIC;
            pixel_in   : in  STD_LOGIC_VECTOR (7 downto 0);
            pixel_out  : out STD_LOGIC_VECTOR (7 downto 0)
        );
    end component;

    -- Reti di collegamento
    signal video_on_net : std_logic;
    signal h_sync_net   : std_logic;
    signal v_sync_net   : std_logic;
    signal x_net        : std_logic_vector(9 downto 0);
    signal y_net        : std_logic_vector(9 downto 0);
    
    -- Conversioni native in unsigned per evitare cast continui
    signal x_unsigned   : unsigned(9 downto 0);
    signal y_unsigned   : unsigned(9 downto 0);
    
    signal rom_addr     : unsigned(13 downto 0) := (others => '0');
    signal pixel_rom    : std_logic_vector(7 downto 0);
    signal pixel_sobel  : std_logic_vector(7 downto 0);
    signal pixel_final  : std_logic_vector(7 downto 0);
    
    -- Generazione Clock
    signal clk_div      : unsigned(1 downto 0) := (others => '0');
    signal clk_25MHz    : std_logic := '0';
    signal in_window    : std_logic;

    -- Sincronizzatore switch esterno per prevenire metastabilità
    signal filter_en_sync : std_logic := '0';

    -- Pipeline di ritardo a 3 stadi bilanciata
    signal h_sync_delay  : std_logic_vector(1 to 3) := (others => '1');
    signal v_sync_delay  : std_logic_vector(1 to 3) := (others => '1');
    signal video_on_delay: std_logic_vector(1 to 3) := (others => '0');
    signal window_delay  : std_logic_vector(1 to 3) := (others => '0');
    signal rom_pixel_delay : std_logic_vector(7 downto 0);

begin

    -- Assegnazioni fisse dei segnali convertiti
    x_unsigned <= unsigned(x_net);
    y_unsigned <= unsigned(y_net);

    -- Divisore di clock (100MHz -> 25MHz)
    process(clk_100MHz, reset)
    begin
        if reset = '1' then
            clk_div <= (others => '0');
            clk_25MHz <= '0';
        elsif rising_edge(clk_100MHz) then
            clk_div <= clk_div + 1;
            clk_25MHz <= clk_div(1);
        end if;
    end process;

    -- Istanziazioni standard
    vga_inst : vga_controller
        port map (
            clk_100MHz => clk_100MHz, reset => reset,
            h_sync => h_sync_net, v_sync => v_sync_net,
            video_on => video_on_net, pixel_x => x_net, pixel_y => y_net
        );

    rom_inst : image_rom
        port map (clka => clk_25MHz, addra => std_logic_vector(rom_addr), douta => pixel_rom);

    sobel_inst : sobel_filter
        port map (
            clk => clk_25MHz, reset => reset, video_on => video_on_net,
            pixel_in => pixel_rom, pixel_out => pixel_sobel
        );

    -- Logica della finestra geometrica (Ottimizzata senza variabili d'appoggio)
    process(clk_25MHz)
    begin
        if rising_edge(clk_25MHz) then
            if (x_unsigned >= 256 and x_unsigned < 384) and (y_unsigned >= 176 and y_unsigned < 304) then
                in_window <= '1';
            else
                in_window <= '0';
            end if;
        end if;
    end process;

    -- Calcolo dell'indirizzo ROM sincrono
    process(clk_25MHz)
    begin
        if rising_edge(clk_25MHz) then
            if in_window = '1' then
                rom_addr <= (y_unsigned(6 downto 0) - 176) * 128 + (x_unsigned(6 downto 0) - 256);
            else
                rom_addr <= (others => '0');
            end if;
        end if;
    end process;

    -- PROCESSO PIPELINE REGISTRAZIONE E SINCRONIZZAZIONE GENERALE
    process(clk_25MHz, reset)
    begin
        if reset = '1' then
            h_sync_delay    <= (others => '1');
            v_sync_delay    <= (others => '1');
            video_on_delay  <= (others => '0');
            window_delay    <= (others => '0');
            rom_pixel_delay <= (others => '0');
            filter_en_sync  <= '0';
            pixel_final     <= (others => '0');
        elsif rising_edge(clk_25MHz) then
            -- Sincronizziamo lo switch meccanico col clock di sistema
            filter_en_sync <= filter_en;

            -- Avanzamento degli shift register di controllo
            h_sync_delay   <= h_sync_net   & h_sync_delay(1 to 2);
            v_sync_delay   <= v_sync_net   & v_sync_delay(1 to 2);
            video_on_delay <= video_on_net & video_on_delay(1 to 2);
            window_delay   <= in_window    & window_delay(1 to 2);
            
            -- Ritardiamo l'immagine originale per allinearla a Sobel (Stadio 3 della pipeline)
            rom_pixel_delay <= pixel_rom;

            -- MULTIPLEXER SINCRONO (Zero Glitch visivi su schermo)
            if filter_en_sync = '1' then
                pixel_final <= pixel_sobel;
            else
                pixel_final <= rom_pixel_delay;
            end if;
        end if;
    end process;

    -- Collegamento uscite stabili della pipeline
    h_sync <= h_sync_delay(3);
    v_sync <= v_sync_delay(3);

    -- Generazione del segnale video finale RGB
    process(video_on_delay, window_delay, pixel_final)
    begin
        if video_on_delay(3) = '0' then
            vga_red   <= "0000";
            vga_green <= "0000";
            vga_blue  <= "0000";
        else
            if window_delay(3) = '1' then
                vga_red   <= pixel_final(7 downto 4);
                vga_green <= pixel_final(7 downto 4);
                vga_blue  <= pixel_final(7 downto 4);
            else
                vga_red   <= "0000";
                vga_green <= "0000";
                vga_blue  <= "0011"; -- Sfondo Blu fisso
            end if;
        end if;
    end process;

end Structural;