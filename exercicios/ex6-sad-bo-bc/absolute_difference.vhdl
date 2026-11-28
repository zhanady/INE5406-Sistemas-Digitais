--------------------------------------------------
--	Author:      Ismael Seidel (entity)
--	Created:     May 1, 2025
--
--	Project:     Exercício 6 de INE5406
--	Description: Contém a descrição de uma entidade para o cálculo da
--               diferença absoluta entre dois valores de N bits sem sinal.
--               A saída também é um valor de N bits sem sinal. 
--------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Calcula a diferença absoluta entre dois valores, similar ao Exercício 2.
-- Note que agora nosso circuito será parametrizável para N bits e as entradas
-- e saídas são unsigned (no Exercício 2 eram std_logic_vector pois tratava-se do
-- top-level). 
-- A saída abs_diff deve ser o resultado de |input_a - input_b|, onde | | é a operação
-- de valor absoluto.
entity absolute_difference IS
	generic(
		N : positive := 8
	);
	port(
		input_a  : in  unsigned(N - 1 downto 0);
		input_b  : in  unsigned(N - 1 downto 0);
		abs_diff : out unsigned(N - 1 downto 0)
	);
end entity;
-- Não altere a definição da entidade!
-- Ou seja, não modifique o nome da entidade, nome das portas e tipos/tamanhos das portas!
    
-- Não alterar o nome da arquitetura!
architecture structure OF absolute_difference IS
    signal differenceA_B: signed(N downto 0);
    signal differenceB_A : signed(N downto 0);
    signal result: std_logic_vector(N downto 0);
    signal sinalSel: std_logic;
    signal zero_vector: signed(N-1 downto 0) := (others => '0');
    -- Se precisar, podes adicionar declarações aqui (remova este comentário).
begin
    
    sinalSel <= '0' when differenceA_B(N) = '0' else
                '1';
    
    Difference1: ENTITY work.signed_subtractor(arch)
        GENERIC MAP(N => N + 1)
        PORT MAP(input_a => signed('0' & input_a), input_b => signed('0' & input_b), difference => differenceA_B );
    
    Difference_0: ENTITY work.signed_subtractor(arch)
        GENERIC MAP(N => N + 1)
        PORT MAP(input_a => signed('0' & input_b), input_b => signed('0' & input_a), difference => differenceB_A  );
        
    Mux: ENTITY work.mux_2to1(behavior)
        GENERIC MAP(N => N + 1)
        PORT MAP(sel => sinalSel, in_0 => std_logic_vector(differenceA_B), in_1 => std_logic_vector(differenceB_A) , y => result );
    
    abs_diff <= unsigned(result(N-1 downto 0));
        
    -- Preencher aqui (remova este comentário).
    --    O objetivo nesta descrição é apenas usar possíveis conversões e instanciar
    -- Outros módulos para fazer o cálculo.
    -- Se você quiser, pode usar a mesmo lógica do Exercício 2, mas garantindo o
    -- uso de generics.
    -- É possível fazer o upload de um arquivo para criar a entidade absolute.
    
    -- DICA: é possível fazer o cálculo do valor absoluto com 2 subtratores e um
    -- multiplexador 2:1. Tal implementação tem a vantagem de ser mais rápida
    -- (i.e., menor atraso de propagação) do que um subtrator seguido do cálculo
    -- do valor absoluto.
end architecture structure;