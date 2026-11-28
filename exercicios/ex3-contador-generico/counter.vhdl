library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
-- Podes usar a biblioteca numeric_std!

-- Não altere o nome da entidade e o nome das portas!
-- Porém, será necessário atualizar a entidade para que o código compile!
-- Você deverá criar o generic N e utilizar para definir o número de bits da porta count
ENTITY counter IS
	-- Insira aqui o generic.
	-- O nome do generic deve ser N
	-- e este deve ser do tipo POSITIVE.
	-- O valor padrão para N deve ser 4 (i.e., se não for definido N, será
	-- instânciado um counter com 4 bits).
	PORT (
		clock  : IN STD_LOGIC;
		reset  : IN STD_LOGIC;
		enable : IN STD_LOGIC;
		-- atualizar o range considerando o generic N
		count  : OUT STD_LOGIC_VECTOR 
	);
END counter;

-- Não alterar o nome da arquitetura!
ARCHITECTURE arch OF counter IS
	-- se precisar, podes adicionar declarações aqui (remova este comentário)
BEGIN
	-- preencher aqui (remova este comentário)
END arch;
