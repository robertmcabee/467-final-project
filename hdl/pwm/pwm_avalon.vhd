library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pwm_avalon is
  port (
    clk : in std_logic;
    rst : in std_logic;

    avs_read      : in std_logic;
    avs_write     : in std_logic;
    avs_address   : in std_logic_vector(1 downto 0);
    avs_readdata  : out std_logic_vector(31 downto 0);
    avs_writedata : in std_logic_vector(31 downto 0);

    r_output      : out std_logic;
    g_output      : out std_logic;
    b_output      : out std_logic
  ) ;
end pwm_avalon;

architecture arch of pwm_avalon is

signal r_duty_cycle   : std_logic_vector(12 downto 0) := "0100000000000"; -- 50%
signal g_duty_cycle   : std_logic_vector(12 downto 0) := "0100000000000"; -- 50%
signal b_duty_cycle   : std_logic_vector(12 downto 0) := "0100000000000"; -- 50%
signal pwm_period     : std_logic_vector(24 downto 0) := "0000000001000000000000000"; -- 0.0625ms

begin

    r_pwm_component : entity work.pwm_controller
        port map (
            clk        => clk,
            rst        => rst,
            period     => unsigned(pwm_period),
            duty_cycle => unsigned(r_duty_cycle),
            output     => r_output
        );

    g_pwm_component : entity work.pwm_controller
        port map (
            clk        => clk,
            rst        => rst,
            period     => unsigned(pwm_period),
            duty_cycle => unsigned(g_duty_cycle),
            output     => g_output
        );

    b_pwm_component : entity work.pwm_controller
        port map (
            clk        => clk,
            rst        => rst,
            period     => unsigned(pwm_period),
            duty_cycle => unsigned(b_duty_cycle),
            output     => b_output
        );

    avalon_register_read : process(clk)
    begin
        if rising_edge(clk) and avs_read = '1' then
            case avs_address is
                when "00" =>   avs_readdata <= (31 downto 13 => '0') & r_duty_cycle;
                when "01" =>   avs_readdata <= (31 downto 13 => '0') & g_duty_cycle;
                when "10" =>   avs_readdata <= (31 downto 13 => '0') & b_duty_cycle;
                when "11" =>   avs_readdata <= (31 downto 25 => '0') & pwm_period;
                when others => avs_readdata <= (others => '0');
            end case;
        end if;
    end process ;

    avalon_register_write : process(clk, rst)
    begin
        if rst = '1' then
            r_duty_cycle <= "0100000000000"; -- 50%
            g_duty_cycle <= "0100000000000"; -- 50%
            b_duty_cycle <= "0100000000000"; -- 50%
            pwm_period   <= "0000000001000000000000000"; -- 0.0625ms
        elsif rising_edge(clk) and avs_write = '1' then
            case avs_address is
                when "00" => r_duty_cycle <= avs_writedata(12 downto 0);
                when "01" => g_duty_cycle <= avs_writedata(12 downto 0);
                when "10" => b_duty_cycle <= avs_writedata(12 downto 0);
                when "11" => pwm_period   <= avs_writedata(24 downto 0);
                when others => null;
            end case;
        end if ;
    end process ;
  
end architecture;