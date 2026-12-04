# Sprint 3 — Refatoração e documentação

## 1. Integrantes e papéis

| Integrante | Matrícula | Papel na Sprint 3 |
| :--- | :--- | :--- |
| Anna Luiza Novaes Jansen Silva | 232024573 | Desenvolvedora |
| Evelyn Soares Pereira | 170102785 | Desenvolvedora |
| Gustavo Henrique Gomes Barbosa | 232002771 | **Scrum Master** e desenvolvedor |
| José Antônio Alcântara da Silva de Andrade | 232013031 | **Product Owner** e desenvolvedor |
| Luca Valderramos Cirino | 211066140 | Desenvolvedor |

## 2. Critérios da Sprint 3

O foco da sprint foi refatorar e documentar o código já entregue, seguindo o Capítulo 9 do ESaaS (Edição 1.2.1), sem mudar o comportamento do sistema.

| # | Critério | Ferramenta | Meta | Resultado | Onde está |
| :---: | :--- | :--- | :--- | :---: | :--- |
| 1 | ABC Score por método | RubyCritic (Flog) e RuboCop (`Metrics/AbcSize`) | < 20; métodos próximos de 20 também revistos | Maior Flog: 18,8; maior ABC: 15,17 | Seções 3 e 4 |
| 2 | Cobertura dos testes (RSpec) | SimpleCov | > 90% em cada controller e model do grupo | Total 100%; menor arquivo: 100% | Seção 5 |
| 3 | Happy path e sad path | Cucumber e RSpec | Todo caso de teste com os dois caminhos; features já definidas não alteradas | Todas as features ativas com cenário positivo e negativo (o sad path do widget do cardápio está no RSpec); features alteradas só no idioma | Seção 6 |
| 4 | Documentação do código | RDoc | Todo método com descrição, argumentos, retorno e efeitos colaterais | 100% documentado | Seção 7 |

> **Nota sobre o critério 3:** o enunciado pede que as features já definidas não sejam alteradas. Elas só foram traduzidas para o português, a pedido da professora, sem mudar cenários, passos nem comportamento (seção 6.2).

## 3. Resultado geral: antes e depois

- **Antes:** código entregue na Sprint 2 (`main`, commit `39e428d`).
- **Depois:** versão final da Sprint 3 (`sprint-3`, commit ⟨ ⟩).

As duas versões foram medidas com os mesmos comandos (seção 9).

| Métrica | Antes (Sprint 2) | Depois (Sprint 3) | Meta |
| :--- | :---: | :---: | :--- |
| **Complexidade (Flog, RubyCritic)** | | | |
| Maior Flog de um método | 48,7 (`StatementPdf#render`) | 18,8 (`MenuCatalog#widget_meal_at`) | < 20 |
| Métodos com Flog ≥ 20 | 13 | 0 | 0 |
| **ABC Score (RuboCop)** | | | |
| Maior ABC de um método | 43,19 (`StatementPdf#render`) | 15,17 (`StudentSessionsController#newacc`) | < 20 |
| Métodos com ABC ≥ 20 | 7 | 0 | 0 |
| Métodos com ABC entre 15 e 20 | 2 | 1 | — |
| **RubyCritic** | | | |
| Nota geral (`app` e `lib`) | 86,22 | 88,18 | — |
| **Testes** | | | |
| Cobertura total (SimpleCov, RSpec) | 77,82% | 100% | > 90% |
| Controllers e models abaixo de 90% | 5 | 0 | 0 |
| Exemplos do RSpec | 143 | 351 | 0 falhas |
| Features do Cucumber | 32 | 34 | — |
| Cenários do Cucumber | 147 | 192 | todos passando |
| **Documentação (RDoc)** | | | |
| Itens documentados (`rdoc -C app`) | 17,04% | 100% | 100% |
| Métodos sem documentação | 51 de 71 | 0 de 101 | 0 |
| Classes sem documentação | 24 de 24 | 0 de 36 | 0 |

**Sobre as ferramentas:**
- O RubyCritic mede a complexidade de cada método com o **Flog**, uma variação do ABC Score que dá pesos diferentes às atribuições (A), chamadas (B) e condições (C). As notas por método das seções 3 e 4 são as do Flog.
- O **ABC Score** propriamente dito foi medido com o cop `Metrics/AbcSize` do RuboCop, que já faz parte do projeto.
- A cobertura de "antes" foi medida rodando o SimpleCov sobre o código da Sprint 2, já que a gema só entrou no projeto nesta sprint (#98).
- O Cucumber de "antes" não tem a contagem de cenários passando porque, no Chrome atual, 33 cenários falhavam por causa da limpeza do navegador entre os testes, e não por erro do sistema. Isso foi corrigido nesta sprint (#107).

## 4. Refatorações

Medida com a nota de complexidade de cada método no RubyCritic (Flog). Os testes do RSpec e do Cucumber continuaram passando antes e depois de cada refatoração.

### 4.1. Métodos acima do limite (Flog ≥ 20)

| Método | Antes | Depois | Issue | PR | O que foi feito |
| :--- | :---: | :---: | :---: | :---: | :--- |
| `StatementPdf#render` | 48,7 | 5,1 | #108 | #140 | Dividido em métodos menores: criar o documento, cabeçalho, totais e tabela |
| `StatementsController#export_pdf` | 21,1 | 10,1 | #109 | #139 | Filtros repetidos viraram o método `filters`; a montagem do PDF foi para `statement_pdf` |
| `Shift#must_not_overlap_another_shift` | 27,9 | 7,2 | #152 | #151 | A busca dos outros turnos foi para `other_shifts` e a comparação dos horários para `overlaps?` |
| `RestaurantsController#update` e `TurnstilesController#update` | 20,1 | 7,1 | #115 | #142 | Retiradas as respostas em JSON geradas pelo scaffold, que o sistema não usa |
| `RestaurantsController#destroy` e `TurnstilesController#destroy` | 20,0 | 5,0 | #115 | #142 | Idem |
| `RestaurantsController#create` e `TurnstilesController#create` | 19,7 | 6,8 | #115 | #142 | Idem (feito junto com `update` e `destroy`, por isso fica nesta tabela) |
| `MenuCatalog#widget_menu_at` | 36,9 | 10,7 | #110 | #156 | A decisão de qual refeição mostrar foi para o novo `widget_meal_at` (18,8), com retorno antecipado, valores padrão no lugar de atribuições repetidas e o novo `meal_starts_at` no lugar do `SERVING_WINDOWS.fetch(...).first` repetido |
| `MenusController#show` | 24,7 | 13,2 | #111 | #156 | O carregamento de `@menus` e `@current_meal_key` foi para o novo método privado `load_menus` (12,7) |
| `AccessPointsController#create` | 29,8 | 12,9 | #112 | #155 | Extração da validação e da troca de catraca em métodos privados |
| `create` dos logins de admin, operador e estudante | 25,0 | 8,5 | #113 | #147 | A validação do usuário, a autenticação e a resposta de falha foram para métodos privados (`valid_userid`, `authenticate_*` e `failed_login`) |
| `StudentSessionsController#newacc` | 21,5 | 16,0 | #114 | #147 | A criação da conta foi para o método privado `create_new_student`, que devolve se salvou e a conta com os erros |
| `GlobalHistoryPdf#rows` | 23,2 | 10,6 | — | #179 | O cabeçalho virou a constante `HEADERS` e a montagem de cada linha foi para `access_row`, `student_name`, `status_label` e `reason_label` |

### 4.2. Melhorias adicionais (métodos já abaixo de 20)

Métodos que já estavam abaixo do limite, mas foram simplificados junto com outra refatoração ou por estarem perto dele.

| Método | Antes | Depois | Issue | PR | O que foi feito |
| :--- | :---: | :---: | :---: | :---: | :--- |
| `StatementsController#show` | 18,0 | 7,8 | #109 | #139 | A consulta dos lançamentos foi para `filtered_transactions` |
| `AccessControlController#check` | 16,4 | 13,8 | #131 | #134 | A regra de cobrar a refeição foi para `Student#pay_meal`, usada também pelo Terminal de Validação |
| `StatementsController#filtered_transactions` | 17,2 | 12,8 | #75 | #151 | Com os filtros novos o método subiu para 17,2; os filtros passaram a ser lidos uma vez só |
| `CreditCard#expiry_not_in_the_past` | 16,6 | 8,2 | — | #171 | O cálculo do último dia da validade foi para `last_valid_day` |
| `StatementsController#prepare_page` | 16,1 | 13,1 | — | #171 | Os totais dos cards foram para `prepare_totals` |
| `StatementPdf#write_header` | 15,9 | 13,5 | — | #171 | A linha dos filtros foi para `filters_line` |
| `RechargesController#create` | 15,2 | 8,2 | — | #171 | A resposta de erro foi para `render_error` |

## 5. Cobertura dos testes (SimpleCov)

Cobertura de linhas de cada controller, model e PDF do projeto. "—" na coluna de antes indica um arquivo que ainda não existia na Sprint 2 ou que nenhum teste carregava.

| Arquivo | Antes | Depois |
| :--- | :---: | :---: |
| `controllers/access_control_controller.rb` | 100% | 100% |
| `controllers/access_points_controller.rb` | 100% | 100% |
| `controllers/admin_sessions_controller.rb` | 100% | 100% |
| `controllers/admin_shifts_controller.rb` | — | 100% |
| `controllers/application_controller.rb` | 100% | 100% |
| `controllers/concerns/admin_authentication.rb` | — | 100% |
| `controllers/concerns/authentication.rb` | — | 100% |
| `controllers/concerns/student_authentication.rb` | 100% | 100% |
| `controllers/fastpass_controller.rb` | — | 100% |
| `controllers/fastpass_quotas_controller.rb` | — | 100% |
| `controllers/global_histories_controller.rb` | — | 100% |
| `controllers/home_controller.rb` | — | 100% |
| `controllers/menus_controller.rb` | — | 100% |
| `controllers/operator_sessions_controller.rb` | 100% | 100% |
| `controllers/recharges_controller.rb` | 100% | 100% |
| `controllers/restaurants_controller.rb` | 39,5% | 100% |
| `controllers/statements_controller.rb` | 100% | 100% |
| `controllers/student_portal_controller.rb` | 100% | 100% |
| `controllers/student_sessions_controller.rb` | 72,7% | 100% |
| `controllers/turnstiles_controller.rb` | — | 100% |
| `models/access.rb` | — | 100% |
| `models/account.rb` | 100% | 100% |
| `models/credit_card.rb` | 100% | 100% |
| `models/fast_pass_cycle.rb` | — | 100% |
| `models/fast_pass_enrollment.rb` | — | 100% |
| `models/fast_pass_raffle.rb` | — | 100% |
| `models/fast_pass_setting.rb` | — | 100% |
| `models/menu_catalog.rb` | 71,8% | 100% |
| `models/notification.rb` | — | 100% |
| `models/recharge.rb` | 100% | 100% |
| `models/restaurant.rb` | 70,0% | 100% |
| `models/shift.rb` | — | 100% |
| `models/student.rb` | 100% | 100% |
| `models/timeframe.rb` | — | 100% |
| `models/transaction.rb` | 100% | 100% |
| `models/turnstile.rb` | 84,2% | 100% |
| `pdfs/global_history_pdf.rb` | — | 100% |
| `pdfs/statement_pdf.rb` | 100% | 100% |
| **Total** | **77,82%** | **100%** |

## 6. Happy path, sad path e alterações nas features

### 6.1. Happy path e sad path

- **Cucumber:** das 34 features, 25 estão ativas (as outras são `@wip`, de funcionalidades ainda não implementadas). Todas as ativas têm cenários positivos e negativos, exceto `cardapio_widget.feature`. Como as features já definidas não podem ser alteradas, o sad path do cardápio entrou no RSpec (#144).
- **RSpec:** os specs cobrem os casos de sucesso e de recusa: login inválido, saldo insuficiente, nome duplicado, filtro sem resultado, acesso sem login etc. Nesta sprint entraram os sad paths:
  - do PDF do extrato e da página inicial (#143, PR #145);
  - do cardápio (#144, PR #169): índice de dia inválido, refeição sem conteúdo no JSON, arquivo inexistente e JSON inválido;
  - da edição de turnos (PR #176): fim antes do início, sobreposição com outro turno e horário inexistente.

### 6.2. Alterações nas features

A pedido da professora, todas as features foram traduzidas para o português (`# language: pt`). A tradução mudou **só o idioma**: cada feature manteve os mesmos cenários, os mesmos passos e o mesmo comportamento. Os passos (`step_definitions`) foram traduzidos junto, e os cenários que passavam antes da tradução continuaram passando.

| Features | Responsável | PR ou commit |
| :--- | :--- | :--- |
| Restaurante: adicionar, editar e remover | José Antônio | commit `26e44dd` |
| Catraca: adicionar, editar e remover | José Antônio | commit `4a6803c` |
| Ponto de acesso: conectar e desconectar | José Antônio | commit `c3cd748` |
| Steps do cardápio | José Antônio | commits `357720f` e `6b24224` |
| Recarga, extrato, exportação do extrato, página inicial e terminal | Evelyn | #157 |
| Turnos | Evelyn | #158 |
| Histórico global (retirada do `@wip`) | Evelyn | #159 |
| Logins e cadastro do estudante | Anna | #162 |
| Controle de acesso | Luca | #163 |
| Passo da catraca no terminal | Evelyn | #164 |
| Histórico global | Luca | #165 |
| Exportação do histórico global | Luca | #166 |
| FastPass: inscrição, notificação e modo da catraca | Evelyn | #167 |
| FastPass: passe e validação; histórico da catraca | Anna | #168 |
| FastPass: cotas e status do sorteio | Evelyn | #160 |
| Cardápio público e widget | Gustavo | #175  |
| Time-frames (adicionar, remover e configurar) | Anna | #177 |

As refatorações da seção 4 não alteraram nenhuma feature.

## 7. Documentação (RDoc)

| | Antes (Sprint 2) | Depois (Sprint 3) |
| :--- | :---: | :---: |
| Itens documentados (classes, módulos, constantes e métodos) | 17,04% | 100% (189 de 189) |
| Métodos sem documentação | 51 de 71 | 0 de 101 |
| Classes sem documentação | 24 de 24 | 0 de 36 |

Cada método documentado responde às quatro perguntas do enunciado: o que faz, quais argumentos recebe, o que retorna (e se há mais de um retorno) e quais efeitos colaterais tem. Os comentários são em Markdown (`markup: markdown` no `.rdoc_options`). Exemplo:

```ruby
##
# Descobre qual dia da semana mostrar.
#
# Não recebe argumentos no método. Lê `params[:weekday]` e usa
# `@today`, que precisa estar preenchido antes.
#
# Retorna um Integer de 0 a 6. Há dois retornos possíveis:
# - o dia de `params[:weekday]`, quando é um único dígito de 0 a 6;
# - `@today`, quando o parâmetro está ausente, vazio ou inválido
#   (por exemplo `"9"`, `"-1"` ou `"abc"`).
#
# Não tem efeitos colaterais.
def selected_weekday
```

## 8. Features entregues

| Feature | Issue | Pontos | Responsável | PR | Regras de negócio |
| :--- | :---: | :---: | :--- | :---: | :--- |
| landing_page | #92 | 1 | Evelyn Soares | #104 | A página inicial (`/`) mostra o cardápio da próxima refeição e a entrada de cada perfil: login e cadastro do estudante, login do operador e do admin; funciona com ou sem login |
| validation_terminal | #131 | 1 | Evelyn Soares | #134 | O operador digita a matrícula no Terminal de Validação; com saldo, libera a entrada e debita R$ 4,50; sem saldo ou com matrícula não cadastrada, bloqueia com mensagem; recarregar a página não debita de novo |
| history_student (filtros do extrato) | #75 | 0 | Evelyn Soares | #151 | O extrato também filtra por refeição (café, almoço e jantar) e por restaurante; a refeição vem do turno gravado no acesso na hora da validação; a tabela mostra a refeição e o restaurante · catraca, e o PDF leva os filtros |
| history_global | #38 | 2 | Luca Cirino | #150 | O admin vê todos os acessos, dos mais recentes para os mais antigos, e pode filtrar por restaurante e por catraca; sem acessos, aparece uma mensagem de histórico vazio |
| history_global_export | #39 | 3 | Luca Cirino | #153 | O admin exporta o relatório global em PDF; o PDF segue os filtros de restaurante e de data da tela; sem acessos (ou com um filtro sem resultados), a exportação mostra a mensagem de histórico vazio em vez de gerar o PDF |
| shift_edit | #50 | 1 | Gustavo Henrique | #148 | O admin define o início e o fim do turno de cada refeição; o turno é recusado se termina antes de começar, se usa um horário que não existe ou se sobrepõe outro turno |
| fastpass_quota | #36 | 1 | Evelyn Soares | #160 | O admin define quantas vagas de FastPass cada janela do turno oferece e pode voltar às cotas padrão; o sorteio nunca dá mais passes que a cota; cota zero, negativa, não numérica ou acima da capacidade da catraca é recusada |
| fastpass_status | #37 | 1 | Evelyn Soares | #160 | O estudante vê o estado do FastPass de cada refeição (aberto para o sorteio, com a hora do resultado; pendente de uso; inativo); refeição sem janelas de FastPass aparece como indisponível |

## 9. Como reproduzir as análises

Os comandos de testes, cobertura e RubyCritic estão no [README](https://github.com/dede6giu/UnB_RU#readme). Além deles, foram usados:

```bash
# Nota Flog de cada método, da maior para a menor
bundle exec flog -a -m app

# ABC Score (RuboCop); para ver todos os métodos, use uma configuração com Metrics/AbcSize: { Max: 0 }
bundle exec rubocop --only Metrics/AbcSize app lib

# Documentação (RDoc): gera doc/index.html; com -C, lista o que falta documentar
bundle exec rdoc app
bundle exec rdoc -C app
```

## 10. Velocity

| Sprint | Pontos planejados | Pontos entregues | % entregue |
| :--- | :---: | :---: | :---: |
| Sprint 1 | — | — | — |
| Sprint 2 | 29 | 21 | 72% |
| Sprint 3 | 22 | 10 | 45,5% |

Os pontos vêm do número entre colchetes no título de cada issue de feature. As tarefas de refatoração, documentação, testes e bugs não têm pontos, e o foco desta sprint foi justamente refatoração e documentação.

Os 22 pontos planejados somam as 4 features que vieram da Sprint 2 (8 pontos), as 10 features bônus (11 pontos) e 3 features novas (3 pontos):

| Feature | Issue | Pontos | Origem | Situação |
| :--- | :---: | :---: | :--- | :--- |
| shift_edit | #50 | 1 | Sprint 2 | Entregue (#148) |
| history_global | #38 | 2 | Sprint 2 | Entregue (#150) |
| history_global_export | #39 | 3 | Sprint 2 | Entregue (#153) |
| history_turnstile | #42 | 2 | Sprint 2 | Não entregue (`@wip`) |
| landing_page | #92 | 1 | Nova | Entregue (#104) |
| validation_terminal | #131 | 1 | Nova | Entregue (#134) |
| Terminal com modo FastPass | #132 | 1 | Nova | Não entregue |
| fastpass_quota | #36 | 1 | Bônus | Entregue (#160) |
| fastpass_status | #37 | 1 | Bônus | Entregue (#160) |
| fastpass_access_control | #32 | 1 | Bônus | Não entregue (`@wip`) |
| fastpass_enroll | #33 | 1 | Bônus | Não entregue (`@wip`) |
| fastpass_notification | #34 | 1 | Bônus | Não entregue (`@wip`) |
| fastpass_pass | #35 | 1 | Bônus | Não entregue (`@wip`) |
| timeframe_add | #52 | 1 | Bônus | Não entregue (`@wip`) |
| timeframe_removal | #53 | 1 | Bônus | Não entregue (`@wip`) |
| timeframe_settings | #54 | 2 | Bônus | Não entregue (`@wip`) |
| turnstile_mode | #57 | 1 | Bônus | Não entregue (`@wip`) |
| **Total** | | **22** | | **10** |

## 11. Contribuições por integrante

**Anna Luiza**
- **Refatoração:** cardápio (`MenuCatalog#widget_menu_at` e `MenusController#show`) e criação de ponto de acesso (`AccessPointsController#create`) (#155, #156).
- **Tradução das features:** logins e cadastro do estudante, FastPass (passe e validação), histórico da catraca e time-frames (#161, #162, #168, #177).
- **Testes:** testes do cardápio (#169).
- **Documentação:** parte do RDoc e os itens que faltavam para chegar a 100% (#170, #180).
- **Correções:** redirecionamento no login/logout, ajustes finais e steps do cardápio na página inicial (#154, #178, #181).

**Evelyn Soares**
- **Refatoração:** extrato e PDF do extrato, recarga, validade do cartão, controle de acesso e respostas JSON de restaurante e catraca (#139, #140, #142, #151, #171).
- **Features novas:** Terminal de Validação, filtros do extrato por refeição e restaurante, cotas e status do FastPass, e histórico global saindo do `@wip` (#134, #151, #159, #160).
- **Tradução das features:** recarga, extrato, página inicial, terminal, turnos, FastPass (inscrição, notificação e modo da catraca) e demais ajustes (#157, #158, #164, #167, #173).
- **Testes:** sad paths do PDF e da página inicial (#145).
- **Documentação:** RDoc dos logins, do `exigir_admin` e dos arquivos gerados pelo Rails (#172).

**Gustavo Henrique**
- **Feature nova:** edição dos turnos de cada refeição (#148).
- **Tradução das features:** cardápio público, widget e turnos (#174, #175).
- **Testes:** testes do controller de turnos do admin (#176).

**José Antônio**
- **Refatoração:** logins de admin, operador e estudante e cadastro do estudante (#147).
- **Tradução das features:** restaurante, catraca, ponto de acesso e steps do cardápio (commits `26e44dd`, `4a6803c`, `c3cd748`, `357720f`, `6b24224`).
- **Testes:** RSpec de restaurante e catraca, e cobertura completa do cadastro e login do estudante (#137, #149).
- **Documentação:** primeira rodada do RDoc nos métodos e classes (#130).

**Luca Cirino**
- **Features novas:** histórico global de acessos e exportação em PDF com filtros (#150, #153).
- **Refatoração e documentação:** PDF do histórico global (#179).
- **Tradução das features:** controle de acesso, histórico global e exportação (#163, #165, #166).

## 12. Uso de IA

| Integrante | Ferramenta | Parte do projeto | Estratégia |
| :--- | :--- | :--- | :--- |
| Evelyn Soares | Claude Code, modelo Claude Opus 5.5 (Anthropic) | #92 Página inicial, #131 Terminal de Validação, #75 Filtros do extrato, #36 e #37 FastPass (cotas e status do sorteio), tradução das features para português e correção de bugs | Usei o Claude Code como par de programação: para cada issue, eu definia o objetivo e o comportamento esperado com o prompt, e ele propunha o código, e se estivesse correto eu aprovava, senão eu fazia uma revisão e pedia pra que ele refizesse o código como deveria funcionar.<br>Nas features novas, segui TDD: primeiro o teste vermelho, depois o código mínimo para passar, pedindo explicação também.<br>Na refatoração, medi a nota de cada método no RubyCritic antes e depois com o CLaude e pedi que ele dividisse os métodos grandes em métodos menores; só aceitei a mudança quando os mesmos testes continuavam passando, a nota do RubyCritic estava correta.<br>Nos bugs, eu reproduzia o erro no navegador, investigava a causa com a IA para depois corrigir.<br>Na tradução, mantive o mesmo número de cenários e passos de cada feature e conferi que os mesmos cenários continuavam passando, fiz as traduções com ajuda da IA.<br>Só aprovei mudanças depois de entender, conferir, testar e de rodar os comandos de cucumber, rspec, rdoc etc. |
| Anna Luiza | Claude Code, modelo Claude Opus 5.5 (Anthropic) | Tradução das features de login (#162), do FastPass e do histórico da catraca (#168); #144 RSpec do cardápio; #121 e #141 RDoc do cardápio, da conta e do portal do estudante; levantamento das métricas desta página | Nos testes, usei a IA no modo de dicas: ela apontava o que faltava cobrir e fazia perguntas, e eu escrevia os specs.<br>Na documentação, a IA redigiu os comentários RDoc a partir do código, e eu revisei cada um conferindo as quatro perguntas do enunciado.<br>As métricas de antes e depois foram medidas rodando as ferramentas no código da Sprint 2 e no da Sprint 3.<br>Só enviei as mudanças depois de rodar RSpec, RuboCop e `rdoc -C`. |
| Gustavo Henrique | Codex, modelo GPT-6 (OpenAI) | Tradução das features de cardápio; teste de rotas do AdminShiftsController; documentação RDoc do MenusController e do AdminShiftsController | Utilizei a IA como ferramenta de apoio em tarefas pontuais, como revisão de traduções, organização dos testes e elaboração de comentários RDoc. As decisões de implementação e as alterações realizadas foram avaliadas por mim, buscando garantir que estivessem de acordo com as regras e o funcionamento do projeto. Também executei os testes RSpec para validar as alterações antes de mantê-las. |
| José Antônio | — | — | Não utilizei IA neste projeto. |
| Luca Cirino | Gemini 3.8 Flash e Gemini Pro (Google) e Github Copilot | #38 Histórico global de acessos, #39 Exportação do histórico global em PDF, refatoração e RDoc do `GlobalHistoryPdf` e tradução das features | Continuei usando a IA como tutora, passei a ela as features e as regras de negócio do histórico global e a usei para planejar o trabalho em etapas, cada uma com seus testes de RSpec e Cucumber, e para depurar erros.<br>Na refatoração, o flog apontou o `GlobalHistoryPdf#rows` com 23,2; com a ajuda da IA separei partes dele em métodos menores.<br>Na documentação, a IA ajudou a redigir os comentários RDoc, que eu revisei e conferi com `rdoc -C`.<br>Conferi que os cenários continuavam passando e só enviei as mudanças depois de rodar RSpec, Cucumber e RuboCop.  Utilizei, também, o GitHub copilot para a revisão das minhas Pull Requests.|
