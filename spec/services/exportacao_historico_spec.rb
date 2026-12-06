# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ExportacaoHistorico do
  let(:estudante) do
    User.create!(nome: 'Estudante PDF', matricula: '241099881', password: 'SenhaForte123', perfil: 'estudante')
  end
  let(:darcy) { Restaurant.create!(name: 'RU Darcy Ribeiro') }
  let(:gama) { Restaurant.create!(name: 'RU Gama') }

  before do
    Recarga.create!(user: estudante, valor: 45.0, metodo: 'pix', status: 'aprovada',
                    created_at: Time.zone.parse('2026-05-10 09:00'))
    Access.create!(user: estudante, restaurant: darcy, catraca: 'CAT-01', matricula: estudante.matricula,
                   resultado: 'LIBERADO', valor_cobrado: 4.5, occurred_at: Time.zone.parse('2026-05-12 12:30'))
    Access.create!(user: estudante, restaurant: gama, catraca: 'CAT-02', matricula: estudante.matricula,
                   resultado: 'LIBERADO', valor_cobrado: 4.5, occurred_at: Time.zone.parse('2026-05-12 19:00'))
  end

  it 'gera o PDF completo com resumo, recargas e refeições' do
    resultado = described_class.new(usuario: estudante).call

    expect(resultado).to be_sucesso
    expect(resultado.arquivo).to eq("extrato_historico_#{estudante.matricula}.pdf")
    expect(resultado.pdf).to start_with('%PDF-1.4'.b)
    expect(resultado.pdf).to include('Total Gasto no Mês: R$ 9,00'.encode('Windows-1252').b)
    expect(resultado.pdf).to include('Total Recarregado: R$ 45,00'.encode('Windows-1252').b)
  end

  it 'aplica filtros de período de referência, tipo de refeição e restaurante' do
    filtros = {
      periodo_referencia: 'Últimos 30 dias (Maio/2026)',
      tipo_refeicao: 'Almoço',
      restaurante: 'RU Darcy Ribeiro (Todas as 6 Catracas)'
    }
    resultado = described_class.new(usuario: estudante, filtros: filtros).call

    expect(resultado).to be_sucesso
    expect(resultado.pdf).to include('CAT-01'.encode('Windows-1252').b)
    expect(resultado.pdf).not_to include('CAT-02'.encode('Windows-1252').b)
  end

  it 'recusa quando o período informado é inválido' do
    resultado = described_class.new(usuario: estudante, filtros: { data_inicial: '31/12/2026', data_final: '01/01/2026' }).call

    expect(resultado).not_to be_sucesso
    expect(resultado.status).to eq(:unprocessable_content)
  end

  it 'retorna erro 500 quando o GeradorPdf falha' do
    allow(GeradorPdf).to receive(:gerar).and_raise(StandardError, 'falha simulada')
    resultado = described_class.new(usuario: estudante).call

    expect(resultado).not_to be_sucesso
    expect(resultado.status).to eq(:internal_server_error)
    expect(resultado.erro).to eq(described_class::MSG_FALHA)
  end
end