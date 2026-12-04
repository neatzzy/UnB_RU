# language: pt
Funcionalidade: Conectar a uma catraca
    Como um operador
    Eu quero escolher uma catraca de um restaurante para operá-la

    Contexto:
        Dado que sou um operador
        E existem restaurantes com catracas
        E que eu estou na página "Configuração de Ponto"

    # Cenários Positivos
    Cenário: Escolher uma catraca pronta
        Dado que conheço uma catraca ativa
        Quando eu escolho a catraca que conheço
        E eu clico no botão de iniciar operação
        Então eu devo estar na página do "Terminal de Validação"
        E devo ver a minha catraca

    # Cenários Negativos
    Cenário: Não escolher nenhuma catraca
        Quando eu clico no botão de iniciar operação
        Então eu devo estar na página de "Configuração de Ponto"
        E devo ver uma mensagem de escolha uma catraca

    Cenário: Escolher uma catraca inativa
        Dado que conheço uma catraca inativa
        Quando eu escolho a catraca que conheço
        E eu clico no botão de iniciar operação
        Então eu devo estar na página de "Configuração de Ponto"
        E devo ver uma mensagem de catraca inativa

    Cenário: Escolher uma catraca atualmente operando
        Dado que conheço uma catraca operando
        Quando eu escolho a catraca que conheço
        E eu clico no botão de iniciar operação
        Então eu devo estar na página de "Configuração de Ponto"
        E devo ver uma mensagem de catraca já em operação