require "rails_helper"

RSpec.describe Notification do
  let(:almoco) { Shift.create!(meal_type: "lunch", starts_at: "11:15", ends_at: "14:15") }
  let(:janela) { almoco.timeframes.create!(starts_at: "12:00", ends_at: "12:15") }
  let(:conta) { Account.create!(user: "232012345", password: "senha123", name: "Ana", role: "student") }
  let(:inscricao) { FastPassEnrollment.create!(student_id: conta.user, timeframe: janela) }

  it "guarda o aviso do sorteio na inscrição" do
    aviso = Notification.create!(fast_pass_enrollment: inscricao, message: "Você ganhou o FastPass das 12:00")

    expect(inscricao.reload.notification).to eq(aviso)
  end

  it "não existe sem inscrição nem sem mensagem" do
    expect(Notification.new(message: "Você ganhou o FastPass das 12:00")).not_to be_valid
    expect(Notification.new(fast_pass_enrollment: inscricao)).not_to be_valid
  end
end
