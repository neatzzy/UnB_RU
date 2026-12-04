module Operador
  # Histórico local da catraca em operação (#7).
  class HistoricosController < BaseController
    before_action :exigir_ponto

    # Lista os 100 acessos mais recentes da catraca em operação, liberados e bloqueados.
    #
    # Argumentos:: nenhum.
    # Retorno:: nenhum.
    # Efeitos colaterais:: renderiza a lista.
    def index
      @historicos = catraca_em_operacao.historicos_catraca.includes(:aluno, :processamento_acesso).order(data_hora: :desc).limit(100)
    end
  end
end
