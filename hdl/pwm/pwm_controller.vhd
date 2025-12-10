library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pwm_controller is
    generic (
        CLK_PERIOD   : time := 20 ns;
        W_PERIOD     : integer := 25; --25.19
        W_DUTY_CYCLE : integer := 13 --13.12
);
    port (
        clk : in std_logic;
        rst : in std_logic;
        -- PWM repetition period in milliseconds;
        -- datatype (W.F) is 25.19
        period : in unsigned(W_PERIOD - 1 downto 0); -- 19 fractional bits
        -- PWM duty cycle between [0 1]; out-of-range values are hard-limited
        -- datatype (W.F) is 13.12
        duty_cycle : in unsigned(W_DUTY_CYCLE - 1 downto 0); -- 12 fractional bits
        output : out std_logic
    );
end entity pwm_controller;

architecture pwm_arch of pwm_controller is

    constant CYCLES_PER_MS : integer := integer(1.0E6 / real(CLK_PERIOD / 1 ns));
    signal period_in_cycles : unsigned(W_PERIOD - 1 downto 0);
    signal counter      : unsigned(W_PERIOD - 1 downto 0) := (others => '0');
    signal duty_scaled  : unsigned(W_PERIOD - 1 downto 0);  -- duty * period (aligned width)
    signal duty_ceil    : unsigned(W_DUTY_CYCLE - 1 downto 0);
    signal pwm_out      : std_logic := '0';

begin

    
    -- cap the duty cycle to 1
    duty_cycle_ceil_proc : process(duty_cycle)
    begin
        if duty_cycle(W_DUTY_CYCLE - 1) = '1' then
            duty_ceil(W_DUTY_CYCLE - 2 downto 0) <= (others => '0');
        else
            duty_ceil <= duty_cycle;
        end if;
    end process duty_cycle_ceil_proc;

    period_in_cycles <= resize( (period * CYCLES_PER_MS) srl 19, W_PERIOD);
    duty_scaled <= resize(unsigned((duty_ceil * period_in_cycles) / to_unsigned(2 ** 12, W_PERIOD)), W_PERIOD);

    pwm_process : process(clk, rst)
    begin
        if rst = '1' then
            counter <= (others => '0');
            pwm_out <= '0';
        elsif rising_edge(clk) then

            if counter >= period_in_cycles - 1 then
                counter <= (others => '0');
            else
                counter <= counter + 1;
            end if;

            if counter < duty_scaled then
                pwm_out <= '1';
            else
                pwm_out <= '0';
            end if;

        end if;
    end process pwm_process;

    output <= pwm_out;

end architecture pwm_arch;