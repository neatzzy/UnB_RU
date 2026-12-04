# language: pt
Funcionalidade: Cardápio público
    Como visitante do site
    Quero consultar o cardápio do restaurante sem entrar no sistema
    Para conhecer as refeições antes de criar uma conta

    Contexto:
        Dado que estou na página "Cardápio"

    Esquema do Cenário: Consultar o café da manhã durante o serviço
        Dado que hoje é <dia> durante o horário do café da manhã
        Então devo ver o cardápio de café da manhã de <dia>

        Exemplos:
            | dia           |
            | Domingo       |
            | Segunda-feira |
            | Terça-feira   |
            | Quarta-feira  |
            | Quinta-feira  |
            | Sexta-feira   |
            | Sábado        |

    Esquema do Cenário: Consultar o almoço durante o serviço
        Dado que hoje é <dia> durante o horário do almoço
        Então devo ver o cardápio de almoço de <dia>

        Exemplos:
            | dia           |
            | Domingo       |
            | Segunda-feira |
            | Terça-feira   |
            | Quarta-feira  |
            | Quinta-feira  |
            | Sexta-feira   |
            | Sábado        |

    Esquema do Cenário: Consultar a janta durante o serviço
        Dado que hoje é <dia> durante o horário do jantar
        Então devo ver o cardápio de jantar de <dia>

        Exemplos:
            | dia           |
            | Domingo       |
            | Segunda-feira |
            | Terça-feira   |
            | Quarta-feira  |
            | Quinta-feira  |
            | Sexta-feira   |
            | Sábado        |

    Esquema do Cenário: Consultar o cardápio de outro dia
        Quando seleciono <dia> no campo "cardapio-weekday" e consulto os cardápios
        Então devo ver todos os cardápios de <dia>

        Exemplos:
            | dia           |
            | Domingo       |
            | Segunda-feira |
            | Terça-feira   |
            | Quarta-feira  |
            | Quinta-feira  |
            | Sexta-feira   |
            | Sábado        |

    Cenário: Abrir a página quando nenhuma refeição está sendo servida
        Então devo ver o aviso de que nenhuma refeição está sendo servida
