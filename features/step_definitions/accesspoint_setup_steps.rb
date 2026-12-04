Dado(/(?:que )?existem restaurantes com catracas/) do
  restaurante = Restaurant.create!(name: "RU", campus: "Darcy Ribeiro")

  restaurante.turnstiles.create!(name: "T1", operation: "Ativa")
  restaurante.turnstiles.create!(name: "T2", operation: "Inativa")
  restaurante.turnstiles.create!(name: "T3", operation: "Operando")
end

Dado(/(?:que )?(?:eu )?sou uma? operadora?/) do
  @password = 'senha123'
  @conta = {
    user: '2000000',
    password: @password,
    name: 'algum',
    role: 'operator'
  }
  Account.create!(@conta)
  expect(path_to('Autenticação do Operador')).to eq(new_operator_session_path)
  visit new_operator_session_path
  fill_in 'operator-user', with: @conta[:user]
  fill_in 'operator-pass', with: @conta[:password]
  click_button 'Entrar'
  expect(page).to have_content('Sucesso na autenticação.')
end

Dado('que conheço uma catraca ativa') do
  @turnstiles = Turnstile.find_by(operation: 'Ativa')
end

Quando('eu escolho a catraca que conheço') do
  choose(@turnstiles.name)
end

Então('devo ver a minha catraca') do
  expect(page).to have_content(@turnstiles.name)
end

Dado('que conheço uma catraca inativa') do
  @turnstiles = Turnstile.find_by(operation: 'Inativa')
end

Dado('que conheço uma catraca operando') do
  @turnstiles = Turnstile.find_by(operation: 'Operando')
end
