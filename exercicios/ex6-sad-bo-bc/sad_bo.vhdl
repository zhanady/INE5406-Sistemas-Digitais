--------------------------------------------------
--	Author:      Ismael Seidel (entidade)
--	Created:     May 1, 2025
--
--	Project:     Exercício 6 de INE5406
--	Description: Contém a descrição da entidade sad_bo, que representa o
--               bloco operativo (BO) do circuito para cálculo da soma das
--               diferenças absolutas (SAD - Sum of Absolute Differences).
--               Este bloco implementa o datapath principal do circuito e
--               realiza operações como subtração, valor absoluto e acumulação
--               dos valores calculados. Além disso, também será feito aqui o
--               calculo de endereçamento e do sinal de controle do laço de
--               execução (menor), que deve ser enviado ao bloco de controle (i.e.,
--               menor será um sinal de status gerado no BO).
--               A parametrização é feita por meio do tipo
--               datapath_configuration_t definido no pacote sad_pack.
--               Os parâmetros incluem:
--               - bits_per_sample: número de bits por amostra; (uso obrigatório)
--               - samples_per_block: número total de amostras por bloco; (uso 
--                  opcional, útil para definição do número de bits da sad e 
--                  endereço, conforme feito no top-level, i.e., no arquivo sad.vhdl)
--               - parallel_samples: número de amostras processadas em paralelo.
--                  (uso opcional)
--               A arquitetura estrutural instanciará os componentes necessários
--               à implementação completa do bloco operativo.
--------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.sad_pack.all;

-- Bloco Operativo (BO) do circuito SAD.
-- Responsável pelo processamento aritmético dos dados de entrada, incluindo
-- subtração, cálculo de valor absoluto e soma acumulada.
-- Totalmente parametrizável por meio do tipo datapath_configuration_t.
entity sad_bo is
	generic(
		CFG : datapath_configuration_t := (
			bits_per_sample   => 8,  -- número de bits por amostra
			samples_per_block => 64, -- número total de amostras por bloco
			parallel_samples  => 1   -- paralelismo no processamento
		)
	);
	
	port(
		clk : in std_logic;
		A: in unsigned((CFG.bits_per_sample - 1) downto 0);
		B: in unsigned((CFG.bits_per_sample - 1) downto 0);
		zi: in std_logic;
		ci: in std_logic;
		cpA: in std_logic;
		cpb: in std_logic;
		zsoma: in std_logic;
		csoma: in std_logic;
		csad_reg: in std_logic;
		menor: out std_logic;
		sad: out  std_logic_vector(((CFG.bits_per_sample - 1) + 6) downto 0);
		adress: out std_logic_vector(5 downto 0)
		-- defina os demais sinais necessários
		-- não esqueça de colocar o ; no final da linha que declara o clk :)
	);
end entity;
-- Não altere o nome da entidade! Como você quem irá instanciar, neste caso podes
-- mudar o nome da arquitetura, embora isso não seja necessário. 
-- A arquitetura será estrutural, composta por instâncias de componentes auxiliares.

architecture structure OF sad_bo is
    -- Se precisar, podes adicionar declarações aqui (remova este comentário).
    signal saidaMux_Adress: std_logic_vector(6 downto 0);
    signal saidaRegI_adress: unsigned (6 downto 0); --ver o tipo
    signal saidaSum_adress: unsigned(6 downto 0);
    signal saidaRegI_Adress_6bits: unsigned(5 downto 0);
    signal saidaRegA_sad, saidaRegB_sad, ResultadoabsDiff_sad: unsigned((CFG.bits_per_sample - 1) downto 0);
    signal saidaRegsoma_sad, DiffSad_14bits, saidaSum_sad, SAD_UNSIGNED: unsigned(((CFG.bits_per_sample - 1) + 6) downto 0);
    signal saidaMux_sad: std_logic_vector(((CFG.bits_per_sample - 1) + 6) downto 0);
    signal saida_sumadder_sad: unsigned(((CFG.bits_per_sample - 1) + 7) downto 0);
    signal zero_vector: std_logic_vector(((CFG.bits_per_sample) + 5) downto 0) := ( others => '0');
    signal signal_bits_per_sample: std_logic_vector((CFG.bits_per_sample - 1) downto 0);
    
begin
    -----------------------------calculo de endereco----------------------------
    Mux: ENTITY work.mux_2to1(behavior)
    GENERIC MAP(N => 7)--7
    PORT MAP(sel => zi, in_0 => std_logic_vector(saidaSum_adress), in_1 => "0000000", y => saidaMux_Adress );
    
    --adicionar reg I aqui
    RegI: ENTITY work.unsigned_register(behavior)
    GENERIC MAP(N => 7)--7
    PORT MAP(clk => clk, enable => ci, d => unsigned(saidaMux_Adress) , q => saidaRegI_adress );
    
    menor <= not std_logic(saidaRegI_adress(6));--6
    
    saidaRegI_Adress_6bits <= saidaRegI_adress(5 downto 0);-- 5 downto 0
    adress <= std_logic_vector(saidaRegI_Adress_6bits);
    
    SumAdress: ENTITY work.unsigned_adder(arch)
    GENERIC MAP(N => 6)--6
    PORT MAP(input_a => saidaRegI_Adress_6bits, input_b => "000001", sum => saidaSum_adress );
    
    
    --------------------------------calculo sad------------------------------------
    RegA: ENTITY work.unsigned_register(behavior)
    GENERIC MAP(N => CFG.bits_per_sample)--8
    PORT MAP(clk => clk, enable => cpa, d => A, q => saidaRegA_sad );
    
    RegB: ENTITY work.unsigned_register(behavior)
    GENERIC MAP(N => CFG.bits_per_sample)--8
    PORT MAP(clk => clk, enable => cpb, d => B, q => saidaRegB_sad );
    
    --RegAcom0_sad <= '0' & saidaRegA_sad;
    --RegBcom0_sad <= '0' & saidaRegB_sad;
    
    ABSS: ENTITY work.absolute_difference(structure)
    GENERIC MAP(N => CFG.bits_per_sample)--8
    PORT MAP(input_a => unsigned(saidaRegA_sad), input_b => unsigned(saidaRegB_sad), abs_diff => ResultadoabsDiff_sad );

    DiffSad_14bits <= "000000" & ResultadoabsDiff_sad;

    SumSAD: ENTITY work.unsigned_adder(arch)
    GENERIC MAP(N => CFG.bits_per_sample + 6)--14
    PORT MAP(input_a => DiffSad_14bits, input_b => saidaRegsoma_sad, sum => saida_sumadder_sad );
    
    saidasum_sad <= saida_sumadder_sad((CFG.bits_per_sample + 5) downto 0); --aq

    Mux_sad: ENTITY work.mux_2to1(behavior)
    GENERIC MAP(N => CFG.bits_per_sample + 6)--14
    PORT MAP(sel => zsoma, in_0 => std_logic_vector(saidasum_sad), in_1 => zero_vector , y => saidaMux_sad );
    
    Regsoma: ENTITY work.unsigned_register(behavior)
    GENERIC MAP(N => CFG.bits_per_sample + 6)--14
    PORT MAP(clk => clk, enable => csoma, d => unsigned(saidaMux_sad) , q => saidaRegsoma_sad );
    
    SAD_reg: ENTITY work.unsigned_register(behavior)
    GENERIC MAP(N => CFG.bits_per_sample + 6)--14
    PORT MAP(clk => clk, enable => csad_reg, d => saidaRegsoma_sad , q => SAD_UNSIGNED );
    
    sad <= std_logic_vector(SAD_UNSIGNED);
    
        -- Preencher aqui (remova este comentário).
    -- A arquitetura deve instanciar módulos para formar o datapath do SAD.
    -- Isso inclui, por exemplo: d
    --   - subtratores
    --   - módulos de valor absoluto
    --   - acumuladoresmas
    --   - registradores
    
    -- DICA: Melhor ainda do que instanciar diretamente os componentes listados acima,
    -- minha recomendação é a divisão do bloco operativo em dois submódulos, um que
    -- ficará responsável por calcular os endereços, e o outro que ficará responsável
    -- por calcular o valor da SAD.
end architecture structure;