# language: pt
Funcionalidade: Relatório global de acessos
    Como um administrador
    Eu quero ver todas as entradas de acesso
    Para que eu possa filtrá-las por restaurante e catraca

    Contexto:
        Dado que sou um admin
        E que existem restaurantes com catracas
        E que estou na página "Histórico Global"

    # Cenários positivos
    Cenário: Ver todos os acessos sem agrupamento
        Dado que existe histórico global
        Então devo ver os acessos mais recentes primeiro

    Cenário: Filtrar o relatório por restaurante
        Dado que conheço um restaurante
        E que existe histórico global
        Quando filtro pelo restaurante que conheço
        Então devo ver apenas as entradas do restaurante que conheço

    Cenário: Filtrar o relatório por catraca
        Dado que conheço um restaurante
        E que conheço uma catraca do restaurante que conheço
        E que existe histórico global
        Quando filtro pela catraca que conheço
        Então devo ver apenas as entradas da catraca que conheço

    # Cenários negativos
    Cenário: Sem histórico ainda
        # Dado que não existe histórico global
        Então devo ver uma mensagem de histórico global vazio
