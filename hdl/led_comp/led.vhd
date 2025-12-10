
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity led is
	port (
		clk : in std_logic;
		rst : in std_logic;
		pattern_sel : in std_logic_vector(1 downto 0);
		led : out std_logic
	);
end entity led;

architecture led_arch of led is

	signal timer : unsigned(31 downto 0) := (others => '0');
 
	signal led_signal : std_logic := '0';
	
	begin
	
	led <= led_signal;
	
	OUTPUT_CONTROL : process(clk, rst)
		begin
			if (rst = '1') then
				timer <= (others => '0');
				led_signal <= '0';
			
			elsif (rising_edge(clk)) then
			
				if (unsigned(pattern_sel) = "00") then -- switch on/off at .5 seconds rate
					if timer = to_unsigned(50_000_000, 32) then
						timer <= (others => '0');
						led_signal <= '0';
						
					elsif timer = to_unsigned(25_000_000, 32) then
						timer <= timer + 1;
						led_signal <= '1';
					else
						timer <= timer + 1;
						led_signal <= led_signal;
					end if;
					
					
				
				elsif (unsigned(pattern_sel) = "01") then -- heartbeat
					if timer = to_unsigned(50_000_000, 32) then
						timer <= (others => '0');
						led_signal <= '0';
					elsif timer = to_unsigned(35_000_000, 32) then
						timer <= timer + 1;
						led_signal <= '1';
					elsif timer = to_unsigned(40_000_000, 32) then
						timer <= timer + 1;
						led_signal <= '0';
					elsif timer = to_unsigned(45_000_000, 32) then
						timer <= timer + 1;
						led_signal <= '1';
					else
						timer <= timer + 1;
						led_signal <= led_signal;
					end if;
					
				
				elsif (unsigned(pattern_sel) = "10") then -- inverse heartbeat
					if timer = to_unsigned(50_000_000, 32) then
						timer <= (others => '0');
						led_signal <= '1';
					elsif timer = to_unsigned(35_000_000, 32) then
						timer <= timer + 1;
						led_signal <= '0';
					elsif timer = to_unsigned(40_000_000, 32) then
						timer <= timer + 1;
						led_signal <= '1';
					elsif timer = to_unsigned(45_000_000, 32) then
						timer <= timer + 1;
						led_signal <= '0';
					else
						timer <= timer + 1;
						led_signal <= led_signal;
					end if;
					
				
				elsif (unsigned(pattern_sel) = "11") then -- single/double
					if timer = to_unsigned(100_000_000, 32) then
						timer <= (others => '0');
						led_signal <= '0';
					elsif timer = to_unsigned(25_000_000, 32) then
						timer <= timer + 1;
						led_signal <= '1';
					elsif timer = to_unsigned(50_000_000, 32) then
						timer <= timer + 1;
						led_signal <= '0';	
					elsif timer = to_unsigned(85_000_000, 32) then
						timer <= timer + 1;
						led_signal <= '1';
					elsif timer = to_unsigned(90_000_000, 32) then
						timer <= timer + 1;
						led_signal <= '0';
					elsif timer = to_unsigned(95_000_000, 32) then
						timer <= timer + 1;
						led_signal <= '1';
					else
						timer <= timer + 1;
						led_signal <= led_signal;
					end if;
				end if;
				
			end if;
		end process;
end architecture led_arch;