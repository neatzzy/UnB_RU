def criar_funcionario(nome, siape, senha, sigaa = nil)
  User.find_or_create_by!(siape: siape) do |user|
    user.nome = nome
    user.sigaa = sigaa
    user.role = "funcionario"
    user.password = senha
  end
end

def enviar_login(identificador, senha)
  visit login_funcionario_path
  fill_in "Matrícula SIAPE ou usuário SIGAA", with: identificador
  fill_in "Senha de Acesso", with: senha
  click_button "Entrar"
end

Dado("que a funcionária {string} está cadastrada no sistema") do |nome|
  criar_funcionario(nome, "123456-7", "Teste@1234", "aline.ru")
end

Dado("que cadastrei um funcionário com a matrícula SIAPE {string}") do |siape|
  criar_funcionario("Aline", siape, "Teste@1234", "aline.ru")
end

Quando("preencho os campos com a Matrícula SIAPE {string} e a Senha de Acesso {string}") do |siape, senha|
  enviar_login(siape, senha)
end

Então("a conta da matrícula {string} deve entrar na área do funcionário") do |siape|
  expect(page).to have_current_path(area_funcionario_path)
  expect(page).to have_content(User.find_by!(siape: siape).nome)
end

Dado("que estou autenticado no sistema do RU") do
  enviar_login("123456-7", "Teste@1234")
  expect(page).to have_current_path(area_funcionario_path)
end

Quando("solicito o encerramento da sessão") do
  click_button "Encerrar sessão"
end

Então("minha sessão deve ser encerrada") do
  expect(page).to have_current_path(login_funcionario_path)
end

Então("não devo mais acessar funcionalidades protegidas sem realizar novo login") do
  visit area_funcionario_path
  expect(page).to have_current_path(login_funcionario_path)
end

Dado("que a funcionária {string} possui o usuário SIGAA {string} e a senha {string}") do |nome, sigaa, senha|
  funcionario = User.find_by!(nome: nome)
  funcionario.update!(sigaa: sigaa, password: senha)
end

Quando("informo o usuário SIGAA {string} e a senha {string}") do |sigaa, senha|
  enviar_login(sigaa, senha)
end

Então("a sessão da funcionária {string} deve ser autenticada") do |nome|
  expect(page).to have_current_path(area_funcionario_path)
  expect(page).to have_content(nome)
end

Então("devo poder acessar as funcionalidades protegidas") do
  visit area_funcionario_path
  expect(page).to have_current_path(area_funcionario_path)
end

Dado("que não estou autenticado no sistema do RU") do
  visit login_funcionario_path
end

Quando("tento acessar uma funcionalidade protegida") do
  visit area_funcionario_path
end

Então("o acesso deve ser negado") do
  if defined?(@acesso_operacional) && @acesso_operacional
    expect(@acesso_operacional).not_to be_liberado
  else
    expect(page).to have_current_path(login_funcionario_path)
  end
end

Dado("que não existe funcionário com a matrícula SIAPE {string}") do |siape|
  expect(User.exists?(siape: siape)).to be(false)
end

Quando("informo a matrícula SIAPE {string} e a senha {string}") do |siape, senha|
  enviar_login(siape, senha)
end

Então("o login deve ser recusado") do
  expect(page).to have_current_path(login_funcionario_path)
  expect(page).to have_content("Não foi possível entrar. Confira sua matrícula SIAPE ou usuário SIGAA e sua senha.")
end

Então("não devo acessar funcionalidades protegidas") do
  visit area_funcionario_path
  expect(page).to have_current_path(login_funcionario_path)
end

Dado("que {string} está cadastrada com a matrícula SIAPE {string} e senha {string}") do |nome, siape, senha|
  criar_funcionario(nome, siape, senha)
end

Dado("que {string} está cadastrado com a matrícula SIAPE {string} e senha {string}") do |nome, siape, senha|
  criar_funcionario(nome, siape, senha)
end

Então("não devo acessar a conta de {string}") do |nome|
  visit area_funcionario_path
  expect(page).to have_current_path(login_funcionario_path)
  expect(page).not_to have_content("Olá, #{nome}")
end

Dado("que há um funcionário cadastrado com a matrícula {string} e a senha {string}") do |siape, senha|
  criar_funcionario("Aline", siape, senha)
end

Então("devo ver uma mensagem genérica de credenciais inválidas") do
  expect(page).to have_content("Não foi possível entrar. Confira sua matrícula SIAPE ou usuário SIGAA e sua senha.")
  expect(page).not_to have_content("Não há nenhuma conta com esses dados registrados no sistema")
end

Dado("que existe uma conta estudantil para tentar o login de funcionário") do
  User.create!(nome: "Estudante", matricula: "241020803", role: "estudante",
    password: "Teste@1234", password_confirmation: "Teste@1234")
end

Quando("preencho os campos de login com a matrícula estudantil e com a senha de acesso") do
  enviar_login("241020803", "Teste@1234")
end


Então("devo ver que o acesso do estudante à área do funcionário é proibido") do
  expect(page).to have_content("acesso de autenticação de funcionário para aluno é proibido")
end

Dado("que estou na tela de login do sistema do RU") do
  visit login_funcionario_path
end

Quando(/^preencho a matrícula SIAPE\/SIGAA com "([^"]*)" e a senha de acesso com "([^"]*)"$/) do |identificador, senha|
  fill_in "Matrícula SIAPE ou usuário SIGAA", with: identificador
  fill_in "Senha de Acesso", with: senha
end

Quando("solicito a autenticação") do
  click_button "Entrar"
end

Então("o sistema deve impedir o login") do
  expect(page).to have_current_path(login_funcionario_path)
end

Então("deve informar que os campos obrigatórios precisam ser preenchidos") do
  expect(page).to have_content("são obrigatórias")
end

Dado("que estou autenticado como funcionário comum") do
  @funcionario_comum = User.create!(
    nome: "Aline", role: "funcionario", siape: "123456-7", password: "Teste@1234"
  )
  visit login_funcionario_path
  fill_in "Matrícula SIAPE ou usuário SIGAA", with: @funcionario_comum.siape
  fill_in "Senha de Acesso", with: "Teste@1234"
  click_button "Entrar"
  expect(page).to have_current_path(area_funcionario_path)
end

Quando("tento abrir a gestão de restaurantes") do
  visit restaurantes_path
end

Então("devo ser enviado ao login de administrador") do
  expect(page).to have_current_path(login_funcionario_path)
  expect(page).to have_content("Faça login como administrador para continuar.")
end

Então("minha sessão de funcionário deve continuar ativa") do
  expect(page.driver.request.session[:user_id]).to eq(@funcionario_comum.id)
  visit area_funcionario_path
  expect(page).to have_content(@funcionario_comum.nome)
end

Dado("que existe uma conta de administrador para o RU") do
  @administrador_ru = User.create!(
    nome: "Admin do RU", role: "administrador", siape: "654321-0", password: "Teste@1234"
  )
end

Quando("entro pelo formulário de funcionário com essa conta") do
  visit login_funcionario_path
  fill_in "Matrícula SIAPE ou usuário SIGAA", with: @administrador_ru.siape
  fill_in "Senha de Acesso", with: "Teste@1234"
  click_button "Entrar"
  expect(page).to have_current_path(area_funcionario_path)
end

Quando("abro a gestão de restaurantes") do
  visit restaurantes_path
end

Então("devo acessar a gestão como administrador") do
  expect(page).to have_current_path(restaurantes_path)
  expect(page.driver.request.session[:user_id]).to eq(@administrador_ru.id)
  expect(page).to have_content("Restaurantes")
end

Dado("que duas contas antigas compartilham o identificador {string}") do |identificador|
  User.create!(nome: "Aline", role: "funcionario", siape: identificador, password: "Teste@1234")
  outra_conta = User.create!(
    nome: "Bruno", role: "funcionario", sigaa: "bruno.ru", password: "Outra@1234"
  )
  # Simula um registro legado, anterior à validação contra identificadores duplicados.
  outra_conta.update_column(:sigaa, identificador)
end

Quando("tento entrar como funcionário com o identificador {string} e senha {string}") do |identificador, senha|
  visit login_funcionario_path
  fill_in "Matrícula SIAPE ou usuário SIGAA", with: identificador
  fill_in "Senha de Acesso", with: senha
  click_button "Entrar"
end

Então("o login de funcionário deve ser recusado sem criar sessão") do
  expect(page).to have_current_path(login_funcionario_path)
  expect(page).to have_content("Não foi possível entrar. Confira sua matrícula SIAPE ou usuário SIGAA e sua senha.")
  expect(page.driver.request.session[:user_id]).to be_nil
end
