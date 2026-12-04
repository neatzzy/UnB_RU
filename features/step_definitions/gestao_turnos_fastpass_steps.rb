# Passos da gestão de turnos e faixas do FastPass. As ações (Quando) passam
# pela tela /admin/turnos_fastpass, como o administrador faria; só a
# preparação dos dados (Dado) grava direto no banco.

# Ações na tela de turnos usadas pelos passos abaixo.
module TelaTurnosFastpass
  def data_br(texto)
    Date.strptime(texto, "%d/%m/%Y")
  end

  def turno_de(tipo, data_str)
    TurnoFastpass.find_by!(tipo_refeicao: tipo, data: data_br(data_str))
  end

  def definir_turno_pela_tela(tipo, data_str, inicio, fim)
    visit turnos_fastpass_index_path
    within("form[action='#{turnos_fastpass_index_path}']") do
      fill_in "Data", with: data_br(data_str).iso8601
      select tipo, from: "Turno / Refeição"
      fill_in "Horário de Início", with: inicio
      fill_in "Horário de Fim", with: fim
      click_button "Definir Turno"
    end
  end

  def adicionar_faixa_pela_tela(turno, inicio, fim)
    visit turnos_fastpass_index_path
    within("form[action='#{turnos_fastpass_faixas_fastpass_index_path(turno)}']") do
      fill_in "Início (ex: 11:00)", with: inicio
      fill_in "Fim (ex: 11:30)", with: fim
      click_button "Adicionar Faixa"
    end
  end
end
World(TelaTurnosFastpass)

Dado(/^que não existe configuração de "([^"]*)" para (\d{2}\/\d{2}\/\d{4})$/) do |tipo, data_str|
  TurnoFastpass.where(tipo_refeicao: tipo, data: data_br(data_str)).destroy_all
end

Dado(/^que o turno "([^"]*)" de (\d{2}\/\d{2}\/\d{4}) funciona das "([^"]*)" às "([^"]*)"$/) do |tipo, data_str, inicio, fim|
  @turno_atual = TurnoFastpass.find_or_create_by!(tipo_refeicao: tipo, data: data_br(data_str)) do |t|
    t.inicio = inicio
    t.fim = fim
  end
end

Dado(/^que já existe a faixa das "([^"]*)" às "([^"]*)" nesse turno$/) do |inicio, fim|
  @turno_atual.faixas_fastpass.create!(inicio: inicio, fim: fim)
end

Dado(/^que o turno "([^"]*)" de (\d{2}\/\d{2}\/\d{4}) já possui a faixa das "([^"]*)" às "([^"]*)"$/) do |tipo, data_str, inicio, fim|
  turno = TurnoFastpass.find_or_create_by!(tipo_refeicao: tipo, data: data_br(data_str), inicio: "11:00", fim: "14:00")
  turno.faixas_fastpass.create!(inicio: inicio, fim: fim)
end

Quando(/^defino o turno "([^"]*)" de (\d{2}\/\d{2}\/\d{4}) das "([^"]*)" às "([^"]*)"$/) do |tipo, data_str, inicio, fim|
  definir_turno_pela_tela(tipo, data_str, inicio, fim)
  expect(page).to have_content("Turno configurado com sucesso!")
  @turno_atual = turno_de(tipo, data_str)
end

Quando(/^tento definir o turno "([^"]*)" de (\d{2}\/\d{2}\/\d{4}) das "([^"]*)" às "([^"]*)"$/) do |tipo, data_str, inicio, fim|
  definir_turno_pela_tela(tipo, data_str, inicio, fim)
end

Quando("configuro as seguintes faixas para esse turno:") do |tabela|
  @faixas_esperadas = tabela.hashes
  @faixas_esperadas.each do |linha|
    adicionar_faixa_pela_tela(@turno_atual, linha["início"], linha["fim"])
    expect(page).to have_content("Faixa adicionada com sucesso!")
  end
end

Quando("configuro a faixa das {string} às {string}") do |inicio, fim|
  adicionar_faixa_pela_tela(@turno_atual, inicio, fim)
  expect(page).to have_content("Faixa adicionada com sucesso!")
end

Quando(/^tento configurar (?:outra|uma) faixa das "([^"]*)" às "([^"]*)" nesse turno$/) do |inicio, fim|
  adicionar_faixa_pela_tela(@turno_atual, inicio, fim)
end

Quando("tento abrir a gestão de turnos do FastPass") do
  visit turnos_fastpass_index_path
end

Então(/^o turno "([^"]*)" de (\d{2}\/\d{2}\/\d{4}) deve funcionar das "([^"]*)" às "([^"]*)"$/) do |tipo, data_str, inicio, fim|
  turno = turno_de(tipo, data_str)
  expect([ turno.inicio, turno.fim ]).to eq([ inicio, fim ])
end

Então("deve oferecer exatamente as faixas configuradas") do
  faixas = @turno_atual.faixas_fastpass.order(:inicio).map { |f| { "início" => f.inicio, "fim" => f.fim } }
  expect(faixas).to eq(@faixas_esperadas)
end

Então(/^as duas faixas devem ser aceitas para o turno "([^"]*)" de (\d{2}\/\d{2}\/\d{4})$/) do |tipo, data_str|
  expect(turno_de(tipo, data_str).faixas_fastpass.count).to eq(2)
end

Então("o intervalo das {string} às {string} deve permanecer sem FastPass") do |inicio, fim|
  expect(@turno_atual.faixas_fastpass.exists?(inicio: inicio, fim: fim)).to be(false)
end

Então(/^o turno "([^"]*)" de (\d{2}\/\d{2}\/\d{4}) deve oferecer exatamente essas duas faixas$/) do |tipo, data_str|
  expect(turno_de(tipo, data_str).faixas_fastpass.count).to eq(2)
end

Então("a faixa do turno {string} deve permanecer cadastrada") do |tipo|
  expect(TurnoFastpass.find_by!(tipo_refeicao: tipo).faixas_fastpass.count).to eq(1)
end

Então("a nova faixa deve ser recusada por sobreposição") do
  expect(page).to have_content("Faixa recusada por sobreposição")
end

Então("a nova faixa deve ser recusada por estar fora do horário do turno") do
  expect(page).to have_content("Faixa fora do horário do turno")
end

Então("a nova faixa deve ser recusada por ter horário inválido") do
  expect(page).to have_content("Faixa com horário inválido")
end

Então("a faixa das {string} às {string} deve permanecer cadastrada") do |inicio, fim|
  expect(@turno_atual.faixas_fastpass.exists?(inicio: inicio, fim: fim)).to be(true)
end

Então("nenhuma faixa das {string} às {string} deve ser cadastrada") do |inicio, fim|
  expect(@turno_atual.faixas_fastpass.exists?(inicio: inicio, fim: fim)).to be(false)
end

Então("o turno deve ser recusado por ter horário inválido") do
  expect(page).to have_content("Turno com horário inválido")
end

Então(/^o turno "([^"]*)" de (\d{2}\/\d{2}\/\d{4}) não deve ser criado$/) do |tipo, data_str|
  expect(TurnoFastpass.exists?(tipo_refeicao: tipo, data: data_br(data_str))).to be(false)
end

Então("não devo ver a gestão de turnos do FastPass") do
  expect(page).to have_current_path(login_funcionario_path)
  expect(page).not_to have_content("Gestão de Turnos e Faixas")
end
