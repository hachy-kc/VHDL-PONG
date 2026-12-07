--------------------------------------------------------------------------------
-- Company: 		TMU
-- Engineer:		Hachi Ndu
--
-- Create Date:   14:27:28 11/23/2020
-- Design Name:   
-- Module Name:   E:/COE 758/Labs/Project2/Game_tb.vhd
-- Project Name:  Project2
-- Target Device:  
-- Tool versions:  
-- Description:   
-- 
-- VHDL Test Bench Created by ISE for module: Gayme
-- 
-- Dependencies:
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
--
-- Notes: 
-- This testbench has been automatically generated using types std_logic and
-- std_logic_vector for the ports of the unit under test.  Xilinx recommends
-- that these types always be used for the top-level I/O of a design in order
-- to guarantee that the testbench will bind correctly to the post-implementation 
-- simulation model.
--------------------------------------------------------------------------------
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.std_logic_textio.ALL;
USE std.textio.all;
 
-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--USE ieee.numeric_std.ALL;
 
ENTITY Game_tb IS
END Game_tb;
 
ARCHITECTURE behavior OF Game_tb IS 
 
    -- Component Declaration for the Unit Under Test (UUT)
 
    COMPONENT Game
    PORT(
         clk : IN  std_logic;
         P1_Up : IN  std_logic;
         P1_Down : IN  std_logic;
         P2_Up : IN  std_logic;
         P2_Down : IN  std_logic;
         power : IN  std_logic;
         H_sync_VGA : OUT  std_logic;
         V_sync_VGA : OUT  std_logic;
         Red_VGA : OUT  std_logic_vector(2 downto 0);
         Green_VGA : OUT  std_logic_vector(2 downto 0);
         Blue_VGA : OUT  std_logic_vector(1 downto 0);
         H_pixel : OUT  std_logic_vector(9 downto 0);
         V_pixel : OUT  std_logic_vector(9 downto 0)
        );
    END COMPONENT;
    

   --Inputs
   signal clk : std_logic := '0';
   signal P1_Up : std_logic := '0';
   signal P1_Down : std_logic := '0';
   signal P2_Up : std_logic := '0';
   signal P2_Down : std_logic := '0';
   signal power : std_logic := '0';

 	--Outputs
   signal H_sync_VGA : std_logic;
   signal V_sync_VGA : std_logic;
   signal Red_VGA : std_logic_vector(2 downto 0);
   signal Green_VGA : std_logic_vector(2 downto 0);
   signal Blue_VGA : std_logic_vector(1 downto 0);
   signal H_pixel : std_logic_vector(9 downto 0);
   signal V_pixel : std_logic_vector(9 downto 0);

   -- Clock period definitions
   constant clk_period : time := 10 ns;
 
BEGIN
 
	-- Instantiate the Unit Under Test (UUT)
   uut: pong PORT MAP (
          clk => clk,
          P1_Up => P1_Up,
          P1_Down => P1_Down,
          P2_Up => P2_Up,
          P2_Down => P2_Down,
          power => power,
          H_sync_VGA => H_sync_VGA,
          V_sync_VGA => V_sync_VGA,
          Red_VGA => Red_VGA,
          Green_VGA => Green_VGA,
          Blue_VGA => Blue_VGA,
          H_pixel => H_pixel,
          V_pixel => V_pixel
        );

   -- Clock process definitions
	process(clk)
		file file_pointer: text is out "write.txt";
		variable line_el: line;
	begin
		if rising_edge(clk) then
			write(line_el, now);
			write(line_el, ":");
			write(line_el, " ");
			write(line_el, H_sync_VGA);
			write(line_el, " ");
			write(line_el, V_sync_VGA);
			write(line_el, " ");
			write(line_el, Red_VGA);
			write(line_el, " ");
			write(line_el, Green_VGA);
			write(line_el, " ");
			write(line_el, Blue_VGA);
			writeline(file_pointer, line_el);
		end if;
	end process;
	
   clk_process :process
   begin
		clk <= '0';
		wait for clk_period/2;
		clk <= '1';
		wait for clk_period/2;
   end process;
 

   -- Stimulus process
   stim_proc: process
   begin		
      -- hold reset state for 10 ns.
		power <= '0';
      wait for 10 ns;	
		power <= '1';

      wait for clk_period*10;

      -- insert stimulus here 

      wait;
   end process;

END;
