require "rails_helper"

RSpec.describe FastPassEnrollment do
  let(:almoco) { Shift.create!(meal_type: "lunch", starts_at: "11:15", ends_at: "14:15") }
  let(:janela) { almoco.timeframes.create!(starts_at: "12:00", ends_at: "12:15") }
  let(:restaurante) { Restaurant.create!(name: "RU Central", campus: "Darcy Ribeiro") }

  def estudante(matricula)
    Account.create!(user: matricula, password: "senha123", name: "Estudante", role: "student")
  end

  it "guarda o restaurante, o dia e o QR code do passe" do
    inscricao = FastPassEnrollment.create!(student_id: estudante("232012345").user, timeframe: janela,
                                           restaurant: restaurante, date: Date.new(2026, 12, 3), qr_code: "FP-0001")

    inscricao.reload
    expect(inscricao.restaurant).to eq(restaurante)
    expect(inscricao.date).to eq(Date.new(2026, 12, 3))
    expect(inscricao.qr_code).to eq("FP-0001")
  end

  it "não deixa dois passes com o mesmo QR code" do
    FastPassEnrollment.create!(student_id: estudante("232012345").user, timeframe: janela, qr_code: "FP-0001")
    outra = FastPassEnrollment.new(student_id: estudante("232054321").user, timeframe: janela, qr_code: "FP-0001")

    expect(outra).not_to be_valid
  end
end
