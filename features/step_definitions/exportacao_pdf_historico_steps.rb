# frozen_string_literal: true

# rubocop:disable Naming/AsciiIdentifiers
Dado('que o estudante está autenticado no sistema') do
  @estudante = User.find_or_create_by!(matricula: '241099887') do |u|
    u.nome = 'Estudante Extrato PDF'
    u.password = 'SenhaForte123'
    u.perfil = 'estudante'
  end

  visit login_path
  fill_in 'Matrícula', with: @estudante.matricula
  fill_in 'Senha', with: 'SenhaForte123'
  click_button 'Entrar'
end

Dado('acessa a página de {string}') do |_pagina|
  visit extrato_path
end

Dado('que o estudante possui registros no período') do
  restaurante = Restaurant.find_or_create_by!(name: 'RU Darcy Ribeiro')
  Recarga.create!(user: @estudante, valor: 45.0, metodo: 'pix', status: 'aprovada',
                  created_at: Time.zone.parse('2026-05-10 09:00'))
  Access.create!(user: @estudante, restaurant: restaurante, catraca: 'CAT-01',
                 matricula: @estudante.matricula, resultado: 'LIBERADO', valor_cobrado: 4.5,
                 occurred_at: Time.zone.parse('2026-05-12 12:30'))
  visit extrato_path
end

Dado('que o estudante seleciona o período de referência {string}') do |periodo|
  @darcy = Restaurant.find_or_create_by!(name: 'RU Darcy Ribeiro')
  @gama = Restaurant.find_or_create_by!(name: 'RU Gama')

  Access.create!(user: @estudante, restaurant: @darcy, catraca: 'CAT-01',
                 matricula: @estudante.matricula, resultado: 'LIBERADO', valor_cobrado: 4.5,
                 occurred_at: Time.zone.parse('2026-05-15 12:15'))
  Access.create!(user: @estudante, restaurant: @gama, catraca: 'CAT-02',
                 matricula: @estudante.matricula, resultado: 'LIBERADO', valor_cobrado: 4.5,
                 occurred_at: Time.zone.parse('2026-05-15 19:00'))

  visit extrato_path
  select periodo, from: 'Período de referência'
end

Dado('filtra pelo tipo de refeição {string}') do |tipo|
  select tipo, from: 'Tipo de refeição'
end

Dado('filtra pelo restaurante {string}') do |restaurante|
  select restaurante, from: 'Restaurante'
  click_button 'Filtrar'
end

Dado('que o serviço de geração e assinatura digital de relatórios está temporariamente indisponível') do
  original = GeradorPdf.method(:gerar)
  GeradorPdf.define_singleton_method(:gerar) { |**| raise 'serviço indisponível' }
  @restaurar_gerador_historico = -> { GeradorPdf.define_singleton_method(:gerar, original) }
end

After { @restaurar_gerador_historico&.call }

Quando('ele clica no botão {string}') do |texto|
  click_link_or_button texto
end

Quando('o estudante clica no botão {string}') do |texto|
  click_link_or_button texto
end

Então('o sistema deve enviar um arquivo PDF para o estudante') do
  expect(page.response_headers['Content-Type'].to_s).to include('application/pdf')
  expect(page.response_headers['Content-Disposition'].to_s).to include('attachment')
  expect(page.driver.response.body.b).to start_with('%PDF-1.4'.b)
end

Então('o arquivo baixado deve conter o resumo com {string}, {string} e {string}') do |t1, t2, t3|
  pdf = page.driver.response.body.b
  [t1, t2, t3].each do |texto|
    expect(pdf).to include(texto.encode('Windows-1252').b)
  end
end

Então('deve listar as recargas e acessos correspondentes') do
  pdf = page.driver.response.body.b
  expect(pdf).to include('PIX'.encode('Windows-1252').b)
  expect(pdf).to include('R$ 45,00'.encode('Windows-1252').b)
  expect(pdf).to include('RU Darcy Ribeiro'.encode('Windows-1252').b)
  expect(pdf).to include('CAT-01'.encode('Windows-1252').b)
end

Então('o sistema deve gerar um arquivo PDF contendo apenas os registros filtrados') do
  expect(page.response_headers['Content-Type'].to_s).to include('application/pdf')
  pdf = page.driver.response.body.b
  expect(pdf).to include('CAT-01'.encode('Windows-1252').b)
  expect(pdf).not_to include('CAT-02'.encode('Windows-1252').b)
  expect(pdf).not_to include('RU Gama'.encode('Windows-1252').b)
end

Então('o cabeçalho do documento PDF deve indicar os filtros aplicados') do
  pdf = page.driver.response.body.b
  expect(pdf).to include('Últimos 30 dias \(Maio/2026\)'.encode('Windows-1252').b)
  expect(pdf).to include('Almoço'.encode('Windows-1252').b)
  expect(pdf).to include('RU Darcy Ribeiro \(Todas as 6 Catracas\)'.encode('Windows-1252').b)
end

Então('o estudante deve permanecer na página de {string}') do |titulo|
  expect(page).to have_current_path(extrato_path, ignore_query: true)
  expect(page).to have_content(titulo)
end
# rubocop:enable Naming/AsciiIdentifiers