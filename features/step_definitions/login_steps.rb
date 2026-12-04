Dado(/^(?:que )?(?:eu )?sou um admin$/) do
  @password = 'senha123'
  conta = Account.create!(user: '1000000', password: @password, name: 'Admin', role: 'admin')

  visit new_admin_session_path
  fill_in 'admin-user', with: conta.user
  fill_in 'admin-pass', with: @password
  click_button 'Entrar'
  expect(page).to have_content('Sucesso na autenticação.')
end

Dado(/^(?:que )?existem admins$/) do
  @password = 'senha123'
  @conta = {
    user: '1000000',
    password: @password,
    name: 'algum',
    role: 'admin'
  }
  Account.create!(@conta)
end

Dado(/^(?:que )?(?:eu )?conheço um admin$/) do
  @conta = Account.find_by(role: 'admin')
end

Quando(/^(?:eu )?preencho "(.+)" com os dados que conheço$/) do |string|
  valor = string =~ /[-_]user$/ ? @conta[:user] : @password
  fill_in string, with: valor
end

Então(/^(?:eu )?devo estar autenticad[oa]$/) do
  expect(page).to have_content('Sucesso na autenticação.')
end

Então(/^(?:eu )?devo estar cadastrad[oa]$/) do
  sleep(1)
  expect(page).to have_content('Sucesso no cadastro.')
end

Dado(/^(?:que )?(?:eu )?conheço todos os admins$/) do
  @admins = Account.where(role: 'admin')
end

# Matrícula com formato válido que não pertence a nenhuma conta criada nos steps acima.
Quando(/^(?:eu )?preencho "(.+)" com dados desconhecidos$/) do |string|
  matricula = string.start_with?('student-') ? '232054321' : '7654321'
  valor = string.end_with?('-user') ? matricula : 'errada99'
  fill_in string, with: valor
end

Dado(/^(?:que )?existem operadores$/) do
  @password = 'senha123'
  @conta = {
    user: '2000000',
    password: @password,
    name: 'algum',
    role: 'operator'
  }
  Account.create!(@conta)
end

Dado(/^(?:que )?(?:eu )?conheço um operador$/) do
  @conta = Account.find_by(role: 'operator')
end

Dado(/^(?:que )?(?:eu )?conheço todos os operadores$/) do
  @operators = Account.where(role: 'operator')
end

Dado(/^(?:que )?existem estudantes$/) do
  @password = 'senha123'
  @conta = {
    user: '232012345',
    password: @password,
    name: 'algum',
    role: 'student'
  }
  @balance = 1550
  Account.create!(@conta)
  Account.find(@conta[:user]).student.update!(balance_cents: @balance)
end

Dado(/^(?:que )?(?:eu )?conheço um estudante$/) do
  @conta = Account.where(role: 'student').first
end

Então(/^(?:eu )?devo ver meu saldo$/) do
  expect(page).to have_content("Saldo: R$ 15,50")
end

Dado(/^(?:que )?(?:eu )?conheço todos os estudantes$/) do
  @students = Account.where(role: 'student')
end

Então(/^(?:eu )?devo estar sem saldo$/) do
  expect(page).to have_content("Saldo: R$ 0,00")
end
