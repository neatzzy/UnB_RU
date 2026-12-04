## Parte 1

### Papéis
- Scrum Master: José Antônio Alcântara da Silva de Andrade
- Product Owner: Evelyn Soares Pereira

### Funcionalidades e regras de negócio
O sistema tem quatro tipos de usuário: estudante, operador (funcionário na catraca), administrador e visitante não logado. Cada funcionalidade abaixo é uma issue da Sprint 1; as regras vêm dos cenários discutidos nas issues e do Figma.
 
| Funcionalidade                              | Usuário                | Regras de negócio                                                                                                                                                                   |
| :------------------------------------------ | :--------------------- | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Cadastro de Usuário                         | Visitante (não logado) | Cadastro com matrícula (9 dígitos), nome e senha; não aceita matrícula inválida nem estudante já cadastrado; senha com pelo menos 8 caracteres; login com matrícula e senha corretas |
| Recarga de Saldo                            | Estudante              | Adiciona créditos via PIX ou cartão de crédito; não aceita valor menor ou igual a zero; não aceita número, validade ou CVV do cartão inválidos                                      |
| Extrato e Histórico                         | Estudante              | Vê o extrato de recargas e o histórico de refeições; sem transações, vê "Nenhuma movimentação até agora"                                                                            |
| Autenticação do Funcionário                 | Operador               | Faz login na aplicação de controle com ID e senha; não entra com ID inválido, senha incorreta ou operador inexistente                                                               |
| Configuração de Ponto de Acesso             | Operador               | Logo após o login, escolhe o restaurante e a catraca que vai operar; não inicia sem escolher uma catraca                                                                            |
| Validação de Entrada                        | Aplicação de controle  | Lê a identificação do aluno, verifica o saldo, libera a catraca e debita uma refeição; bloqueia aluno sem saldo ou inválido                                                         |
| Histórico Local da Catraca                  | Operador               | Vê apenas os acessos da catraca que está operando, o mais recente primeiro; sem acessos, vê mensagem de histórico vazio                                                             |
| Gestão de Restaurantes e Catracas           | Administrador          | Cadastra, edita e remove restaurantes e catracas; não aceita nome ou campus inválidos nem restaurante ou catraca já existente                                                       |
| Relatório Global de Acessos                 | Administrador          | Vê o histórico completo de acessos do campus, filtrável e agrupável por restaurante e por catraca; funcionário, estudante e não logado não acessam                                  |
| Cardápio da refeição atual                  | Estudante              | Vê o cardápio da refeição em andamento (padrão, ovolactovegetariana e vegetariana estrita); fora de refeição, vê o da próxima                                                       |
| Exportação em PDF do Histórico do Estudante | Estudante              | Exporta o extrato e histórico de refeições em PDF; sem dados, vê mensagem de que não há extrato                                                                                     |
| Exportação em PDF do Relatório de Operação  | Administrador          | Exporta o relatório global de operação para auditoria interna; sem dados, vê mensagem de que não há o que exportar                                                                  |
| Inscrição Única no FastPass                 | Estudante              | Se inscreve no sorteio gratuito escolhendo um único time-frame por refeição; não se inscreve duas vezes                                                                             |
| Notificação de Sorteio                      | Estudante              | É avisado se foi ou não sorteado 1h antes da abertura da refeição; quem não se inscreveu não recebe aviso                                                                           |
| Validação Rigorosa FastPass                 | Aplicação de controle  | Verifica se o estudante sorteado chegou dentro do time-frame; se sim, libera a catraca e debita o saldo; se não, bloqueia                                                           |
| Gestão de Turnos e Time-frames              | Administrador          | Define quantos time-frames quiser, para quais refeições quiser e com a duração que quiser, dentro do horário da refeição                                                            |
| Controle de escopo de página                | Dono do sistema        | Cada tipo de usuário só acessa as próprias páginas                                                                                                                                  |

### Responsáveis e pontos
| **Feature**             | **Responsável** | **Pontos propostos** |
| :---------------------- | :-------------- | :------------------: |
| access_control          | Luca            | 1                    |
| accesspoint_logout      | Anna Luiza      | 1                    |
| accesspoint_setup       | Anna Luiza      | 1                    |
| cardapio_public         | Gustavo         | 1                    |
| cardapio_widget         |                 | 1                    |
| fastpass_access_control |                 | 1                    |
| fastpass_enroll         |                 | 1                    |
| fastpass_notification   |                 | 1                    |
| fastpass_pass           |                 | 1                    |
| fastpass_quota          |                 | 1                    |
| fastpass_status         |                 | 1                    |
| history_global          | Luca            | 2                    |
| history_global_export   |                 | 3                    |
| history_student         | Evelyn Soares   | 2                    |
| history_student_export  | Evelyn Soares   | 3                    |
| history_turnstile       |                 | 2                    |
| login_admin             | Anna Luiza      | 1                    |
| login_operator          | Anna Luiza      | 1                    |
| login_student           | Anna Luiza      | 1                    |
| page_scopes             |                 | 0                    |
| restaurant_add          | José Antônio    | 1                    |
| restaurant_edit         | José Antônio    | 1                    |
| restaurant_removal      | José Antônio    | 1                    |
| shift_edit              | Gustavo         | 1                    |
| signup_student          | Luca            | 1                    |
| timeframe_add           |                 | 1                    |
| timeframe_removal       | Gustavo         | 1                    |
| timeframe_settings      | Gustavo         | 2                    |
| turnstile_add           | José Antônio    | 1                    |
| turnstile_edit          | José Antônio    | 1                    |
| turnstile_removal       | José Antônio    | 1                    |
| turnstile_mode          | José Antônio    | 1                    |
| wallet_add              | Evelyn Soares   | 1                    |

### Política de commits, branches e revisão
O roteiro sugere Conventional Commits, uma branch por sprint e revisão de cada PR por outro aluno. O que segue é o que já aparece no repositório; a política oficial do grupo é .
 
**Commits.** Padrão Conventional Commits: um tipo, dois-pontos e a descrição.
 
- Exemplos do próprio repositório: `refactor: Esqueleto do projeto`, `docs: README.md atualizado`.
- Tipos comuns: `feat`, `fix`, `docs`, `test`, `refactor`.

**Branches.** Cada nível entra no de cima por Pull Request.
 
1. Branch de trabalho, criada a partir da branch da sprint (no repositório: `skeletron`, `cucumbering`).
2. Branch da sprint: `sprint-1-1`.
3. Ao fim da sprint: tag de Release e PR da `sprint-1-1` para a `main` do repositório principal (neatzzy), com o título "Sprint 1" e nome e matrícula de todos no comentário.

**Revisão.** Todo PR para a branch da sprint é revisado por outro integrante do grupo antes do merge.

### Uso de IA
#### Sprint 1 - Parte 1
- **IA:** Claude (Anthropic) - Opus 5.5, GPT
- **Onde:** rascunho e revisão dos cenários BDD das issues,  corrigir a sintaxe, revisar a estrutura e traduzir para inglês; para estruturar o Wiki de acordo com os issues #1 a #21.
- **Estratégia:** As features eram escritas, a IA apontava inconsistências e o cenário era resolvido. Nenhum código foi gerado.
- **Prompt:** Geralmente era "revise esse cenário/feature e traduza pra inglês gramaticalmente correto". 

#### Sprint 1 - Parte 2
- **IA:** Claude (Anthropic) - Opus 5.5
- **Onde:** Como apoio na revisão do modelo entidade-relacionamento, gerando as tabelas em código Mermaid. 
- **Estratégia:** Após escrever no relatório como seriam todas as entidades, com seus respectivos atributos e cardinalidades, foi gerado o códido Mermaid somente das tabelas, que importamos pra o draw.io e fizemos as ligações já definidas previamente. E depois fomos ajustando manualmente de acordo com novas ideias e discussões do grupo
- **Prompt:** "a partir da entidade e atributos definidos, gere o código Mermaid pra tabela pra importar no draw.io"