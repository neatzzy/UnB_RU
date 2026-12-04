Dado(/(?:que )?eu tenho uma catraca/) do
  restaurante = Restaurant.find_or_create_by!(name: "RU", campus: "Darcy Ribeiro")
  @turnstile = restaurante.turnstiles.find_or_create_by!(name: "T1") { |t| t.operation = "Ativa" }
  visit new_access_point_path
  choose(@turnstile.name)
  click_button 'Iniciar Operação'
end

Quando(/(?:eu )?confirmo/) do
  click_button 'Confirmar'
end

Então(/(?:eu )?não devo ter uma catraca/) do
  expect(@turnstile.reload.operator_id).to be_nil
end

Quando(/(?:eu )?cancelo/) do
  click_on 'Cancelar'
end

Então(/(?:eu )?devo ter a minha catraca/) do
  expect(@turnstile.reload.operator_id).to be_present
end
