library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use IEEE.std_logic_unsigned.all;

entity avalon_pwm_writer is
	port (
		clk : in std_logic; -- hardware clock
		rst : in std_logic; -- hardware reset
		
	  -- Avalon Slave interface (to control enable bit on this system)
	  -- starts from address 0x40, so write 0x00 to 0x40 to 
	  -- enable software contol and disable hardware control.
	  -- conversely, write 0x01 to 0x40 to enable hardware control
	  avs_read         : in  std_logic;
	  avs_readdata     : out std_logic_vector(31 downto 0);
	  avs_address      : in  std_logic_vector(1 downto 0);
	  avs_write        : in  std_logic;
	  avs_writedata    : in  std_logic_vector(31 downto 0);

	  -- input/output for reading/writing to avalon system. 
	  -- basically, we send data between registers as follows:
	  -- 0x20 => 0x00
	  -- 0x24 => 0x04
	  -- 0x28 => 0x08
	  avm_address      : out std_logic_vector(31 downto 0);
	  avm_read         : out std_logic;
	  avm_readdata     : in  std_logic_vector(31 downto 0);
	  avm_readdatavalid: in  std_logic;
	  avm_write        : out std_logic;
	  avm_writedata    : out std_logic_vector(31 downto 0);
	  avm_waitrequest  : in  std_logic
    );
end entity;

architecture avalon_pwm_writer_arch of avalon_pwm_writer is

	 signal pwm_writer_enable : unsigned(31 downto 0) := "00000000000000000000000000000001"; -- enable bit on ADC PWM control
	 
	 signal enable : std_logic;
	
	 constant CLK_PERIOD : time := 20 ns;
	 constant SYSTEM_CLK_FREQUENCY :  natural := 50_000_000;
	 signal update_delay_time : time := 50_000_000 ns; -- 1/20 second
	 
	 component varied_timed_counter is
		 generic (
			  CLK_FREQUENCY : natural                          -- Clock frequency in Hz
		 );
		 port (
			  clk           : in  std_logic;                   -- System clock
			  count_time    : in  time;                        -- Counter time duration
			  enable        : in  boolean;                     -- Enable signal
			  done          : out boolean                      -- Done signal
		 );
	end component;
	
	signal run_delay_timer : boolean := false;
   signal trigger_next_operation : boolean := false;
	
	type State_Type is (idle_state, adc_wait_0, adc_read_0, pwm_wait_0, pwm_write_0, adc_wait_1, adc_read_1, pwm_wait_1, pwm_write_1, adc_wait_2, adc_read_2, pwm_wait_2, pwm_write_2);
   signal current_state, next_state: State_Type;
	
	signal adc_read_data : std_logic_vector(31 downto 0) := "00000000000000000000000000000001"; -- data previously read from ADC
	

	begin
	
		enable <= std_logic(pwm_writer_enable(0));
		---------------------- ENABLE BIT CONTROL -----------------------------
		avalon_register_read : process(clk)
			begin
				if rising_edge(clk) and avs_read = '1' then
					case avs_address is
						when "00" => avs_readdata <= std_logic_vector(pwm_writer_enable);
						when others => avs_readdata <= (others => '0');-- return zeros for unused registers
					end case;
				end if;
			end process;
			
			
		avalon_register_write : process(clk, rst) 
			begin
				if rst = '1' then 
					pwm_writer_enable  <= "00000000000000000000000000000001";
				elsif rising_edge(clk) and avs_write = '1' then
					case avs_address is
						when "00" => pwm_writer_enable <= unsigned(avs_writedata);
						when others => null;-- ignore writes to unused registers
					end case;
				end if;
			end process;
		---------------------- END ENABLE BIT CONTROL -----------------------------
		
		---------------------- Time relatively small delay between updating pwm from ADC -----------------------------
		UPDATE_DELAY_TIMER : component varied_timed_counter
			 generic map (
			 CLK_FREQUENCY => SYSTEM_CLK_FREQUENCY
			 )
			 port map (
			clk => clk,
			count_time => update_delay_time, -- 1/20 second
			enable => run_delay_timer,
			done => trigger_next_operation
			 );
		
		---------------------- END TIME DELAY -----------------------------
		
		STATE_MEMORY : process(clk, rst, enable)
	     begin
	     	if (rst = '1' or enable = '0') then 
		     current_state <= idle_state;

	     	elsif (rising_edge(clk)) then
		     current_state <= next_state;
	     	end if;
		end process;
		
		NEXT_STATE_LOGIC : process(clk, rst, enable)
			begin
			  case (current_state) is
				when idle_state => 
					next_state <= adc_wait_0;

				when adc_wait_0 =>
					if (trigger_next_operation) then
						 next_state <= adc_read_0;
					else 
						 next_state <= adc_wait_0;
					end if;
				when adc_read_0 =>
					if (trigger_next_operation) then
						 next_state <= pwm_wait_0;
					else 
						 next_state <= adc_read_0;
					end if;
				when pwm_wait_0 =>
					if (trigger_next_operation) then
						 next_state <= pwm_write_0;
					else 
						 next_state <= pwm_wait_0;
					end if;
				when pwm_write_0 =>
					if (trigger_next_operation) then
						 next_state <= adc_wait_1;
					else 
						 next_state <= pwm_write_0;
					end if;
						
				when adc_wait_1 =>
					if (trigger_next_operation) then
						 next_state <= adc_read_1;
					else 
						 next_state <= adc_wait_1;
					end if;
				when adc_read_1 =>
					if (trigger_next_operation) then
						 next_state <= pwm_wait_1;
					else 
						 next_state <= adc_read_1;
					end if;
				when pwm_wait_1 =>
					if (trigger_next_operation) then
						 next_state <= pwm_write_1;
					else 
						 next_state <= pwm_wait_1;
					end if;
				when pwm_write_1 =>
					if (trigger_next_operation) then
						 next_state <= adc_wait_2;
					else 
						 next_state <= pwm_write_1;
					end if;
					
				when adc_wait_2 =>
					if (trigger_next_operation) then
						 next_state <= adc_read_2;
					else 
						 next_state <= adc_wait_2;
					end if;
				when adc_read_2 =>
					if (trigger_next_operation) then
						 next_state <= pwm_wait_2;
					else 
						 next_state <= adc_read_2;
					end if;
				when pwm_wait_2 =>
					if (trigger_next_operation) then
						 next_state <= pwm_write_2;
					else 
						 next_state <= pwm_wait_2;
					end if;
				when pwm_write_2 =>
					if (trigger_next_operation) then
						 next_state <= adc_wait_0;
					else 
						 next_state <= pwm_write_2;
					end if;
				when others => 
					next_state <= idle_state;
				end case;
			end process;
		
		STATE_OUTPUT_LOGIC : process(clk, rst, enable)
			begin
				if rising_edge(clk) then
				case (current_state) is
					when idle_state => 
						run_delay_timer <= false;
                  avm_read <= '0';
						avm_write <= '0';
						
						
					when adc_wait_0 =>
						run_delay_timer <= true;
						if avm_waitrequest = '0' then
							avm_read <= '0';
							avm_write <= '0';
                  end if;
						
					when adc_read_0 =>
						run_delay_timer <= true;
					   avm_address <= x"00000020";
					   if avm_waitrequest = '0' then
							 avm_read <= '1';
					   end if;
					
					when pwm_wait_0 =>
						run_delay_timer <= true;
					   if avm_readdatavalid = '1' then
							adc_read_data <= avm_readdata;
							avm_read <= '0';
							avm_write <= '0';
					   end if;
					

					when pwm_write_0 =>
						run_delay_timer <= true;
						avm_address  <= x"00000000";
					   avm_writedata <= adc_read_data;
					   if avm_waitrequest = '0' then
							 avm_write <= '1';
					   end if;
							
					when adc_wait_1 =>
						run_delay_timer <= true;
						if avm_waitrequest = '0' then
							avm_read <= '0';
							avm_write <= '0';
                  end if;

					when adc_read_1 =>
						run_delay_timer <= true;
					   avm_address <= x"00000024";
					   if avm_waitrequest = '0' then
							 avm_read <= '1';
					   end if;

					when pwm_wait_1 =>
						run_delay_timer <= true;
					   if avm_readdatavalid = '1' then
							adc_read_data <= avm_readdata;
							avm_read <= '0';
							avm_write <= '0';
					   end if;

					when pwm_write_1 =>
						run_delay_timer <= true;
						avm_address  <= x"00000004";
					   avm_writedata <= adc_read_data;
					   if avm_waitrequest = '0' then
							 avm_write <= '1';
					   end if;
					when adc_wait_2 =>
						run_delay_timer <= true;
						if avm_waitrequest = '0' then
							avm_read <= '0';
							avm_write <= '0';
                  end if;

					when adc_read_2 =>
						run_delay_timer <= true;
					   avm_address <= x"00000028";
					   if avm_waitrequest = '0' then
							 avm_read <= '1';
					   end if;
					when pwm_wait_2 =>
						run_delay_timer <= true;
					   if avm_readdatavalid = '1' then
							adc_read_data <= avm_readdata;
							avm_read <= '0';
							avm_write <= '0';
					   end if;
					
					when pwm_write_2 =>
						run_delay_timer <= true;
						avm_address  <= x"00000008";
					   avm_writedata <= adc_read_data;
					   if avm_waitrequest = '0' then
							 avm_write <= '1';
					   end if;
					
					when others => 
						run_delay_timer <= false;
						avm_read <= '0';
						avm_write <= '0';
					end case;
				end if;		
		end process;
		
	
end architecture avalon_pwm_writer_arch;