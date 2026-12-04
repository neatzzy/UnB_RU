### Papéis
- Scrum Master: Anna Luiza Novaes Jansen Silva
- Product Owner: Luca Valderramos Cirino
- Desenvolvedores: todos os membros da equipe
  - Anna Luiza Novaes Jansen Silva
  - Evelyn Soares Pereira
  - Gustavo Henrique Gomes Barbosa
  - José Antônio Alcântara da Silva de Andrade
  - Luca Valderramos Cirino

### Features Essenciais
| Feature | Issue | Pontos | Responsável | Regras de negócio |
| :--- | :--- | :--- | :--- | :--- |
| login_admin | #43 | 1 | Anna Luiza | Matrícula de 7 dígitos e senha de pelo menos 8 caracteres; recusa matrícula inválida ou inexistente e senha incorreta; após o login, vai para Restaurantes |
| login_operator | #44 | 1 | Anna Luiza | Mesmas regras do admin; após o login, vai para a Configuração de Ponto |
| login_student | #45 | 1 | Anna Luiza | Matrícula no formato AA SS DDDDD (ano 00–26, semestre 10 ou 20); após o login, vai para o portal do estudante |
| wallet_add | #59 | 1 | Evelyn Soares | Pacotes de refeições ou outra quantidade, a R$ 4,50 cada; pagamento por PIX ou cartão de crédito; os dados do cartão só são conferidos; com erro, continua na recarga com a mensagem e o saldo não muda; com sucesso, continua na recarga com o saldo novo e a recarga aparece no extrato |
| restaurant_add | #47 | 1 | José Antônio | Restaurantes com nome e campus |
| restaurant_edit | #48 | 1 | José Antônio | Não devem existir restaurantes com mesmo nome e campus |
| restaurant_removal | #49 | 1 | José Antônio | Não é permitido remover restaurantes com catracas em operação |
| signup_student | #51 | 1 | José Antônio | Criação de uma Account 'student'; o nome não pode ser vazio |
| turnstile_add | #55 | 1 | José Antônio | Catracas com nome, associadas a um restaurante e com um modo operacional |
| turnstile_edit | #56 | 1 | José Antônio | Não devem existir catracas com mesmo nome associadas ao mesmo restaurante |
| turnstile_removal | #58 | 1 | José Antônio | Catracas não podem ser removidas se estão em operação |
| access_control | #27 | 1 | Luca Cirino | Refeição a R$ 4,50; recusa matrícula não cadastrada com mensagem de erro; com saldo insuficiente, bloqueia, exibe mensagem e não altera saldo nem extrato; com saldo suficiente, libera acesso, debita o valor da refeição e registra o consumo no extrato |

### Features Complementares
| Feature | Issue | Pontos | Responsável | Regras de negócio |
| :--- | :--- | :--- | :--- | :--- |
| accesspoint_setup | #29 | 1 | Anna Luiza | Exige login de operador; recusa nenhuma catraca escolhida, catraca inativa e catraca já em operação; ao trocar de catraca, a anterior é liberada automaticamente |
| accesspoint_logout | #28 | 1 | Anna Luiza | Pede confirmação antes de desconectar; ao confirmar, a catraca volta a ficar ativa; é possível cancelar |
| history_student | #40 | 2 | Evelyn Soares | Lançamentos do mais novo para o mais antigo, com data e hora, tipo, meio e valor; cards de total gasto, refeições realizadas e total recarregado; filtros por período e por tipo; 10 lançamentos por página, mantendo os filtros |
| history_student_export | #41 | 3 | Evelyn Soares | Exporta em PDF todos os lançamentos dos filtros escolhidos, com nome, matrícula, filtros, data da exportação, totais e saldo; sem lançamentos no filtro, volta para o extrato com um aviso |
| cardapio_public | #30 | 1 | Gustavo Henrique | Acesso público; carrega o cardápio do cardapio.json; permite selecionar outros dias; mostra a refeição atual conforme os horários oficiais (07h–09h30, 11h–14h30 e 17h–19h30); informa quando nenhuma refeição está sendo servida |
| cardapio_widget | #31 | 1 | Gustavo Henrique | Mostra a refeição atual ou a próxima, com o cardápio e o dia correspondente; entre refeições, indica a próxima; após o jantar, mostra o café da manhã do dia seguinte |

### Features Bônus
Não foram implementadas por terem baixa prioridade; estão planejadas para a Sprint 3.

### Velocity

| Sprint | Pontos planejados | Pontos entregues | % entregue |
| :--- | :---: | :---: | :---: |
| Sprint 1 | — | — | — |
| Sprint 2 | 29 | 21 | 72% |

A Sprint 1 foi dedicada ao planejamento e à estimativa, sem entrega de features.

**Velocity da Sprint 2: 21 pontos**

#### O que não foi entregue

| Feature | Issue | Pontos | Destino |
| :--- | :--- | :---: | :--- |
| shift_edit | #50 | 1 | Sprint 3 |
| history_global | #38 | 2 | Sprint 3 |
| history_turnstile | #42 | 2 | Sprint 3 |
| history_global_export | #39 | 3 | Sprint 3 |
| **Total** | | **8** | |

**Justificativa:** não houve tempo hábil para concluir essas features dentro da sprint, por isso elas foram repriorizadas para a Sprint 3.

Pontos conforme a estimativa da Sprint 1.

### Uso de IA
| Integrante | Ferramenta | Parte do projeto | Estratégia |
|---|---|---|---|
| Evelyn Soares | Claude Code, modelo Claude Opus 5.5 (Anthropic) | #59 Recarga de saldo, #40 Extrato e histórico, #41 Exportar extrato em PDF | Antes de pedir qualquer código, eu lia a issue e a `.feature` e conferia o modelo que fizemos no relatório.<br>Nos testes (TDD), primeiro escrevi a ideia e alguns pseudocódigos e pedi ajuda à IA com a sintaxe, que eu ainda estou aprendendo. Depois que a IA escreveu o primeiro teste, eu o revisei, pedi uma explicação linha por linha do que ainda não sabia e o aceitei. A partir do primeiro teste já dava para entender o formato, e os outros foram mais rápidos.<br>Só aprovava uma mudança depois de entendê-la. Testei tudo no navegador e, os problemas que não consegui resolver sozinha, depurei junto com o Claude.<br>Exemplo de prompt: "Escreve o primeiro teste vermelho spec do model Student e me explica linha por linha" |
| Anna Luiza | Claude (Anthropic), modelo Opus 5.5 | #43, #44, #45 (logins), #29 (configuração de ponto de acesso) e #28 (desconexão) | Usei a IA como tutora e pedi que ela não escrevesse o código. Ela explicava o enunciado e os conceitos de Rails, Cucumber e RSpec, indicava o próximo passo e interpretava os erros que eu colava do terminal.<br>Gerado pela IA, com revisão minha: testes RSpec. Perguntei se meus testes cobriam todos os casos, e a IA gerou os casos faltantes.<br>Exemplos de prompts:<br>- Entendimento: "me ajude a entender o que eu preciso fazer e o passo a passo"<br>- Orientação: "Onde parei na minha parte da sprint 2. Lembre-se: não escreva o código por mim e antes de qualquer modificação no repositório pergunte"<br>- Depuração: saída do Cucumber ou do RSpec colada, seguida de "onde to errando"<br>- Correção pontual: "me ajude a consertar a estrutura do AccessPointsController" |
| Gustavo Henrique | Codex, modelo GPT-6 (OpenAI) | #30 Cardápio público (cardapio_public.feature) e #31 Widget do cardápio (cardapio_widget.feature) | Utilizei o Codex como ferramenta de apoio durante o desenvolvimento para esclarecer dúvidas sobre Ruby on Rails, compreender a estrutura do sistema, identificar erros e encontrar possíveis soluções. Também utilizei a IA para auxiliar na elaboração e execução de testes e para entender melhor as funcionalidades necessárias ao projeto. |
| José Antônio | — | — | Não utilizei IA durante este projeto. |
| Luca Cirino | Gemini 3.8 Flash e Gemini Pro (Google) | #27 Controle de acesso (PR #69) | Disponibilizei à IA os PDFs de requisitos do projeto e a usei como tutora para estruturar o fluxo de trabalho, configurar ferramentas e dependências (RSpec), depurar e prevenir falhas futuras. Também a usei para validar a conformidade com o projeto e garantir, por meio de testes, que o restante do código não fosse quebrado. |