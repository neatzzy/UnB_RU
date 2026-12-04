# Telas que só funcionam com um ponto de acesso selecionado pelo funcionário
# (ver OperacoesController#iniciar).
module PontoEmOperacao
  extend ActiveSupport::Concern

  class_methods do
    # Registra o filtro que carrega o ponto da sessão antes das ações.
    #
    # Argumento: +acao+ completa o alerta "Selecione um ponto de acesso antes de ...".
    # Retorno: nenhum valor relevante.
    # Efeitos: adiciona um +before_action+ ao controller.
    def exigir_ponto_em_operacao(acao)
      before_action { carregar_ponto_em_operacao(acao) }
    end
  end

  private

  # Carrega o ponto de acesso escolhido ao iniciar a operação.
  #
  # Argumento: +acao+ usada no texto do alerta; o ponto vem de
  # +session[:ponto_acesso_id]+.
  # Retorno: +nil+ se o ponto existe (define +@ponto_acesso+).
  # Efeitos: redireciona à área do funcionário com alerta se não houver ponto.
  def carregar_ponto_em_operacao(acao)
    @ponto_acesso = PontoAcesso.find_by(id: session[:ponto_acesso_id])
    return if @ponto_acesso

    redirect_to area_funcionario_path,
      alert: "Selecione um ponto de acesso antes de #{acao}."
  end
end
