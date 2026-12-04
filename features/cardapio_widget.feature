# language: pt
Funcionalidade: Widget do cardápio no portal do estudante
    Como estudante
    Quero ver o cardápio da refeição atual ou da próxima
    Para consultar as opções padrão, ovolactovegetarianas e vegetarianas estritas

    Contexto:
        Dado que sou estudante
        E que estou na página "Portal do Estudante"

    Esquema do Cenário: Refeição atual — café da manhã
        Dado que agora é <dia> durante o horário do café da manhã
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

    Esquema do Cenário: Refeição atual — almoço
        Dado que agora é <dia> durante o horário do almoço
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

    Esquema do Cenário: Refeição atual — jantar
        Dado que agora é <dia> durante o horário do jantar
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

    Esquema do Cenário: Próxima refeição antes do café da manhã
        Dado que agora é <dia> antes do café da manhã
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

    Esquema do Cenário: Próxima refeição entre o café da manhã e o almoço
        Dado que agora é <dia> depois do café da manhã e antes do almoço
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

    Esquema do Cenário: Próxima refeição entre o almoço e o jantar
        Dado que agora é <dia> depois do almoço e antes do jantar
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

    Esquema do Cenário: Café da manhã do dia seguinte após o jantar
        Dado que agora é <dia> depois do jantar
        Então devo ver o cardápio de café da manhã de <amanhã>

        Exemplos:
            | dia           | amanhã        |
            | Domingo       | Segunda-feira |
            | Segunda-feira | Terça-feira   |
            | Terça-feira   | Quarta-feira  |
            | Quarta-feira  | Quinta-feira  |
            | Quinta-feira  | Sexta-feira   |
            | Sexta-feira   | Sábado        |
            | Sábado        | Domingo       |
