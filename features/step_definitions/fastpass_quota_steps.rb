def janela_do_fastpass(inicio, fim)
  Timeframe.all.find do |timeframe|
    timeframe.starts_at.strftime("%H:%M") == inicio && timeframe.ends_at.strftime("%H:%M") == fim
  end
end

Dado(/^que a catraca do FastPass atende (\d+) estudantes a cada 15 minutos$/) do |capacidade|
  restaurante = Restaurant.create!(name: "RU Central", campus: "Darcy Ribeiro")
  Turnstile.create!(name: "Catraca 04", operation: "Ativa", restaurant: restaurante,
                    fastpass_corridor: true, capacity: capacidade.to_i)
end

Dado(/^que o turno do almoço tem uma janela de "(.+)" até "(.+)"$/) do |inicio, fim|
  almoco = Shift.create!(meal_type: "lunch", starts_at: "11:15", ends_at: "14:15")
  almoco.timeframes.create!(starts_at: inicio, ends_at: fim)
end

Dado(/^que a janela de "(.+)" até "(.+)" tem uma cota de "(\d+)" passes$/) do |inicio, fim, cota|
  janela_do_fastpass(inicio, fim).update!(quota: cota.to_i)
end

Dado(/^que (\d+) estudantes entraram no sorteio da janela de "(.+)" até "(.+)"$/) do |quantos, inicio, fim|
  janela = janela_do_fastpass(inicio, fim)
  quantos.to_i.times do |i|
    conta = Account.create!(user: "23201234#{i}", password: "senha123", name: "Estudante #{i}", role: "student")
    FastPassEnrollment.create!(student_id: conta.user, timeframe: janela)
  end
end

Quando(/^defino a cota da janela de "(.+)" até "(.+)" como "(.*)"$/) do |inicio, fim, cota|
  fill_in "quotas_#{janela_do_fastpass(inicio, fim).id}", with: cota
end

Quando(/^o sorteio acontece$/) do
  Timeframe.all.each { |janela| FastPassRaffle.new(janela).draw }
end

Então(/^devo ver uma cota de "(\d+)" passes na janela de "(.+)" até "(.+)"$/) do |cota, inicio, fim|
  within("#timeframe-#{janela_do_fastpass(inicio, fim).id}") do
    expect(page).to have_content("#{cota} passes")
  end
end

Então(/^devo ver a cota padrão na janela de "(.+)" até "(.+)"$/) do |inicio, fim|
  within("#timeframe-#{janela_do_fastpass(inicio, fim).id}") do
    expect(page).to have_content("#{FastPassSetting.global.default_quota} passes")
  end
end

Então(/^(\d+) estudantes devem ganhar um FastPass na janela de "(.+)" até "(.+)"$/) do |quantos, inicio, fim|
  ganhadores = janela_do_fastpass(inicio, fim).fast_pass_enrollments.where(status: "won")
  expect(ganhadores.count).to eq(quantos.to_i)
end
