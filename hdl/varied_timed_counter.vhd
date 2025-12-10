library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity varied_timed_counter is
    generic (
	CLK_FREQUENCY : natural := 50_000_000
     );
     port (
	clk : in std_logic;
	count_time : time;
	enable : in boolean;
	done : out boolean
     );
end entity varied_timed_counter;

architecture varied_timed_counter_arch of varied_timed_counter is

	  constant count_unit : time := 7_812_500 ns;
	  
	  signal counted_units : natural := count_time / count_unit; -- symbolic
	  
	  -- constant clock_unit : natural :=  CLK_FREQUENCY / (((1_000_000_000 ns) / count_unit));
	  
	  -- we need to systematically add .5 to our result. this is done as (numerator + (denominator/2))/denominator
	  -- which is identical to (numerator ^ 2 - (denominator/2)^2 /(denominator * (numerator - (denominator/2))) 
	  -- this is simply completing the square. 
	  -- 500^2 = 250_000 (this is fine)
	  -- (500_000_000 / 7_812_500)^2 = 4096 (fine, almost negligible)
	  -- 250_000 - 4096 = 245904
	  -- 1_000_000_000 / 7_812_500 = 128 (fine)
	  -- 500_000_000 / 7_812_500 = 64 (fine)
	  -- (128) * (500 - 64) = 55808 (fine)
	  -- 245,904 / 55808 = 4.40625 (becomes 4) (what we want)
	  
	  --constant clock_unit : natural :=  (CLK_FREQUENCY * CLK_FREQUENCY) - (((500_000_000 ns) / count_unit) * ((500_000_000 ns) / count_unit)) / 
	  --(((1_000_000_000 ns) / count_unit) * (CLK_FREQUENCY - ((500_000_000 ns) / count_unit)));
	  -- sadly.. that's actually unecessary. 
	  
	  constant half_time_unit : natural := ((500_000_000 ns) / count_unit); -- 64
	  
	  constant clock_unit : natural := (CLK_FREQUENCY + (half_time_unit)) / (half_time_unit * 2);
	  
     signal count : natural range 0 to ((CLK_FREQUENCY * (4100 ms)) / (1000 ms)); -- (CLK_FREQUENCY * (COUNT_TIME / (1 sec))); -- 4.1 sec because 
	  -- this is the maximum necessary count due to rounding (technically it's 4.08375)
     signal max_count : natural := (clock_unit * counted_units); --(CLK_FREQUENCY * (COUNT_TIME / (1 sec))); 
	  signal prev_count_time : time := count_time;

     begin
	  
	  
	COUNT_TO_MAX : process(clk)
	     begin
	       if (rising_edge(clk)) then 
			 
			  if (count_time /= prev_count_time) then
					count <= 0;
			  end if;
			  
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
	
	UPDATE_TIME : process(clk)
	  begin
			if (rising_edge(clk)) then 
				if (count_time /= prev_count_time) then
					counted_units <= count_time / count_unit; -- unnessecary, but helpful for visualization
					max_count <= (clock_unit * (count_time / count_unit));
					prev_count_time <= count_time;
				end if;
			end if;
	end process;
	

end architecture varied_timed_counter_arch;