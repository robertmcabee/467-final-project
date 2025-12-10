
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

LIBRARY altera;
USE altera.altera_primitives_components.all;

entity button_avalon is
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
		push_button : in std_logic
	);
end entity button_avalon;

architecture button_avalon_arch of button_avalon is
	signal counter : unsigned(31 downto 0) := "00000000000000000000000000000000"; -- counts from 0 to 3
	constant max_count : unsigned(31 downto 0) := "00000000000000000000000000000011"; -- max count 
	
   component async_conditioner is
   	generic (
	    CLK_FREQUENCY : positive := 50_000_000;
	    DEBOUNCE_TIME : time := 100 ms
         );
     	port (
	    clk : in std_logic;
	    rst : in std_logic;
	    async : in std_logic;
	    sync : out std_logic
	);
    end component async_conditioner;
	
    signal synced_signal : std_logic := '0';
	 constant CLK_FREQUENCY : natural := 50_000_000;
	 constant DEBOUNCE_TIME : time := 100 ms;

	begin
	
		SYNC_PULSE_OBJ : async_conditioner
  	    generic map (
  	    CLK_FREQUENCY => CLK_FREQUENCY,
  	    DEBOUNCE_TIME => DEBOUNCE_TIME
  	    )
  	    port map (
  		clk => clk,
		rst => rst,
  		async => push_button,
  		sync => synced_signal
  	    );
	
	
		avalon_register_read : process(clk)
			begin
				if rising_edge(clk) and avs_read = '1' then
					case avs_address is
						when "00" => avs_readdata <= std_logic_vector(counter);
						when others => avs_readdata <= (others => '0');-- return zeros for unused registers
					end case;
				end if;
			end process;
			
		button_counter : process(clk, rst)
			begin
				if rst = '1' then 
					counter  <= "00000000000000000000000000000000";
				elsif rising_edge(clk) then
					if synced_signal = '1' and counter < max_count then
						counter <= counter + 1;
					elsif synced_signal = '1' then
						counter <= "00000000000000000000000000000000";
					end if;
				end if;
			end process;
			
end architecture button_avalon_arch;