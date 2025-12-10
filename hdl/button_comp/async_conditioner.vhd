library ieee;
use ieee.std_logic_1164.all;


entity async_conditioner is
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
end entity async_conditioner;


architecture async_conditioner_arch of async_conditioner is
     signal to_synchronize : std_logic := '0';
     signal to_debounce : std_logic := '0';
     signal to_pulse : std_logic := '0';

     component one_pulse is
     	port (
	     clk : in std_logic;
	     rst : in std_logic;
	     input : in std_logic;
	     pulse : out std_logic := '0'
     	);  
     end component;

     component debouncer is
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
     end component;

     component synchronizer is
 	port (
  	     clk : in std_logic;
  	     async : in std_logic;
  	     sync : out std_logic
      	);
     end component;

     begin
	
	to_synchronize <= async;

	DEBOUNCER_OBJ : component debouncer
  	     generic map (
  	     CLK_FREQUENCY => CLK_FREQUENCY,
  	     DEBOUNCE_TIME => DEBOUNCE_TIME
  	     )
  	     port map (
  		clk => clk,
		rst => rst,
  		input => to_debounce,
  		debounced => to_pulse
  	     );

	PULSER : component one_pulse
  	     port map (
  		clk => clk,
  		rst => rst,
  		input => to_pulse,
		pulse => sync
  	     );
	SYNCHRONIZER_OBJ : component synchronizer
  	     port map (
  		clk => clk,
  		async => to_synchronize,
  		sync => to_debounce
  	     );


end architecture async_conditioner_arch;