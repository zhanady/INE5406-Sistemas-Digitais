--------------------------------------------------
--	Author:      Ismael Seidel (entity)
--	Created:     May 1, 2025
--
--	Project:     Exercício 6 de INE5406
--	Description: Contém a descrição da entidade `sad_bc`, que representa o
--               bloco de controle (BC) do circuito para cálculo da soma das
--               diferenças absolutas (SAD - Sum of Absolute Differences).
--               Este bloco é responsável pela geração dos sinais de controle
--               necessários para coordenar o funcionamento do bloco operativo
--               (BO), como enable de registradores, seletores de multiplexadores,
--               sinais de início e término de processamento, etc.
--               A arquitetura é comportamental e deverá descrever uma máquina
--               de estados finitos (FSM) adequada ao controle do datapath.
--               Os sinais adicionais de controle devem ser definidos conforme
--               a necessidade do projeto. PS: já foram definidos nos slides
--               da aula 6T.
--------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

-- Bloco de Controle (BC) do circuito SAD.
-- Responsável por gerar os sinais de controle para o bloco operativo (BO),
-- geralmente por meio de uma FSM.
entity sad_bc is
	port(
		clk   : in std_logic;  -- clock (sinal de relógio)
		rst_a : in std_logic;   -- reset assíncrono ativo em nível alto
		iniciar: in std_logic;
		menor: in std_logic;
		done: out std_logic;
		ler: out std_logic;
		zi: out std_logic;
		ci: out std_logic;
		cpa: out std_logic;
		cpb: out std_logic;
		csad_reg: out std_logic;
		zsoma: out std_logic;
		csoma: out std_logic
		-- defina os demais sinais necessários
		-- não esqueça de colocar o ; no final da linha que declara o rst_a :)
	);
end entity;
-- Não altere o nome da entidade nem da arquitetura!

architecture behavior of sad_bc is
    type ESTADOS IS (S0, S1, S2, S3, S4, S5);
    signal EAtual, PEstados: ESTADOS;
    -- Se necessário, declare sinais internos aqui.
begin
    -- Dica: separar em 3 processos:
    -- 1) carga e reset do registrador de estado;
    
    --DEFINIR MENOR
    LCR: process(clk, rst_a)
    begin
        if (rst_a = '1') then
            EAtual <= S0;

        elsif ( rising_edge(clk)) then
            EAtual <= PEstados;
        end if;
    end process;
    
    -- 2) LPE;
    LPE: process(EAtual, iniciar, menor)
        begin
            case EAtual is 
                when S0 =>
                if (iniciar = '1') then
                    PEstados <= S1;
                else
                    PEstados <= S0;
                end if;
                
                when S1 =>
                    PEstados <= S2;
                
                when S2 =>
                    if (menor = '1') then
                        PEstados <= S3;
                    else 
                        PEstados <= S5;
                    end if;
    
                when S3 =>
                    PEstados<= S4;
                    
                when S4 => 
                    
                    PEstados <= S2;
                
                when S5 =>
                    PEstados <= S0;
            end case;
            
        end process;
    -- 3) LS.
    LS: process(EAtual)
        begin
            case EAtual is 
                when S0 =>
                    done <= '1';
                    ler <= '0';
            		zi <= '0';
            		ci <= '0';
            		cpa <= '0';
            		cpb <= '0';
            		csad_reg <= '0';
            		zsoma <= '0';
            		csoma <= '0';

                when S1 =>
                    done <= '0';
                    ler <= '0';
                    zi <= '1';
                    ci <= '1';
            		cpa <= '0';
            		cpb <= '0';
            		csad_reg <= '0';
            		zsoma <= '1';
                    csoma <= '1';
                when S2 =>
                    done <= '0';
                    ler <= '0';
                    zi <= '0';
                    ci <= '0';
            		cpa <= '0';
            		cpb <= '0';
            		csad_reg <= '0';
            		zsoma <= '0';
                    csoma <= '0';
                    
                when S3 =>
                    done <= '0';
                    ler <= '1';
                    zi <= '0';
                    ci <= '0';
                    cpa <= '1';
                    cpb <= '1';
            		csad_reg <= '0';
            		zsoma <= '0';
                    csoma <= '0';
                    
                when S4 => 
                    done <= '0';
                    ler <= '0';
                    zi <= '0';
                    ci <= '1';
                    cpa <= '0';
                    cpb <= '0';
            		csad_reg <= '0';
            		zsoma <= '0';
                    csoma <= '1';
                when S5 => 
                    done <= '0';
                    ler <= '0';
                    zi <= '0';
                    ci <= '0';
                    cpa <= '0';
                    cpb <= '0';
            		csad_reg <= '1';
            		zsoma <= '0';
                    csoma <= '0';

            end case;
            
        end process;
end architecture;
