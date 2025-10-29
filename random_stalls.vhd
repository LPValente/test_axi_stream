library ieee;

use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;

library work;
--use work.rng2.all;

library ieee;
use ieee.math_real.all;


entity random_stalls is
   generic (
      -- when set to 1, the stalling pattern ignores the downstream tready (downstream tvalid my go low before tready is set)
      -- when set to 2, the stall will only be applied immediately after a tvalid/tready transfer occurs
      no_dependency_on_enable : integer := 0;
      seed : integer := 0
	);
   port (
      clk                     : in  std_logic;
      resetn                  : in  std_logic;
      random_stalling_enabled : in  std_logic;
      upstream_tvalid            : in  std_logic;
      upstream_tready             : out std_logic;
      downstream_tvalid          : out std_logic;
      downstream_tready           : in  std_logic
      );
end random_stalls;

architecture rtl of random_stalls is
   signal waveform                : std_logic;
   signal random_stalling_enabled_l : std_logic := '0';

begin

   upstream_tready <= downstream_tready
                  and (waveform or not random_stalling_enabled)
;

   downstream_tvalid <= upstream_tvalid
                     and (waveform or not random_stalling_enabled)
;


--
-- random burst lengths with random gaps between bursts:
--
   process (resetn, clk)
      --variable unf_burst  : Uniform;
      --variable unf_gap    : Uniform;
      variable burst, gap : integer := 0;
      variable warn_once  : boolean := false;
	  variable seed1, seed2: positive;
      variable rand: real;
      variable range_of_rand : real := 10.0;
   begin
      if resetn = '0' then

         --if random_stalling_enabled = '1' then
         --   unf_burst := InitUniform(seedburst, 0.0, randburst);
         --   unf_gap   := InitUniform(seedgap, 0.0, randgap);
         --end if;
         waveform  <= '0';
         random_stalling_enabled_l <= random_stalling_enabled;
		seed1:=10*seed;seed2:=20*seed;

      elsif rising_edge(clk) then

         if random_stalling_enabled_l = '1' then

            assert warn_once report "RANDOM STALLER ACTIVE" severity note;
            warn_once := true;

            if ((downstream_tready = '1' and no_dependency_on_enable = 0) or no_dependency_on_enable = 1) then

               if burst > 0 then
                  waveform <= '1';
                  burst    := burst - 1;
               elsif gap > 0 then
                  waveform <= '0';
                  gap      := gap - 1;
               else                                         -- burst == 0 and gap == 0
                  --GenRnd(unf_burst); burst := integer (unf_burst.rnd);
                  --GenRnd(unf_gap); gap     := integer (unf_gap.rnd);
				  uniform(seed1, seed2, rand);
				  burst :=integer(rand*range_of_rand);
				  gap:=integer(rand*range_of_rand);
                  waveform                 <= '0';
               end if;

            end if;
	    if (no_dependency_on_enable = 2) then
	       if burst > 0 then
		  -- waveform will always be set at this point, so don't need to include it in the if statement
		  if (upstream_tvalid = '1' and downstream_tready = '1') then
		     burst    := burst - 1;
		  end if;
		  if (burst = 0) then
		     waveform <= '0';
		  else
		     waveform <= '1';
		  end if;
               elsif gap > 0 then
                  waveform <= '0';
                  gap      := gap - 1;
               else                                         -- burst == 0 and gap == 0
                  --GenRnd(unf_burst); burst := integer (unf_burst.rnd);
                  --GenRnd(unf_gap); gap     := integer (unf_gap.rnd);
				  uniform(seed1, seed2, rand);
				  burst :=integer(rand*range_of_rand);
				  gap:=integer(rand*range_of_rand);
		  if (burst = 0) then
		     waveform <= '0';
		  else
		     waveform <= '1';
		  end if;
               end if;
	    end if;
         end if;

      end if;

   end process;
--
end rtl;
