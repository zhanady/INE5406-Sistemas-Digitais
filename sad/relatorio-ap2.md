# Atividade Prática 2

(adicione aqui um resumo da atividade prática 2)  
A Atividade Prática 2 consiste em realizar a síntese, no Quartus, do projeto desenvolvido no Exercício 6 da Atividade Prática 1. Além disso, devemos sintetizar e avaliar o projeto de outros colegas, assim como eles também irão sintetizar e avaliar o nosso projeto.

## Dupla 6

- Lorena Quintino Do Ó (Matrícula 24200407)
- Zainab Hanady Ibrahim Olivella" (Matrícula 24105031)

## Descrição

(Descrição da atividade prática 2 (AP2). Inclua aqui a descrição do circuito entregue. )

O circuito funcionalmente está estruturado como:

```
|- sad
   |- sad_bc
   |- sad_bo
      |- absolutte_difference.vhdl
      |- mux_2to1.vhdl
      |- signed_subtractor.vhdl
      |- unsigned_adder.vhdl
      |- unsigned_register.vhdl
```


O objetivo da sad é calcular a soma das diferenças absolutas entre um bloco de amostras e uma matriz de amostras

### COMO O CIRCUITO ALCANÇA ESSE OBJETIVO:

- A arquitetura segue o princípio de separação entre bloco de controle e Bloco operativo

#### -> SAD_BO:

##### -> COMPONENTES

- Subtração absoluta (absolute_difference.vhdl)  
  - Esta unidade recebe dois valores input_a e input_b do tipo unsigned com n bits  
  - Ela calcula o valor absoluto da diferença: `|input_a - input_b|`, usando dois subtratores (`input_a - input_b` e `input_b - input_a`) e um multiplexador (MUX) que escolhe a saída correta com base no bit de sinal, pois o circuito não sabe de antemão quem é maior, e para calcular o valor absoluto, precisamos do resultado "positivo" da subtração.
- Multiplexador 2:1 (mux_2to1.vhd)  
  - seleciona entre duas entradas.
- Subtração com sinal (signed_subtractor.vhdl)  
  - calcula a diferença com sinal entre input_a e input_b.
- Soma sem sinal (unsigned_adder.vhdl)  
  - Soma dois valores sem sinal.
- Registrador (unsigned_register.vhdl)  
  - Registrador com carga controlada  
  - Possui sinal de controle que determina se o valor deve ser atualizado

##### -> CÁLCULO:

###### -> CÁLCULO DO ENDEREÇO:

- Determinar o índice que será usado para selecionar o par de amostras.
- O índice é pego da saída de um `unsigned_register`.
- A entrada desse registrador está ligada a um `mux_2to1`, que tem a função de escolher entre dois valores:
  - o valor zero, utilizado para reiniciar o índice no início de uma nova operação;
  - a saída de um `unsigned_adder`, que incrementa o valor atual do índice.
- O `unsigned_adder` recebe como entrada a saída do próprio registrador e a soma com o valor 1, representando o avanço para o próximo endereço.

###### -> CÁLCULO SAD:

- Duas amostras são carregadas em registradores de entrada: uma corresponde à amostra de referência e a outra à amostra atual a ser comparada.
- Essas amostras são enviadas para o componente `absolute_difference`, que calcula a diferença absoluta entre elas.
- O resultado dessa diferença é então enviado para um `unsigned_adder`, que soma a diferença ao valor previamente acumulado em um `unsigned_register`.
- Antes de a nova soma ser armazenada, ela passa por um `mux_2to1`, que seleciona entre dois valores:
  - o valor da soma atual (caso esteja acumulando SAD), ou
  - o valor zero (caso esteja iniciando o cálculo de uma nova SAD).
- O valor selecionado é armazenado em um primeiro `unsigned_register`, que funciona como acumulador parcial, e é o que fornece a segunda entrada para o somador.
- Esse registrador está conectado a um segundo `unsigned_register`, responsável por manter o valor final da SAD acumulada.
- A saída deste segundo registrador é conectada à porta de saída `sad`, que representa o resultado final da soma das diferenças absolutas calculada pelo circuito.

#### -> SAD_BC:

- É responsável por comandar a execução sequencial do cálculo da SAD, coordenando os componentes do bloco operativo (`sad_bo`) por meio de sinais de controle.
- Ele é implementado como uma Máquina de Estados Finitos (FSM), que transita entre estados bem definidos de acordo com os sinais de entrada e seu estado atual.
  - 6 estados:
    - **S0**: espera o sinal iniciar. Vai para S1 se iniciar = 1.
    - **S1**: inicializa componentes, zera e carrega os registradores, prepara o início dos cálculos.
      - zi = 1, ci = 1, zsoma = 1, csoma = 1.
    - **S2**: verifica se o índice atual ainda é menor que o limite (por menor).
    - **S3**: carrega as amostras nos registradores.
      - ler = 1, cpa = 1, cpb = 1.
    - **S4**: acumula a diferença absoluta.
      - ci = 1, csoma = 1.
    - **S5**: termina a operação, armazena o resultado final e volta para S0.
      - csad_reg = 1.

- A máquina de estados está dividida em três processos separados:

##### - Processo LCR (Load Current State / Reset)

```vhdl
LCR: process(clk, rst_a)
begin
    if (rst_a = '1') then
        EAtual <= S0;
    elsif (rising_edge(clk)) then
        EAtual <= PEstados;
    end if;
end process;
```

- Esse processo define o estado atual `EAtual`, que é inicializado como S0 no reset assíncrono (`rst_a = '1'`).
- A cada borda de subida do clock, o estado atual é atualizado com o próximo estado (`PEstados`).

##### - Processo LPE (Lógica de Próximo Estado)

```vhdl
LPE: process(EAtual, iniciar, menor)
begin
    case EAtual is
        when S0 =>
            if (iniciar = '1') then
                PEstados <= S1;
            else
                PEstados <= S0;
            end if;
```

- S0 -> S1;  
- S1 -> S2;  
- S2 -> S3 ou S2 -> S5;  
- S3 -> S4;  
- S4 -> S2;  
- S5 -> S0;

##### - Processo LS (Lógica de Saída):

- Define os sinais de controle usados pelo bloco operativo. Cada estado ativa sinais específicos:
  - **S0**: done = 1, ler = 0, zi = 0, ci = 0, cpa = 0, cpb = 0, csad_reg = 0, zsoma = 0, csoma = 0.
  - **S1**: done = 0, ler = 0, zi = 1, ci = 1, cpa = 0, cpb = 0, csad_reg = 0, zsoma = 1, csoma = 1.
  - **S2**: done = 0, ler = 0, zi = 0, ci = 0, cpa = 0, cpb = 0, csad_reg = 0, zsoma = 0, csoma = 0.
  - **S3**: done = 0, ler = 1, zi = 0, ci = 0, cpa = 1, cpb = 1, csad_reg = 0, zsoma = 0, csoma = 0.
  - **S4**: done = 0, ler = 0, zi = 0, ci = 1, cpa = 0, cpb = 0, csad_reg = 0, zsoma = 0, csoma = 1.
  - **S5**: done = 0, ler = 0, zi = 0, ci = 0, cpa = 0, cpb = 0, csad_reg = 1, zsoma = 0, csoma = 0.

#### -> Como o sad_bc se conecta ao sad_bo?

- zi, ci → zerar e carregar índice (`unsigned_register`)
- cpa, cpb → carregar amostras A e B nos registradores de entrada
- csoma, zsoma → controlar o registrador acumulador da SAD
- csad_reg → armazenar a saída final da SAD
- ler → habilitar leitura da memória externa (interface)
- done → indicar fim do processo

#### -> BITS_PER_SAMPLE:

- Define a largura dos dados processados no seu circuito, tornando-o reutilizável para diferentes necessidades.
- `bits_per_sample` é o número de bits usados para representar cada amostra:
  - No topo de cada componente, define-se um genérico chamado `BITS_PER_SAMPLE`

```vhdl
generic (
     BITS_PER_SAMPLE : integer := 8
);
```

- As entradas e saídas que processam os dados das amostras usam esse genérico para definir seu tamanho.

#### Simulação

- Fizemos a simulação apenas no vpl atendendo todos os casos testes definidos pelo professor.

## Outras observações

As dificuldades gerais estiveram relacionadas a pequenos detalhes que passaram despercebidos durante a implementação da SAD. Esses equívocos acabaram consumindo mais tempo do que o previsto. No entanto, conseguimos identificar e corrigir esses pontos por meio da depuração, o que nos permitiu concluir a implementação com sucesso.