LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;

ENTITY fsm_rps IS
	PORT (
		clk : IN std_logic;
		rst_a : IN std_logic;
		ok : IN std_logic;
		play : IN std_logic_vector(1 DOWNTO 0);
		winner : OUT std_logic_vector(1 DOWNTO 0)
	);
END fsm_rps;

ARCHITECTURE arch OF fsm_rps IS
	-- declarações aqui
	type ESTADOS IS (WAIT_P1, SC_wait_p2, RO_WAIT_P2, PA_WAIT_P2, P1_WINS, DRAW, P2_WINS);
	signal EAtual, PEstado: ESTADOS;
BEGIN
	-- implementação aqui
	process(clk, rst_a)
	begin
	if (rst_a = '1') then
	    EAtual <= WAIT_P1;
	elsif (clk'event and clk = '1') then
	    EAtual <= PEstado;
	end if;
	end process;

    process(EAtual, play, ok)
        begin
            case EAtual is
                when wait_p1 =>
                    winner <= "00";
                if (ok = '1' and play = "00") then
                    PEstado <= wait_p1;
                elsif (ok = '1' and play = "01") then
                    PEstado <= SC_WAIT_P2;
                elsif (ok = '1' and play = "10") then
                    PEstado <= RO_WAIT_P2;
                elsif (ok = '1' and play = "11" ) then
                    PEstado <= PA_WAIT_P2;
                else
                    PEstado <= WAIT_P1;
                end if;
                
                when SC_WAIT_P2 =>
                if (ok = '1' and play = "01") then
                    PEstado <= DRAW;
                    winner <= "11";
                elsif (ok = '1' and play = "10") then
                    PEstado <= P2_WINS;
                    Winner <= "10";
                elsif (ok = '1' and play = "11") then
                    PEstado <= P1_WINS;
                    winner <= "01";
                else
                    PEstado <= SC_WAIT_P2;
                    WINNER <= "00";
                end if;
                
                when RO_WAIT_P2 =>
                if (ok = '1' and play = "01") then
                    PEstado <= P1_WINS;
                    winner <= "01";
                elsif (ok = '1' and play = "10") then
                    PEstado <= DRAW;
                    Winner <= "11";
                elsif (ok = '1' and play = "11") then
                    PEstado <= P2_WINS;
                    winner <= "10";
                else
                    PEstado <= RO_WAIT_P2;
                    WINNER <= "00";
                end if;
                
                when PA_WAIT_P2 =>
                if (ok = '1' and play = "01") then
                    PEstado <= P2_WINS;
                    winner <= "10";
                elsif (ok = '1' and play = "10") then
                    PEstado <= P1_WINS;
                    Winner <= "01";
                elsif (ok = '1' and play = "11") then
                    PEstado <= DRAW;
                    winner <= "11";
                else
                    PEstado <= PA_WAIT_P2;
                    WINNER <= "00";
                end if;
                
                when P1_WINS =>
                WINNER <= "01";
                if (ok = '1' ) THEN
                    PEstado <= WAIT_P1;
                ELSE
                    PEstado <= P1_WINS;
                end if;
                
                when P2_WINS =>
                WINNER <= "10";
                if (ok = '1' ) THEN
                    PEstado <= WAIT_P1;
                ELSE
                    PEstado <= P2_WINS;
                end if;
                
                when Draw =>
                    winner <= "11";
                    if (ok = '1') then
                        PEstado <= WAIT_P1;
                    else
                        PEstado <= DRAW;
                    end if;
                
            END CASE;
            END PROCESS;
END arch;