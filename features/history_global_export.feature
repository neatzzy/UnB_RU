# language: pt
Funcionalidade: Exportar o relatório global em PDF
    Como um administrador
    Eu quero exportar o relatório global de operação em PDF
    Para que eu possa usá-lo em auditorias internas

    Contexto:
        Dado que sou um admin
        E que estou na página "Relatório Global de Operação"

    # Cenários positivos
    Cenário: Baixar Relatório Global de Operação
        Dado que existe histórico global
        Quando clico no botão de exportar PDF
        Então um PDF do histórico global é baixado

    Esquema do Cenário: O PDF segue o filtro por restaurante
        Dado que existe histórico de acessos nos restaurantes "<filtrado>" e "<nao_filtrado>"
        Quando filtro pelo restaurante "<filtrado>"
        E clico no botão de exportar PDF
        Então um PDF do histórico global é baixado
        E o PDF deve conter apenas entradas do restaurante "<filtrado>"

        Exemplos:
        | filtrado | nao_filtrado |
        | Gama     | Darcy        |
        | Careca   | Executivo    |
        | R1       | R2           |

    Cenário: O PDF segue o filtro por data
        Dado que existe histórico global
        E que existe histórico global hoje
        Quando filtro por hoje
        E clico no botão de exportar PDF
        Então um PDF do histórico global é baixado
        E o PDF deve mostrar o filtro por data de hoje

    # Cenários negativos
    Cenário: Tentar exportar sem dados associados
        Quando clico no botão de exportar PDF
        Então devo ver uma mensagem de histórico global vazio

    Cenário: Filtrar sem resultados
        Dado que existe histórico de acessos no restaurante "<r1>"
        Quando filtro pelo restaurante "<r2>"
        E clico no botão de exportar PDF
        Então devo ver uma mensagem de histórico global vazio
