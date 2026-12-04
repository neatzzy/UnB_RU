# Passos da gestão de restaurantes e catracas. As ações passam pela tela
# /admin/restaurantes, como o administrador faria; só a preparação dos dados
# (Dado) grava direto no banco.

Dado("que estou na gestão de restaurantes") do
  visit restaurantes_path
end

Dado("que existe o restaurante {int} {string} com a catraca {int}") do |id, nome, catraca_id|
  GerenciarRestauranteCatraca.cadastrar_com_catraca_inicial(id: id, nome: nome, catraca_codigo: catraca_id)
  visit restaurantes_path
end

Quando("cadastro o restaurante {int} {string} com a catraca inicial {int}") do |id, nome, catraca_id|
  within("form[action='#{restaurantes_path}']") do
    fill_in "ID do Restaurante (1 a 6)", with: id
    fill_in "Nome do Restaurante", with: nome
    fill_in "ID da Catraca Inicial (1 a 6)", with: catraca_id
    click_button "Cadastrar Restaurante"
  end
end

Quando("cadastro o restaurante {int} {string} sem catraca inicial") do |id, nome|
  within("form[action='#{restaurantes_path}']") do
    fill_in "ID do Restaurante (1 a 6)", with: id
    fill_in "Nome do Restaurante", with: nome
    click_button "Cadastrar Restaurante"
  end
end

Quando("cadastro a catraca {int} {string} no restaurante {string}") do |id, nome, restaurante|
  within("form[action='#{catracas_path}']") do
    select restaurante, from: "Restaurante"
    fill_in "ID da Catraca (1 a 6)", with: id
    fill_in "Nome da Catraca", with: nome
    click_button "Cadastrar Catraca"
  end
end

Quando("removo o restaurante {string}") do |nome|
  restaurante = Restaurante.find_by!(nome: nome)
  within("form[action='#{restaurante_path(restaurante)}']") do
    click_button "Remover Restaurante"
  end
end

Então("o restaurante {int} {string} deve aparecer com as catracas {string}") do |id, nome, catracas|
  expect(page).to have_css("h3", text: "#{id} - #{nome}")
  expect(page).to have_content("Catracas associadas: #{catracas}")
end

Então("o restaurante {string} não deve ser cadastrado") do |nome|
  expect(Restaurante.exists?(nome: nome)).to be(false)
  expect(page).not_to have_css("h3", text: nome)
end

Então("a catraca {int} não deve ser cadastrada") do |id|
  expect(PontoAcesso.exists?(id: id)).to be(false)
end

Então("não devo ver a gestão de restaurantes") do
  expect(page).to have_current_path(login_funcionario_path)
  expect(page).not_to have_content("Gestão de Restaurantes e Catracas")
end
