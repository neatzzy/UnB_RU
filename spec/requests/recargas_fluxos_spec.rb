require "rails_helper"

RSpec.describe "Fluxos de recarga", type: :request do
  let(:estudante) do
    User.create!(
      nome: "Bruno",
      matricula: "251099005",
      role: "estudante",
      password: "Teste@1234",
      password_confirmation: "Teste@1234",
      saldo: 10,
      grupo_pagamento: "2"
    )
  end

  let(:pix) do
    SolicitarRecarga.executar(
      usuario: estudante,
      valor: "R$15,00",
      forma_pagamento: "pix"
    )
  end

  around do |exemplo|
    adaptador_anterior = ActiveJob::Base.queue_adapter
    ActiveJob::Base.queue_adapter = :test

    begin
      exemplo.run
    ensure
      ActiveJob::Base.queue_adapter = adaptador_anterior
    end
  end

  before do
    post login_estudante_path, params: {
      matricula: estudante.matricula,
      senha: "Teste@1234"
    }

    expect(response).to redirect_to(root_path)
  end

  it "abre o formulário e cancela PIX vencido sem alterar o saldo" do
    pix.update!(expira_em: 1.second.ago)

    get new_recarga_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Confirmar recarga")
    expect(pix.reload.situacao).to eq("cancelada")
    expect(estudante.reload.saldo).to eq(BigDecimal("10"))
  end

  it "mostra a recarga própria com a situação atualizada após o vencimento" do
    pix.update!(expira_em: 1.second.ago)

    get recarga_path(pix)

    expect(response).to have_http_status(:ok)
    expect(pix.reload.situacao).to eq("cancelada")
    expect(estudante.reload.saldo).to eq(BigDecimal("10"))
  end

  it "confirma o PIX e não repete o crédito ao confirmar novamente" do
    post confirmar_pix_recarga_path(pix)

    expect(response).to redirect_to(recarga_path(pix))
    expect(flash[:notice]).to eq("Créditos adicionados com sucesso!")
    expect(pix.reload.situacao).to eq("confirmada")
    expect(estudante.reload.saldo).to eq(BigDecimal("25"))

    post confirmar_pix_recarga_path(pix)

    expect(response).to redirect_to(recarga_path(pix))
    expect(estudante.reload.saldo).to eq(BigDecimal("25"))
    expect(estudante.recargas.count).to eq(1)
  end

  it "recusa a confirmação de PIX vencido e informa o motivo" do
    pix.update!(expira_em: 1.second.ago)

    post confirmar_pix_recarga_path(pix)

    expect(response).to redirect_to(recarga_path(pix))
    expect(flash[:alert]).to eq(
      "Recarga PIX cancelada: prazo de dez minutos encerrado."
    )
    expect(pix.reload.situacao).to eq("cancelada")
    expect(estudante.reload.saldo).to eq(BigDecimal("10"))
  end

  it "aprova a recarga de cartão em demonstração e mostra a mensagem de sucesso" do
    post recargas_path, params: {
      recarga: {
        valor: "R$30,00",
        forma_pagamento: "cartao"
      },
      cartao: {
        numero: "4111111111111111",
        cpf: "52998224725",
        nome: "Bruno Teste",
        validade: 2.years.from_now.strftime("%m/%y"),
        cvv: "123"
      }
    }

    recarga = estudante.recargas.last

    expect(recarga).to be_present
    expect(response).to redirect_to(recarga_path(recarga))
    expect(flash[:notice]).to eq("Créditos adicionados com sucesso!")
    expect(recarga.forma_pagamento).to eq("cartao")
    expect(recarga.situacao).to eq("confirmada")
    expect(estudante.reload.saldo).to eq(BigDecimal("40"))
  end
end
