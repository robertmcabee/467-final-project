library ieee;
use ieee.std_logic_1164.all;

entity debouncer is
     generic (
	CLK_FREQUENCY : positive := 50_000_000;
	DEBOUNCE_TIME : time := 1 us -- use 100 ms generally, but test bench tests 1 us. Still, TB overwrite this. This was just a check
     );
     port (
	clk : in std_logic;
	rst : in std_logic;
	input : in std_logic;
	debounced : out std_logic
     );
end entity debouncer;


architecture debouncer_arch of debouncer is

     constant COUNT_TIME : time := (DEBOUNCE_TIME - (1 sec / CLK_FREQUENCY)* 3 / 2);

     type State_Type is (listen_high, wait_high, listen_low, wait_low);
     signal current_state, next_state : State_Type;

     signal counter_enable : boolean;
     signal counter_done : boolean;

     component timed_counter is
	generic (
	     CLK_FREQUENCY : natural := 50_000_000;
	     COUNT_TIME : time
     	);
     	port (
	     clk : in std_logic;
	     enable : in boolean;
	     done : out boolean
     	);
     end component;


     begin

	DEBOUNCE_COUNTER : component timed_counter
  	     generic map (
  	     CLK_FREQUENCY => CLK_FREQUENCY,
  	     COUNT_TIME => COUNT_TIME
  	     )
  	     port map (
  		clk => clk,
  		enable => counter_enable,
  		done => counter_done
  	     );


	DEBOUNCE_MEMORY : process(clk, rst)
	     begin
	     	if (rst = '1') then 
		     current_State <= listen_high;
	     	elsif (rising_edge(clk)) then
		     current_State <= next_state;
	     	end if;
	end process;

	NEXT_STATE_LOGIC : process(current_state, input, counter_done)
	     begin
	     case (current_state) is
		when listen_high => 
				if (input = '0') then
				     next_state <= listen_high;
				else
				     next_state <= wait_high;
				end if;
		when wait_high => 
				if (counter_done) then
				     next_state <= listen_low;
				else
				     next_state <= wait_high;
				end if;
		when listen_low => 
				if (input = '1') then
				     next_state <= listen_low;
				else
				     next_state <= wait_low;
				end if;
		when wait_low => 
				if (counter_done) then
				     next_state <= listen_high;
				else
				     next_state <= wait_low;
				end if;
		when others => next_state <= listen_high;
	     end case;
	end process;
	
	OUTPUT_LOGIC : process(current_state)
	     begin
	     case (current_state) is
		when listen_high => 
				if (input = '0') then
				     debounced <= '0';
				     counter_enable <= false;
				else 
				     debounced <= '1';
				     counter_enable <= true;
				end if;
		when wait_high => 
				debounced <= '1';
				counter_enable <= true;
		when listen_low => 
				if (input = '1') then
				     debounced <= '1';
				     counter_enable <= false;
				else 
				     debounced <= '0';
				     counter_enable <= true;
				end if;
		when wait_low => 
				debounced <= '0';
				counter_enable <= true;
		when others => 
				debounced <= '0';
				counter_enable <= false;
	     end case;
	end process;


end architecture debouncer_arch;