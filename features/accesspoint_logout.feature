# language: pt
Funcionalidade: Desconectar de uma catraca
    Como um operador
    Eu desejo desconectar de uma catraca para trocar de catraca ou encerrar meu turno

    Contexto:
        Dado que sou um operador
        E eu tenho uma catraca
        E que eu estou na página "Terminal de Validação"

    # Cenários Positivos
    Cenário: Desconectar da catraca
        Quando eu clico no botão de desconectar da catraca
        E eu confirmo
        Então eu devo estar na página de "Configuração de Ponto"
        E não devo ter uma catraca

    # Cenários Negativos
    Cenário: Cancelar antes de desconectar
        Quando eu clico no botão de desconectar da catraca
        E eu cancelo
        Então eu devo estar na página de "Terminal de Validação"
        E eu devo ter a minha catraca