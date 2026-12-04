Dado("que não estou autenticado como estudante") do
  visit login_estudante_path
  expect(page.driver.request.session[:user_id]).to be_nil
end

Quando("abro a página inicial do RU") do
  visit root_path
end

Então("devo visualizar o portal sem login") do
  expect(page).to have_current_path(root_path)
  expect(page).to have_link("Ver cardápio do dia")
  expect(page).to have_link("Entrar como estudante")
end

Quando("abro o cardápio do dia") do
  visit cardapio_path
end

Quando("tento abrir a área do estudante") do
  visit area_estudante_path
end

Então("devo ser direcionado ao login do estudante") do
  expect(page).to have_current_path(login_estudante_path)
  expect(page).to have_content("Você precisa se autenticar como estudante para continuar.")
end
