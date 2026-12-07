----------------------------------------------------------------------------------
-- Company: 	TMU
-- Engineer: 	Hachi Ndu

-- 
-- Create Date:    16:09:09 11/04/2025 
-- Design Name: 	-- Module Name:    pong - Behavioral 
-- Project Name:  PONG.VHD
-- Target Devices: 
-- Tool versions: 
-- Description:  WORKING PONG GAME 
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx primitives in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity pong is
    Port ( clk : in  STD_LOGIC; --"clk" LOC = "c9"
           Player1_UPDOWN : in  STD_LOGIC; --"SW0" LOC = "N17"
			  READY_Player1 : in  STD_LOGIC; --"SW1" LOC = "H18"
           
           READY_Player2 : in  STD_LOGIC; --"SW2" LOC = "L14"
           Player2_UPDOWN : in  STD_LOGIC; --"SW3" LOC = "L13"
			  
           R_OUT : out  STD_LOGIC_VECTOR (7 downto 0); --Rout<7-0>
           G_OUT : out  STD_LOGIC_VECTOR (7 downto 0); --Gout<7-0>
           B_OUT : out  STD_LOGIC_VECTOR (7 downto 0); --Bout<7-0>
			  
           H_sync : out  STD_LOGIC; --"H" LOC = "c5"
           V_sync : out  STD_LOGIC; --"V" LOC = "d5"
			  
           PXL_clk : out  STD_LOGIC); --"DAC_CLK" LOC = "a4"
end pong;
--Port (
 --       Switches : in STD_LOGIC_VECTOR(3 downto 0);
 --       DAC_Clk  : out STD_LOGIC;
  --      Clk      : in STD_LOGIC; -- 50 MHz Input
  --      Rout     : out STD_LOGIC_VECTOR(7 downto 0);
   --     Gout     : out STD_LOGIC_VECTOR(7 downto 0);
   --     Bout     : out STD_LOGIC_VECTOR(7 downto 0);
    --    Vsync    : out STD_LOGIC;
    --    Hsync    : out STD_LOGIC
   -- );

architecture Behavioral of pong is

    -- Position Counters ------------------------------------------------------
    signal HorizontalPosCounter, VerticalPosCounter : integer := 0;
    signal x, y : integer := 0; -- Simplified x and y coordinates

    -- Horizontal Position Counter Constants ----------------------------------
    constant HD  : integer := 640;
    constant HFP : integer := 16;
    constant HBP : integer := 48;
    constant HSP : integer := 96;

    -- Vertical Position Counter Constants ------------------------------------
    constant VD  : integer := 480;
    constant VFP : integer := 10;
    constant VBP : integer := 33;
    constant VSP : integer := 2;

    -- Video control signal ---------------------------------------------------
    signal Video_On   : STD_LOGIC:= '0';
    signal counter    : integer := 0;
    signal Pixel_Clk  : STD_LOGIC := '0';
    
    signal Rout : STD_LOGIC_VECTOR(7 downto 0);
    signal Gout : STD_LOGIC_VECTOR(7 downto 0);
	 signal Bout : STD_LOGIC_VECTOR(7 downto 0);
	 
	 signal Hsync : STD_LOGIC;
    signal Vsync : STD_LOGIC;
	
    -- External Devices (ILA and ICON) ----------------------------------------
    signal control0 : std_logic_vector(35 downto 0);
    signal ila_data : std_logic_vector(47 downto 0);
    signal trig0 : std_logic_vector(7 downto 0);

    -- Player and Ball Positions ----------------------------------------------
    signal ball_x_velocity, ball_y_velocity : integer := 1;
    signal ball_x, ball_y : integer := 0;
    signal player1_y, player2_y : integer := 240; -- Start at center of screen (paddle positions)
    
    signal pause_counter : integer := 0;
    constant pause_delay : integer := 20; -- 400 ns score delay

    signal input_delay_counter : integer := 0;
    constant input_delay : integer := 300000; -- 6 ms input delay

    signal ball_delay_counter : integer := 0;
    constant ball_delay : integer := 150000; -- 3 ms ball delay

component icon
  port (
    CONTROL0: inout std_logic_vector(35 downto 0));

end component;

component ila
  port (
    CONTROL: inout std_logic_vector(35 downto 0);
    CLK: in std_logic;
    DATA: in std_logic_vector(47 downto 0);
    TRIG0: in std_logic_vector(7 downto 0));

end component;

begin

-- External Device Instances -------------------------------------------------
system_icon : icon
  port map (
    CONTROL0 => CONTROL0);
	 
system_ila : ila
  port map (
    CONTROL => CONTROL0,
    CLK => CLK,
    DATA => ila_data,
    TRIG0 => trig0);

-- Generate Pixel Clock (25 MHz from 50 MHz input) - 640x480 @ 60 Hz --------
process (Clk)
begin
    if rising_edge(Clk) then
	     counter <= counter + 1;
        if counter mod 2 = 0 then
            Pixel_Clk <= not Pixel_Clk;
            counter <= 0;
        end if;
    end if;
end process;

-- Horizontal and Vertical Position Counters ---------------------------------
process (Pixel_Clk)
begin
    if rising_edge(Pixel_Clk) then
        if HorizontalPosCounter < (HD + HFP + HBP + HSP - 1) then
				HorizontalPosCounter <= HorizontalPosCounter + 1;
		  else
            HorizontalPosCounter <= 0;
            if VerticalPosCounter < (VD + VFP + VBP + VSP - 1) then
					VerticalPosCounter <= VerticalPosCounter + 1;
            else
					VerticalPosCounter <= 0;
            end if;
        end if;
    end if;
end process;

-- Horizontal Synchronization -----------------------------------------------
process (Pixel_Clk)
begin
    if rising_edge(Pixel_Clk) then
        if HorizontalPosCounter < (HD + HFP) or HorizontalPosCounter > (HD + HFP + HSP) then
            Hsync <= '1';
        else
            Hsync <= '0';
        end if;
    end if;
end process;

-- Vertical Synchronization -------------------------------------------------
process (Pixel_Clk)
begin
    if rising_edge(Pixel_Clk) then
        if VerticalPosCounter < (VD + VFP) or VerticalPosCounter > (VD + VFP + VSP) then
            Vsync <= '1';
        else
            Vsync <= '0';
        end if;
    end if;
end process;

-- Video On -----------------------------------------------------------------
process (Pixel_Clk)
begin
    if rising_edge(Pixel_Clk) then
        if HorizontalPosCounter < HD and VerticalPosCounter < VD then
            Video_On <= '1';
        else
            Video_On <= '0';
        end if;
    end if;
end process;

-- Draw (static and dynamic) ------------------------------------------------
process (Pixel_Clk)
begin
    if rising_edge(Pixel_Clk) then
        if Video_On = '1' then
				if (y < 10 or y > 470) then
					Rout <= "00000000";
					Gout <= "11111111";
					Bout <= "00000000";

                -- Game Border (White) --------------------------------------
                elsif (((y > 15 AND y < 30) AND (x > 30 AND x < 610)) OR
                      ((y < 465 AND y > 450) AND (x > 30 AND x < 610)) OR
                      (((y > 15 AND y < 160) OR (y > 320 AND y < 465)) AND (x > 30 AND x < 45)) OR
                      (((y > 15 AND y < 160) OR (y > 320 AND y < 465)) AND (x > 595 AND x < 610))) then
                    
                    Rout <= "11111111";
                    Gout <= "11111111";
                    Bout <= "11111111";

                -- Centerline (center = 640/2 +-2) 5 lines ------------------
                elsif ((x > 318 AND x < 322) AND ((y > 60 AND y < 100) OR
                      (y > 140 AND y < 180) OR (y > 220 AND y < 260) OR
                      (y > 300 AND y < 340) OR (y > 380 AND y < 420))) then
                    
                    Rout <= "00000000";
                    Gout <= "00000000";
                    Bout <= "00000000";

                -- Draw Paddle 1 (Red) --------------------------------------
                elsif ((y > (player1_y - 50) AND y < (player1_y + 50)) AND
                      (x > 60 AND x < 70)) then
                    Rout <= "11111111";
                    Gout <= "00000000";
                    Bout <= "00000000";

                -- Draw Paddle 2 (Blue) -------------------------------------
                elsif ((y > (player2_y - 50) AND y < (player2_y + 50)) AND
                      (x > 570 AND x < 580)) then
                    Rout <= "00000000";
                    Gout <= "00000000";
                    Bout <= "11111111";
                    
                -- Draw Ball ------------------------------------------------
                elsif (((y > (ball_y - 10)) AND (y < (ball_y + 10)) AND (x > (ball_x - 10)) AND (x < (ball_x + 10)))) then
                    if (pause_counter > 0) then -- Goal was recently scored
                        Rout <= "11111111";
                        Gout <= "00000000";
                        Bout <= "00000000";
                    else
                        Rout <= "11111111";
                        Gout <= "11111111";
                        Bout <= "00000000";
                    end if;
                        
                -- Make all else green --------------------------------------
                else
                    Rout <= "00000000";
                    Gout <= "11111111";
                    Bout <= "00000000";
				end if;
        else -- When the screen is off (easier to debug)
            Rout <= "00000000";
            Gout <= "00000000";
            Bout <= "00000000";
        end if;
    end if;
end process;

-- Pong Game Logic ----------------------------------------------------------
process (Pixel_Clk)
begin
    if rising_edge(Pixel_Clk) then
        ball_delay_counter <= ball_delay_counter + 1;
        if (ball_delay_counter > ball_delay) then
            ball_delay_counter <= 0;

            ball_x <= ball_x + ball_x_velocity;
            ball_y <= ball_y + ball_y_velocity;

            -- Check if player 1 scored a goal (Goal position 160<y<320) (4 for ball size)
            if (((ball_x + ball_x_velocity - 4) < 20) AND ((ball_y + ball_y_velocity - 4) > 160) AND
                ((ball_y + ball_y_velocity + 4) < 320)) then
                
                pause_counter <= pause_counter + 1;
                ball_x_velocity <= 0;
                ball_y_velocity <= 0;

                if (pause_counter = pause_delay) then
                    pause_counter <= 0;
                    ball_x <= 320;
                    ball_y <= 240;
                    ball_x_velocity <= 1;
                    ball_y_velocity <= 1;
                end if;
            end if;

            -- Check if player 2 scored a goal (Goal position 160<y<320) (4 for ball size)
            if (((ball_x + ball_x_velocity + 4) >= 620) AND ((ball_y + ball_y_velocity - 4) > 160) AND
                ((ball_y + ball_y_velocity + 4) < 320)) then
                
                pause_counter <= pause_counter + 1;
                ball_x_velocity <= 0;
                ball_y_velocity <= 0;

                if (pause_counter = pause_delay) then
                    pause_counter <= 0;
                    ball_x <= 320;
                    ball_y <= 240;
                    ball_x_velocity <= -1;
                    ball_y_velocity <= 1;
                end if;
            end if;
            
            -- Check if the ball hits player 1's paddle (paddle height = 50)
            if (ball_y >= (player1_y - 50)) AND (ball_y <= (player1_y + 50)) then
                    if (ball_x < 65 AND ball_x >= 55) then
                        ball_x_velocity <= -1;
                    elsif (ball_x >= 65 AND ball_x <= 75) then
                        ball_x_velocity <= 1;
                    end if;
            end if;

            -- Check if the ball hits player 2's paddle
            if (ball_y >= (player2_y - 50)) AND (ball_y <= (player2_y + 50)) then
                    if (ball_x > 575 AND ball_x <= 585 ) then
                        ball_x_velocity <= 1;
                    elsif (ball_x <= 575 AND ball_x >= 565) then
                        ball_x_velocity <= -1;
                    end if;
            end if;

            -- Check if the ball hits the borders of the screen
            -- Top and bottom borders
            if (ball_y <= 160 OR ball_y >= 320) then
                if ((ball_x + ball_x_velocity + 4) > 595) then
                    ball_x_velocity <= -1;
                elsif ((ball_x + ball_x_velocity - 4) < 45) then
                    ball_x_velocity <= 1;
                end if;
            end if;
            
            -- Left and right borders
            if ((ball_y + ball_y_velocity + 4 ) > 450) then
                ball_y_velocity <= -1;
            elsif ((ball_y + ball_y_velocity - 4) < 30) then
                ball_y_velocity <= 1;
            end if;
        end if;
    end if;
end process;

-- Player Paddle Logic ------------------------------------------------------
process (pixel_clk)
begin
    if rising_edge(pixel_clk) then
        input_delay_counter <= input_delay_counter + 1;
        if (input_delay_counter > input_delay) then
            input_delay_counter <= 0;

            -- Player 1 Paddle Movement
            if (READY_Player1 = '1') then
                if (Player1_UPDOWN = '0') then -- 0 to fix inversion issues
                    player1_y <= player1_y + 1;
                else
                    player1_y <= player1_y - 1;
                end if;
				-- reset player to center if not ready 
				else player1_y <= 240;
            end if;

            -- Player 2 Paddle Movement
            if (READY_Player2 = '1') then
                if (Player2_UPDOWN = '0') then -- 0 to fix inversion issues
                    player2_y <= player2_y + 1;
                else
                    player2_y <= player2_y - 1;
                end if;
				-- reset player to center if not ready 
				else player2_y <= 240;
            end if;

            -- If Players are at the top or bottom of the screen, stop them
            if(player1_y > 400) then player1_y <= 400; end if;
            if(player1_y < 80) then player1_y <= 80; end if;
            if(player2_y > 400) then player2_y <= 400; end if;
            if(player2_y < 80) then player2_y <= 80; end if;
        end if;
    end if;
end process;

-- Output Internal Signals --------------------------------------------------
--DAC_Clk <= pixel_clk;
PXL_clk <= pixel_clk;

--Vsync <= Vsync;
--Hsync <= Hsync;
H_sync <= Hsync;
V_sync <= Vsync;

--Rout <= R;
--Gout <= G;
--Bout <= B;
B_OUT <= Bout;
G_OUT <= Gout;
R_OUT <= Rout;

-- Route Internal Signals ---------------------------------------------------
x <= HorizontalPosCounter;
y <= VerticalPosCounter;

-- Route Internal Signals to ILA --------------------------------------------


ila_data(0) <= pixel_clk;
ila_data(10 downto 1) <= std_logic_vector(to_unsigned(HorizontalPosCounter, 10));
ila_data(20 downto 11) <= std_logic_vector(to_unsigned(VerticalPosCounter, 10));
ila_data(21) <= Hsync;
ila_data(22) <= Vsync;
ila_data(23) <= Video_On;
ila_data(31 downto 24) <= Rout;
ila_data(39 downto 32) <= Gout;
ila_data(47 downto 40) <= Bout;

end Behavioral;



