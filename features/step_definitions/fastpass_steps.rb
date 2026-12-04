require "active_support/testing/time_helpers"

World(ActiveSupport::Testing::TimeHelpers)

After do
  travel_back
end

# horários da tela "Sorteio FastPass" do Figma
FASTPASS_SHIFTS = {
  "breakfast" => [ "07:00", "08:30" ],
  "lunch" => [ "11:15", "14:15" ],
  "dinner" => [ "17:30", "19:30" ]
}.freeze

FASTPASS_MEALS = { "café da manhã" => "breakfast", "almoço" => "lunch", "jantar" => "dinner" }.freeze

FASTPASS_STATUSES = {
  "aberto" => "open", "pendente" => "pending", "ativo" => "active",
  "inativo" => "inactive", "indisponível" => "unavailable"
}.freeze

def criar_turnos_do_fastpass
  return if Shift.exists?

  FASTPASS_SHIFTS.each do |meal, horarios|
    shift = Shift.create!(meal_type: meal, starts_at: horarios[0], ends_at: horarios[1])
    shift.timeframes.create!(starts_at: horarios[0], ends_at: Time.zone.parse(horarios[0]) + 15.minutes)
  end
end

# o "sorteio" é a hora em que sai o resultado
def segundos_do_momento(refeicao, momento)
  shift = Shift.find_by!(meal_type: FASTPASS_MEALS.fetch(refeicao))
  hora = { "início" => shift.starts_at, "fim" => shift.ends_at,
           "sorteio" => shift.starts_at - FastPassCycle::RAFFLE_ADVANCE }.fetch(momento)
  hora.seconds_since_midnight
end

Dado(/^que é depois do (início|fim|sorteio) do (café da manhã|almoço|jantar) e antes do (início|fim|sorteio) do (café da manhã|almoço|jantar)$/) do |momento_a, refeicao_a, momento_b, refeicao_b|
  criar_turnos_do_fastpass
  um_dia = 24 * 60 * 60
  inicio = segundos_do_momento(refeicao_a, momento_a).to_i
  fim = segundos_do_momento(refeicao_b, momento_b).to_i
  # depois do jantar e antes do café passa da meia-noite
  fim += um_dia if fim <= inicio
  meio = ((inicio + fim) / 2) % um_dia

  travel_to Time.zone.today.beginning_of_day + meio
  visit current_path
end

Dado(/^que o (café da manhã|almoço|jantar) não tem janelas de FastPass$/) do |refeicao|
  criar_turnos_do_fastpass
  Shift.find_by!(meal_type: FASTPASS_MEALS.fetch(refeicao)).timeframes.destroy_all
end

Então(/^devo ver o FastPass do (café da manhã|almoço|jantar) (aberto|pendente|ativo|inativo|indisponível)$/) do |refeicao, status|
  within("#fastpass-#{FASTPASS_MEALS.fetch(refeicao)}") do
    expect(page).to have_content(FastpassHelper::STATUS_LABELS.fetch(FASTPASS_STATUSES.fetch(status)))
  end
end

Então(/^devo ver a hora do resultado do sorteio do (café da manhã|almoço|jantar)$/) do |refeicao|
  shift = Shift.find_by!(meal_type: FASTPASS_MEALS.fetch(refeicao))
  hora = (shift.starts_at - FastPassCycle::RAFFLE_ADVANCE).strftime("%H:%M")
  within("#fastpass-#{shift.meal_type}") do
    expect(page).to have_content("Resultado do sorteio: #{hora}")
  end
end
