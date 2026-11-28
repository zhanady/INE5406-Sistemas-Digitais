# INE5406 - Sistemas Digitais

Projetos e exercícios em VHDL desenvolvidos na disciplina INE5406 (Sistemas Digitais) do curso de Ciência da Computação da UFSC, semestre 2025.1.

## Estrutura

```
.
├── exercicios/
│   ├── ex1-troca-sinal/              troca de sinal em 4 bits com somadores completos e meio somadores
│   ├── ex2-diferenca-absoluta/       diferença absoluta entre dois inteiros sem sinal de 8 bits
│   ├── ex3-contador-generico/        contador de N bits com carga e reset síncrono
│   ├── ex4-processador-imagens/      processador de imagens paralelo e parametrizável
│   ├── ex5-fsm-pedra-papel-tesoura/  máquina de estados do jogo pedra, papel e tesoura
│   └── ex6-sad-bo-bc/                soma das diferenças absolutas (SAD) com bloco operativo e bloco de controle
├── sad/                              Atividade Prática 2: síntese no Quartus do circuito SAD (exercício 6)
│   ├── rtl/                          descrição RTL e projeto do Quartus
│   ├── relatorio-ap2.md              relatório da atividade
│   └── resultados.json               resultados da síntese
└── acelerador-criptografia/          projeto final: acelerador de criptografia RSA com exponenciação modular
    ├── Datapath/                     componentes do bloco operativo
    ├── testbench/                    testbenches dos componentes
    ├── cryptoacc_bc.vhd              bloco de controle
    └── usertop.vhd                   conexão entre bloco de controle e bloco operativo
```

Os arquivos `partes_a_corrigir.json` dos exercícios 4 e 6 contêm o retorno da correção automática.

## Ferramentas

- Quartus Prime (síntese)
- ModelSim / GHDL (simulação dos testbenches)
