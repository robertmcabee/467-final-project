library ieee;
use ieee.std_logic_1164.all;


entity synchronizer is
 port (
  clk : in std_logic;
  async : in std_logic;
  sync : out std_logic := '0'
 );
end entity synchronizer;

architecture synchronize of synchronizer is 
	signal Q1 : std_logic := '0';

	begin
	    sync_all : process (clk)
		begin
		     if (clk'event and clk = '1') then
			Q1 <= async;
			sync <= Q1;
		     end if;
	     end process;
end architecture;