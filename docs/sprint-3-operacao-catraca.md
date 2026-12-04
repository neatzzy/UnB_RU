# Sprint 3 — Refatoração da operação da catraca

## O que foi feito

O foco da sprint foi refatorar e documentar o código, seguindo o capítulo 9 do livro. Esta parte cobre a **operação da catraca**:

- validação de entrada no terminal (`ValidarEntrada`, `ValidacoesController`);
- início da operação em um ponto de acesso (`OperacoesController`);
- cadastro de pontos de acesso (`PontosAcessoController`, `PontoAcesso`);
- histórico local da catraca (`HistoricosLocaisController`);
- relatório de operação em HTML e PDF (`RelatoriosOperacaoController`, `RelatorioOperacao`, `GerarPdfRelatorioOperacao`);
- débito da refeição (`RegistrarConsumo`, `Consumo`) e registro do acesso (`Acesso`).

O comportamento do sistema não mudou. As mesmas mensagens, status HTTP, redirecionamentos e gravações no banco continuam valendo, e nenhuma feature do Cucumber foi alterada.

## O que foi refatorado

| Problema | Refatoração |
|---|---|
| `RegistrarConsumo.executar` fazia tudo em um método: validava valor, referência, perfil e isenção, tratava a passagem repetida e debitava. | Virou um objeto com etapas nomeadas: `converter_valor`, `validar_referencia!`, `validar_usuario!`, `consumo_repetido` e `debitar`. |
| `ValidarEntrada#executar` misturava a busca do estudante, as regras de bloqueio e o débito, com `return` dentro da transação. | Separado em `decidir`, `valor_para`, `impedimento` e `liberar`. A transação agora devolve o resultado do bloco, sem saída antecipada. |
| `ValidarEntrada#impedimento_fastpass` buscava o turno, a inscrição e calculava a faixa no mesmo método. | Extraídos `turno_fastpass` e `dentro_da_faixa?`. Saiu também um `if turno` que nunca fazia diferença. |
| As regras de saldo e de passagem repetida ficavam nos serviços, lendo campos dos models por fora. | Foram para os models donos dos dados: `User#saldo_suficiente?`, `User#debitar!` e `Consumo#corresponde_a?`. |
| `ValidacoesController` e `HistoricosLocaisController` tinham o mesmo `carregar_ponto`, mudando só o texto do alerta. | Concern `PontoEmOperacao`, com a macro `exigir_ponto_em_operacao "<ação>"`. |
| Os dois geradores de PDF configuravam a fonte DejaVu com código duplicado. | Módulo `FontePdf`, usado pelo relatório de operação e pelo extrato do estudante. |
| `RelatoriosOperacaoController#show` lia os filtros, montava o relatório e enviava o PDF no mesmo método. | Extraídos `carregar_relatorio`, `filtros` e `enviar_pdf`. |
| `HistoricosLocaisController#show` verificava a catraca e montava os totais juntos. | Extraídos `outra_catraca?` e `negar_outra_catraca`. |
| `GerarPdfRelatorioOperacao.tabela` montava cada linha dentro do laço. | Extraído `linha`. |
| `ValidacoesController` repetia a consulta dos últimos acessos em `show` e `create`. | Extraído `ultimos_acessos`, com a constante `LIMITE_RECENTES`. |

Também foi corrigido um problema nos testes: um `travel_to` feito em um cenário do Cucumber continuava valendo nos cenários seguintes. Agora há um `travel_back` após cada cenário, em `features/support/tempo.rb`.

## Antes e depois

### Complexidade por método

Limites da sprint: **complexidade ciclomática (CC) < 10** e **ABC < 20**. Métodos que foram divididos aparecem com o maior valor entre os métodos resultantes.

| Método original | CC antes | CC depois | ABC antes | ABC depois | Flog antes | Flog depois |
|---|---:|---:|---:|---:|---:|---:|
| `RegistrarConsumo.executar` | **11** ❌ | 4 | **31,70** ❌ | 11,09 | 46,1 | 12,8 |
| `ValidarEntrada#executar` | 8 | 5 | **27,50** ❌ | 8,31 | 36,2 | 9,9 |
| `ValidarEntrada#impedimento_fastpass` | 8 | 6 | **21,21** ❌ | 9,06 | 24,9 | 11,6 |
| `RelatoriosOperacaoController#show` | 4 | 3 | 18,63 ⚠️ | 10,05 | 25,9 | 12,5 |
| `HistoricosLocaisController#show` | 5 | 4 | 14,25 | 8,19 | 20,3 | 10,8 |
| `GerarPdfRelatorioOperacao.tabela` | 2 | 2 | 16,06 | 10,00 | 24,3 | 12,4 |
| `ValidacoesController#create` | 2 | 2 | 9,27 | 6,40 | 11,5 | 7,2 |
| `GerarPdfDoExtrato.executar` (só a fonte) | 6 | 6 | 57,85 | 49,99 | 72,3 | 61,8 |

❌ acima do limite · ⚠️ próximo do limite (o enunciado pede atenção também a esses)

O `GerarPdfDoExtrato` é da frente de saldo. Aqui ele só passou a usar o `FontePdf`, e continua acima do limite de ABC.

### Resumo dos arquivos da catraca

| Métrica | Antes | Depois |
|---|---:|---:|
| Métodos com CC ≥ 10 | 1 | **0** |
| Métodos com ABC ≥ 20 | 3 | **0** |
| Maior CC | 11 | **6** |
| Maior ABC | 31,70 | **15,00** |
| Maior Flog | 46,1 | **17,5** |
| Métodos documentados com RDoc | 0 de 41 (0%) | **62 de 62 (100%)** |

### Cobertura do RSpec

| Arquivo | Antes | Depois |
|---|---:|---:|
| `app/services/validar_entrada.rb` | 95,7% | **100%** |
| `app/services/registrar_consumo.rb` | 64,0% | **100%** |
| `app/controllers/validacoes_controller.rb` | 86,7% | **100%** |
| `app/controllers/operacoes_controller.rb` | 77,8% | **100%** |
| `app/controllers/pontos_acesso_controller.rb` | 0% (nunca carregado) | **100%** |
| `app/controllers/historicos_locais_controller.rb` | 0% (nunca carregado) | **100%** |
| `app/controllers/relatorios_operacao_controller.rb` | 0% (nunca carregado) | **100%** |
| `app/controllers/concerns/ponto_em_operacao.rb` | — (novo) | **100%** |
| `app/models/acesso.rb` | 88,2% | **100%** |
| `app/models/ponto_acesso.rb` | 91,7% | **100%** |
| `app/models/consumo.rb` | 100% | **100%** |
| `app/services/relatorio_operacao.rb` | 0% (nunca carregado) | **100%** |
| `app/services/gerar_pdf_relatorio_operacao.rb` | 0% (nunca carregado) | **100%** |
| `app/services/fonte_pdf.rb` | — (novo) | **100%** |
| **Aplicação (controllers, models e services)** | 79,3%¹ | **94,3%** |

¹ Antes, o SimpleCov só listava os arquivos carregados pelos testes. Cinco arquivos da catraca (e o `CatracasController`) não apareciam no relatório, então esse valor estava inflado. O `spec/spec_helper.rb` agora usa `track_files`, então um arquivo sem teste aparece com 0% em vez de sumir.

### Testes

| Suíte | Antes | Depois |
|---|---:|---:|
| RSpec | 116 exemplos, 0 falhas | **172 exemplos, 0 falhas** |
| Cucumber | 160 cenários, 1094 passos | **160 cenários, 1094 passos** |

As features do Cucumber já definidas não foram alteradas. Elas passam igual antes e depois da refatoração, o que confirma que o comportamento se manteve.

## Happy path e sad path

Cada spec novo da catraca separa os casos em `happy path` e `sad path`.

| Spec | Happy path | Sad path |
|---|---|---|
| `spec/services/registrar_consumo_spec.rb` | debita o saldo; devolve o mesmo consumo quando a referência se repete; aceita consumo zero de isento | valor inválido; referência vazia; usuário que não é estudante; isento cobrado; referência usada com outros dados; saldo insuficiente |
| `spec/services/validar_entrada_bloqueios_spec.rb` | matrícula digitada com espaços; nova entrada em outra refeição do dia | ponto inativo; matrícula inexistente; segunda entrada no mesmo turno; FastPass sem sorteio concluído |
| `spec/requests/operacao_catraca_spec.rb` | inicia a operação; abre o terminal; libera com saldo (200); abre o histórico | ponto inativo; sem login; matrícula inexistente (422); sem ponto selecionado; histórico de outra catraca (403) |
| `spec/requests/pontos_acesso_spec.rb` | lista, cadastra, edita e atualiza pontos | identificador vazio; status inválido; funcionário comum sem permissão |
| `spec/requests/relatorio_operacao_spec.rb` | relatório em HTML; PDF com resumo e registros | período sem operação; data inválida; funcionário comum sem permissão |
| `spec/requests/ponto_em_operacao_spec.rb` | abre terminal e histórico com ponto selecionado | sem ponto selecionado; sem login de funcionário |
| `spec/models/acesso_e_ponto_acesso_spec.rb` | autoriza entrada; filtros por data, turno e campus; resumo do relatório | restaurante ou ponto inativo; campus desconhecido; dados de acesso inválidos; turno desconhecido; período vazio |
| `spec/models/consumo_spec.rb` | consumo corresponde aos mesmos dados | restaurante, valor ou estudante diferentes |
| `spec/models/user_spec.rb` (bloco "saldo") | saldo suficiente; débito persistido | saldo insuficiente; débito que deixaria o saldo negativo |

## Documentação com RDoc

Todo método dos arquivos da catraca tem um comentário RDoc com:

- uma breve descrição do que faz;
- os argumentos que recebe;
- o valor de retorno e suas possibilidades;
- os efeitos colaterais (redirecionamentos, gravações no banco, exceções).

Exemplo:

```ruby
# Registra uma entrada liberada e debita a refeição.
#
# Argumentos: +estudante+ (User) e +valor+ (BigDecimal) a debitar.
# Retorno: o +Acesso+ liberado.
# Efeitos: grava acesso e consumo e reduz o saldo; se o consumo falhar, a
# exceção desfaz a transação inteira.
def liberar(estudante, valor)
```

## Ferramentas

| Ferramenta | Uso | Observação |
|---|---|---|
| **RubyCritic** | ABC e Flog por método | — |
| **RuboCop** | `Metrics/CyclomaticComplexity` e `Metrics/AbcSize` | complexidade ciclomática: um ponto por método, mais um para cada desvio (`if`, `unless`, `&&`, `||`, `case`, `rescue` etc.) |
| **SimpleCov** | cobertura do RSpec | com `track_files` |
| **RDoc** | documentação | — |

## Como rodar

```bash
bundle install
RAILS_ENV=test bin/rails db:schema:load
```

Use `db:schema:load` para o banco de teste. No Rails 8, o `db:prepare` roda o `db/seeds.rb` ao criar um banco novo. Se o seed cadastrar restaurantes, os specs que criam os mesmos restaurantes falham por nome duplicado.

Testes e cobertura (relatório em `coverage/index.html`):

```bash
bundle exec rspec
bundle exec cucumber --publish-quiet
```

Complexidade e ABC:

```bash
bundle exec rubycritic app --no-browser
```

O `.rubocop.yml` do projeto usa `CyclomaticComplexity` com `Max: 19`, que não reflete o limite da sprint. Para medir com os limites da sprint, crie `tmp/metricas.yml`:

```yaml
inherit_from: ../.rubocop.yml
Metrics/CyclomaticComplexity: { Enabled: true, Max: 9 }
Metrics/AbcSize: { Enabled: true, Max: 19 }
```

e rode:

```bash
bundle exec rubocop app --only Metrics/CyclomaticComplexity,Metrics/AbcSize -c tmp/metricas.yml
```

Documentação (gera a pasta `doc/`):

```bash
bundle exec rdoc app
```

## Uso de IA

Utilizei o Claude (Claude Code) para medir as métricas antes e depois, comparar duas versões da refatoração e combinar o melhor de cada uma, escrever specs de happy path e sad path e revisar a documentação RDoc.

O resultado foi conferido no RubyMine, rodando o RSpec, o Cucumber, o RubyCritic e o RuboCop.
