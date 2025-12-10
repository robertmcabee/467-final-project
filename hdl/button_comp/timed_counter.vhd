library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity timed_counter is
    generic (
	CLK_FREQUENCY : natural := 50_000_000;
	COUNT_TIME : time
     );
     port (
	clk : in std_logic;
	enable : in boolean;
	done : out boolean
     );
end entity timed_counter;

architecture timed_counter_arch of timed_counter is

     signal count : natural range 0 to ((CLK_FREQUENCY * COUNT_TIME) / (1 sec)); -- (CLK_FREQUENCY * (COUNT_TIME / (1 sec))); -- 1 sec 
     constant max_count : natural := ((CLK_FREQUENCY * COUNT_TIME) / (1 sec)); --(CLK_FREQUENCY * (COUNT_TIME / (1 sec))); 

     begin
	COUNT_TO_MAX : process(clk)
	     begin
	          if (rising_edge(clk)) then 
		     if (enable = false) then
		          done <= false;
		          count <= 0;
		     elsif (count = max_count) then
		          done <= true;
		          count <= 0;
		     else
		          done <= false;
		          count <= count + 1;
		     end if;
	          end if;
	end process;
	

end architecture timed_counter_arch;