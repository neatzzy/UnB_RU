# Sprint 3 — Refatoração do saldo do estudante

## O que foi feito

Esta parte cobre os serviços do estudante:

- recarga por PIX e cartão;
- confirmação do PIX;
- validação dos dados do cartão;
- extrato e histórico de refeições;
- exportação do extrato em PDF;
- verificação e cancelamento de PIX vencidos.

As regras foram mantidas: recarga positiva, saldo máximo de R$500,
bloqueio para isentos, PIX com prazo de dez minutos e confirmação
sem crédito duplicado.

Os pagamentos continuam sendo de demonstração. Não há cobrança real
nem consulta ao limite bancário. Os dados do cartão são validados
em memória, sem gravação no banco.

As alterações dos colegas nos arquivos compartilhados foram
preservadas, incluindo `RegistrarConsumo` e `FontePdf`.

## O que foi refatorado

| Problema | Refatoração |
|---|---|
| `SolicitarRecarga.executar` reunia validações, limite, criação do PIX e crédito do cartão. | Separação das validações, da preparação dos dados e da criação da recarga. |
| `ConfirmarRecargaPix.executar` verificava o pagamento, o vencimento e o saldo, além de confirmar ou cancelar. | Separação do processamento, das validações, do cancelamento e da confirmação. |
| Os validadores de número e CPF misturavam formato, cálculo e mensagem de erro. | Extração dos métodos de formato, cálculo de Luhn e dígitos verificadores do CPF. |
| `RecargasController#create` selecionava os campos, chamava o serviço e escolhia a mensagem. | Extração de `parametros_recarga`, `parametros_cartao` e `mensagem_da_recarga`. |
| `ExtratosController#show` verificava a matrícula, consultava os registros e enviava o PDF. | Extração de `outra_matricula?`, `recusar_outra_matricula` e `enviar_pdf`. |
| `GerarPdfDoExtrato.executar` montava todo o documento e repetia a estrutura das seções. | Separação de cabeçalho, identificação, seções, linhas e numeração. Uso de um método comum para escrever as seções. |

A alteração do saldo e a gravação da recarga continuam na mesma
transação, com bloqueio do usuário.

No PIX vencido, o cancelamento é salvo antes de lançar a mensagem
de recusa fora da transação. Isso evita desfazer o cancelamento.

## Antes e depois

### ABC por método

O código anterior foi consultado no commit `a0e68fa`, base da branch.
A versão atual foi analisada com o mesmo calculador de ABC do RuboCop.

A tabela mostra o maior ABC por método de cada arquivo, incluindo
métodos privados e os métodos extraídos durante a refatoração.

| Arquivo | ABC antes | ABC depois |
|---|---:|---:|
| `AreaEstudanteController` | 4,47 | 4,47 |
| `RecargasController` | 22,05 | 14,59 |
| `ExtratosController` | 20,78 | 11,58 |
| `DadosDoCartao` | 29,27 | 11,87 |
| `Recarga` | 5,83 | 5,83 |
| `Consumo` | 6,40 | 6,40 |
| `SolicitarRecarga` | 49,86 | 13,49 |
| `ConfirmarRecargaPix` | 31,84 | 8,25 |
| `RegistrarConsumo` | 11,09 | 11,09 |
| `CancelarPixExpirados` | 5,00 | 5,00 |
| `ValorDaRecarga` | 15,94 | 15,94 |
| `ExtratoDoEstudante` | 7,62 | 7,62 |
| `GerarPdfDoExtrato` | 49,99 | 10,00 |
| `CancelarPixExpiradosJob` | 1,00 | 1,00 |

Os seis arquivos com métodos que atingiam ou ultrapassavam 20 foram
refatorados. Todos os métodos medidos ficaram abaixo do limite.

Os arquivos que já atendiam ao limite foram mantidos. Alguns
receberam somente documentação.

### Resumo

| Verificação | Antes | Depois |
|---|---:|---:|
| Arquivos com métodos de ABC ≥ 20 | 6 | 0 |
| Maior ABC do escopo | 49,99 | 15,94 |
| Testes RSpec passando | 172 | 177 |
| Cobertura do RecargasController antes e depois dos testes adicionais | 80,56% | 100% |

### Cobertura do RSpec

A medição por arquivo foi feita com a suíte RSpec completa.

| Controller/model | Cobertura final de linhas |
|---|---:|
| `AreaEstudanteController` | 100% |
| `RecargasController` | 100% |
| `ExtratosController` | 100% |
| `DadosDoCartao` | 100% |
| `Recarga` | 100% |
| `Consumo` | 100% |
| `User`, compartilhado com outras partes | 100% |

A cobertura geral terminou em 95,47% das linhas e 82,62% das
ramificações.

No SimpleCov, foi removida a chamada descontinuada `track_files`,
que repetia a configuração de `cover`. A pasta `jobs` também foi
incluída na medição.

A cobertura geral inicial era 94,27%. Como a configuração e a
quantidade de linhas mudaram, esse percentual não foi usado como
comparação direta de melhora.

### Testes

| Suíte | Resultado final |
|---|---|
| RSpec completo | 177 testes, nenhuma falha |
| Cucumber completo | 160 cenários e 1.108 passos, todos passaram |
| Cucumber da parte 2 | 30 cenários: 20 de recarga, 3 de extrato e 7 de PDF |

## Happy path e sad path

| Funcionalidade | Happy path | Sad path |
|---|---|---|
| Recarga | PIX confirmado; cartão em demonstração; saldo final exatamente em R$500 | valor inválido; cartão inválido ou incompleto; falta de autenticação; estudante isento; PIX vencido |
| Extrato | registros ordenados; consulta sem movimentações com mensagens de lista vazia | consulta sem autenticação |
| PDF | exportação dos registros do estudante; somente recargas; somente refeições | ausência total de registros; falta de autenticação; tentativa de exportar dados de outro estudante |

Chegar exatamente a R$500 é um caminho feliz porque a recarga é
permitida. Uma recarga que ultrapassa esse saldo é recusada.

Foram acrescentados cinco testes HTTP em
`spec/requests/recargas_fluxos_spec.rb`:

- abertura do formulário com cancelamento de PIX vencido;
- consulta da própria recarga após o vencimento;
- confirmação do PIX sem repetir o crédito;
- recusa da confirmação vencida com mensagem de erro;
- aprovação de cartão em demonstração com mensagem de sucesso.

### Ajustes nos BDDs

O enunciado original pede preservar as features. Os ajustes abaixo
seguiram a orientação posterior da professora para esclarecer
os cenários:

- inclusão das tags `@feliz` e `@triste`;
- classificação da recarga que chega a R$500 como caminho feliz;
- remoção da afirmação de consulta ao limite bancário;
- uso de número preenchido, mas inválido, no cenário de cartão;
- troca de “cadastro do cartão” por “solicitação de recarga”;
- verificação de manutenção do saldo nas recusas e no PIX pendente;
- descrição explícita da chegada do relógio ao vencimento;
- ajuste dos passos e remoção da preparação duplicada do cartão.

Nos arquivos de extrato e PDF, foram acrescentadas somente as tags.
As alterações das features estão registradas no diff.

## RubyCritic

O RubyCritic foi executado nos 14 arquivos do escopo.

| Resultado | Valor |
|---|---:|
| Nota geral | 90,77 |
| Arquivos com A | 9 |
| Arquivos com B | 4 |
| Arquivos com C | 1 |
| Arquivos com D ou F | 0 |

A nota e a complexidade agregada do RubyCritic não são o ABC por
método. O ABC foi medido separadamente.

`DadosDoCartao` recebeu classificação C, com nove apontamentos e
nenhuma duplicação detectada.

| Apontamento | Análise |
|---|---|
| Cinco `Attribute` | Os campos foram mantidos para receber os dados no objeto ActiveModel, sem persistência no banco. |
| Três `UtilityFunction` | Os cálculos foram mantidos como métodos privados junto das validações que os utilizam. |
| Um `TooManyStatements` | O cálculo de Luhn foi mantido com aproximadamente seis instruções, separado da validação do formato. |

As regras da ferramenta não foram desativadas.
O maior ABC por método desse arquivo foi 11,87.

## Documentação com RDoc

Os comentários dos métodos descrevem:

- o que o método faz;
- os argumentos recebidos;
- o retorno;
- os efeitos, como alterações no banco, redirecionamentos ou tarefas agendadas.

O RDoc foi executado com `--all`, incluindo métodos privados.

| Verificação | Resultado |
|---|---:|
| Arquivos analisados | 14 |
| Métodos | 82 |
| Métodos sem documentação | 0 |
| Elementos documentáveis | 115 |
| Elementos sem documentação | 0 |

O resultado indica a presença de comentários nos elementos analisados.
O conteúdo também foi revisado nos arquivos alterados.

## Ferramentas

| Ferramenta | Uso |
|---|---|
| RubyCritic | Análise de complexidade, duplicação e code smells. |
| RuboCop | Verificação de estilo e cálculo do ABC pelos scripts. |
| SimpleCov | Cobertura de linhas e ramificações do RSpec. |
| RDoc | Geração da documentação do código. |
| RSpec | Testes de serviços, models e requisições. |
| Cucumber | Execução dos cenários de comportamento. |

Outras verificações:

- RuboCop: 142 arquivos, nenhum apontamento.
- Zeitwerk: passou.
- `git diff --check`: passou na verificação realizada.

Os avisos de `unprocessable_entity` nos testes existentes não
impediram a execução.

## Como rodar

Com as dependências instaladas e o banco de teste preparado:

```bash
bundle exec rspec
bundle exec cucumber --publish-quiet --format progress
bundle exec ruby script/medir_abc_saldo.rb
bundle exec ruby script/comparar_abc_saldo.rb
bundle exec rubocop
bin/rails zeitwerk:check
git diff --check
```

Para gerar RubyCritic e RDoc no mesmo escopo, no Bash:

```bash
arquivos_saldo=(
  app/controllers/{area_estudante,recargas,extratos}_controller.rb
  app/models/{dados_do_cartao,recarga,consumo}.rb
  app/services/{solicitar_recarga,confirmar_recarga_pix,registrar_consumo,cancelar_pix_expirados,valor_da_recarga,extrato_do_estudante,gerar_pdf_do_extrato}.rb
  app/jobs/cancelar_pix_expirados_job.rb
)

bundle exec rubycritic --no-browser --path tmp/rubycritic-saldo "${arquivos_saldo[@]}"
bundle exec rdoc --all --op tmp/rdoc-saldo "${arquivos_saldo[@]}"
```

Relatórios gerados:

- cobertura: `coverage/index.html`;
- RubyCritic: `tmp/rubycritic-saldo/overview.html`;
- RDoc: `tmp/rdoc-saldo/index.html`.

As pastas `tmp` e `coverage` normalmente não são versionadas.
Os relatórios precisam ser gerados novamente em outro ambiente.

As medições de ABC foram copiadas para:

- `docs/sprint-3-saldo-evidencias/abc-saldo.json`;
- `docs/sprint-3-saldo-evidencias/comparacao-abc-saldo.json`.

## Uso de IA

Foi utilizado ChatGPT/Codex como apoio na
refatoração, comentários, testes e interpretação das métricas.

As alterações foram aplicadas por etapas e verificadas no ambiente
local com RSpec, Cucumber, RubyCritic, RuboCop, SimpleCov e RDoc.