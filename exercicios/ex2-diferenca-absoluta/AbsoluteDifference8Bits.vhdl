LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

-- Não altere a definição da entidade!
-- Ou seja, não modifique o nome da entidade, nome das portas e tipos/tamanhos das portas!
ENTITY AbsoluteDifference8Bits IS -- declaração da entidade AbsoluteDifference8Bits
	PORT (
        A : IN  STD_LOGIC_VECTOR(7 DOWNTO 0); -- Entrada A, valor sem sinal de 8 bits (0,...,255).
        B : IN  STD_LOGIC_VECTOR(7 DOWNTO 0); -- Entrada B, valor sem sinal de 8 bits (0,...,255).
    	S : OUT STD_LOGIC_VECTOR(7 DOWNTO 0)  -- Saída S,   valor sem sinal em 8 bits (0,...,255), representando |A-B|.
    );
END AbsoluteDifference8Bits;

-- Não alterar o nome da arquitetura!
ARCHITECTURE structure OF AbsoluteDifference8Bits IS
    signal saida_difference8: signed(8 downto 0); 
    signal A_unsigned, B_unsigned: unsigned(7 downto 0);
    signal saida_naousada: STD_LOGIC;
    signal absolutevalue1: unsigned(7 downto 0);
BEGIN
    S <= std_logic_vector(absoluteValue1);
    A_unsigned <= unsigned(A);
    B_unsigned <= unsigned(B);
    Difference: ENTITY work.Difference8Bits(arch)
        PORT MAP(A_unsigned, B_unsigned, saida_difference8);
    Absolute: ENTITY work.Absolute9Bits(arch)
        PORT MAP(value => saida_difference8, absoluteValue => absoluteValue1, overflow => open );
        
        
    -- O objetivo nesta descrição é apenas usar possíveis conversões e instanciar.
    -- dois módulos: Difference8Bits e A_bsolute9Bits.    
END structure;