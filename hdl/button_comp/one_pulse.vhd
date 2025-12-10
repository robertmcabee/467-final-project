library ieee;
use ieee.std_logic_1164.all;



entity one_pulse is
     port (
	clk : in std_logic;
	rst : in std_logic;
	input : in std_logic;
	pulse : out std_logic := '0'
     );
end entity one_pulse;

architecture one_pulse_arch of one_pulse is

     type State_Type is (listen_high, pulse_high, listen_low);
     signal current_state, next_state : State_Type;

     signal pulse_out : std_logic := '0';


     begin

	pulse <= pulse_out;	

	PULSE_MEMORY : process(clk, rst)
	     begin
	     	if (rst = '1') then 
		     current_State <= listen_high;
	     	elsif (rising_edge(clk)) then
		     current_State <= next_state;
	     	end if;
	end process;

	NEXT_STATE_LOGIC : process(current_state, input, pulse_out) --, pulse)
	     begin
	     case (current_state) is
		when listen_high => 
				if (input = '0') then
				     next_state <= listen_high;
				else
				     next_state <= pulse_high;
				end if;
		when pulse_high => 
				next_state <= listen_low;
		when listen_low => 
				if (input = '1') then
				     next_state <= listen_low;
				else
				     next_state <= listen_high;
				end if;
		when others => next_state <= listen_high;
	     end case;
	end process;
	
	OUTPUT_LOGIC : process(current_state)
	     begin
	     case (current_state) is
		when listen_high => 
				pulse_out <= '0';
		when pulse_high => 
				pulse_out <= '1';
		when listen_low => 
				pulse_out <= '0';
		when others => 
				pulse_out <= '0';
	     end case;
	end process;

end architecture one_pulse_arch;