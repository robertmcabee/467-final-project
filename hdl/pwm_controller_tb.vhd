library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pwm_controller_tb is
end pwm_controller_tb;

architecture testbench of pwm_controller_tb is

    signal clk_tb   : std_logic := '0';
    signal rst_tb   : std_logic := '0';

    signal out1, out2, out3 : std_logic;

    component pwm_controller is
        generic (
            CLK_PERIOD   : time := 20 ns;
            W_PERIOD     : integer := 25;
            W_DUTY_CYCLE : integer := 13
        );
        port (
            clk        : in  std_logic;
            rst        : in  std_logic;
            period     : in  unsigned(24 downto 0);
            duty_cycle : in  unsigned(12 downto 0);
            output     : out std_logic
        );
    end component;

begin

    clk_tb <= not clk_tb after 10 ns; -- 50MHz

    stim_proc : process
    begin
        rst_tb <= '1';
        wait for 100 ns;
        rst_tb <= '0';
        wait;
    end process;

    DUT_1 : pwm_controller
        generic map (
            CLK_PERIOD   => 20 ns,
            W_PERIOD     => 25,
            W_DUTY_CYCLE => 13
        )
        port map (
            clk        => clk_tb,
            rst        => rst_tb,
            period     => "0000010000000000000000000", -- 1ms
            duty_cycle => "0100000000000",             -- 0.5 = 50%
            output     => out1
        );

    DUT_2 : pwm_controller
        generic map (
            CLK_PERIOD   => 20 ns,
            W_PERIOD     => 25,
            W_DUTY_CYCLE => 13
        )
        port map (
            clk        => clk_tb,
            rst        => rst_tb,
            period     => "0000010000000000000000000", -- 1ms
            duty_cycle => "0010000000000",             -- 0.25 = 25%
            output     => out2
        );

    DUT_3 : pwm_controller
        generic map (
            CLK_PERIOD   => 20 ns,
            W_PERIOD     => 25,
            W_DUTY_CYCLE => 13
        )
        port map (
            clk        => clk_tb,
            rst        => rst_tb,
            period     => "0000000100000000000000000", -- 0.25ms
            duty_cycle => "0100000000000",             -- 0.5 = 50%
            output     => out3
        );

end architecture testbench;
