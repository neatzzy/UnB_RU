# UnB RU

Sistema do Restaurante Universitário da UnB. Projeto do Grupo 7 de Engenharia de Software (2026/2).

## Funcionalidades

- **Estudante:** cadastro, login, saldo, recarga por PIX ou cartão, extrato e exportação do extrato em PDF.
- **Operador:** login, escolha da catraca em que vai operar e desconexão.
- **Admin:** login e gestão de restaurantes e catracas.
- **Catraca:** libera a entrada do estudante pela matrícula e desconta uma refeição do saldo.
- **Cardápio:** página pública com o cardápio de cada dia da semana.
- **Página inicial:** cardápio da próxima refeição e entrada para estudante, operador e admin.

## Como rodar

Precisa de Ruby 3.4.10, Bundler e SQLite 3.

```bash
bundle install
bin/rails db:prepare
bin/rails server
```

O app abre em http://localhost:3000. Para usar outra porta: `bin/rails server -p 3000`.

## Como usar

Operador e admin não se cadastram pela tela. As contas são criadas pelo terminal, com matrícula de 7 dígitos
e senha de 8 caracteres ou mais:

```bash
bin/rails runner 'Account.create!(user: "1000000", password: "senha123", name: "Admin", role: "admin")'
bin/rails runner 'Account.create!(user: "2000000", password: "senha123", name: "Operador", role: "operator")'
```

A página inicial mostra o cardápio da próxima refeição e a entrada de cada perfil. Vale seguir esta ordem,
porque o operador só escolhe catracas que o admin já criou:

1. **Admin:** clique em "Entrar como administrador" (ou abra `/admin/login`). Em Gestão de Restaurantes,
   cadastre uma unidade e depois uma catraca com operação **Ativa**.
2. **Operador:** clique em "Entrar como operador" (ou abra `/operator/login`), escolha o restaurante e a
   catraca e confirme. O Terminal de Validação mostra a catraca escolhida e o botão para desconectar.
3. **Estudante:** abra a página inicial e clique em "Cadastre-se". A matrícula tem 9 dígitos: ano (00 a 26),
   semestre (10 ou 20) e mais 5 números, como `241012345`. Depois do cadastro dá para recarregar, ver o
   extrato e exportar o PDF. No cartão, qualquer número de 16 dígitos, validade futura e CVV de 3 dígitos
   passam.
4. **Catraca:** é a máquina física, então não tem tela no sistema. Para simular o estudante passando, rode no
   terminal com a matrícula dele:

   ```bash
   curl -X POST localhost:3000/access_control/check -d registration=241012345
   ```

   Se tiver saldo, aparece "Acesso Liberado" e a refeição (R$ 4,50) sai do saldo e entra no extrato.
   Pode-se também enviar uma matrícula pela tela do operador, no Terminal de Acesso. As devidas verificações
   (matrícula correta, saldo, etc.) são realizadas.

Os logins de estudante, operador e admin são independentes, então dá para estar com os três abertos no mesmo
navegador.

## Testes

```bash
bin/rails db:test:prepare
bundle exec rspec
bundle exec cucumber --no-strict
bin/rubocop
```

Os mesmos comandos rodam no CI em todo pull request.

## Métricas

```bash
bundle exec rubycritic app lib --no-browser
```

O relatório fica em `tmp/rubycritic/overview.html`. A nota de complexidade de cada método (flog) deve ficar
abaixo de 20. Para ver, use no terminal: `bundle exec rubycritic app lib --no-browser --format console`.

A cobertura dos testes sai junto com o `bundle exec rspec`: o relatório fica em `coverage/index.html`, e
cada controller e model deve ficar acima de 90%.

## Documentação

Features, responsáveis e regras de negócio na [wiki](https://github.com/dede6giu/UnB_RU/wiki). Uma cópia das páginas
fica na pasta `wiki/`.

Para obter a documentação do código (gerada via `rdoc`), vá para o diretório `doc/` ou atualize-a executando o seguinte comando:

```bash
bundle exec rdoc app/
```

Indenpendente do método de escolha, ela estará disponível em `doc/index.html`, basta utilizar algum navegador de 
internet para acessar a documentação.
