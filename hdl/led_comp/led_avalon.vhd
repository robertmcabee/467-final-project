
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use IEEE.std_logic_unsigned.all;

LIBRARY altera;
USE altera.altera_primitives_components.all;

entity led_avalon is
	port (
		clk : in std_logic;
		rst : in std_logic;
		-- avalon memory-mapped slave interface
		avs_read : in std_logic;
		avs_write : in std_logic;
		avs_address : in std_logic_vector(1 downto 0);
		avs_readdata : out std_logic_vector(31 downto 0);
		avs_writedata : in std_logic_vector(31 downto 0);
		-- external I/O; export to top-level
		led_out : out std_logic -- output signal to LED
	);
end entity led_avalon;

architecture led_avalon_arch of led_avalon is
	signal pattern_number : unsigned(31 downto 0) := "00000000000000000000000000000000"; -- between 0 and 3 (inclusive)

	component led
		port (
			clk : in std_logic;
			rst : in std_logic;
			pattern_sel : in std_logic_vector(1 downto 0);
			led : out std_logic
		);
	end component led;
	
	signal pattern_sel : std_logic_vector(1 downto 0);
	
	begin
	
		pattern_sel <= std_logic_vector(pattern_number(1 downto 0));
		
		avalon_register_read : process(clk)
			begin
				if rising_edge(clk) and avs_read = '1' then
					case avs_address is
						when "00" => avs_readdata <= std_logic_vector(pattern_number);
						when others => avs_readdata <= (others => '0');-- return zeros for unused registers
					end case;
				end if;
			end process;
			
			
		avalon_register_write : process(clk, rst) 
			begin
				if rst = '1' then 
					pattern_number  <= "00000000000000000000000000000000";
				elsif rising_edge(clk) and avs_write = '1' then
					case avs_address is
						when "00" => pattern_number <= unsigned(avs_writedata);
						when others => null;-- ignore writes to unused registers
					end case;
				end if;
			end process;
			
		
		LED_OUTPUT : component led
			port map (
			clk => clk,
			rst => rst,
			pattern_sel => pattern_sel,
			led => led_out
			);
	
	
end architecture led_avalon_arch;