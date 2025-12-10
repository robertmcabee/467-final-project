library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity adc_avalon is
  port (
    clk           : in std_logic;
    rst           : in std_logic;

    avs_read      : in std_logic;
    avs_address   : in std_logic_vector(1 downto 0);
    avs_readdata  : out std_logic_vector(31 downto 0);

    adc_ch0_value : in std_logic_vector(11 downto 0);
    adc_ch1_value : in std_logic_vector(11 downto 0);
    adc_ch2_value : in std_logic_vector(11 downto 0)
  );
end entity adc_avalon;

architecture rtl of adc_avalon is
begin

  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        avs_readdata <= (others => '0');

      elsif avs_read = '1' then
        case avs_address is

          when "00" =>
            avs_readdata <= (31 downto 12 => '0') & adc_ch0_value;

          when "01" =>
            avs_readdata <= (31 downto 12 => '0') & adc_ch1_value;

          when "10" =>
            avs_readdata <= (31 downto 12 => '0') & adc_ch2_value;

          when others =>
            avs_readdata <= (others => '0');

        end case;
      end if;
    end if;
  end process;

end architecture;
