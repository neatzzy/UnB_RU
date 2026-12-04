# Histórico de acessos da catraca em operação, consultado pelo funcionário.
class HistoricosLocaisController < ApplicationController
  include PontoEmOperacao

  before_action :exigir_funcionario
  exigir_ponto_em_operacao "consultar o histórico"

  # GET /operacao/historico
  #
  # Mostra os acessos do ponto em operação com totais.
  # Argumentos: +params[:ponto_id]+ opcional; só pode ser o ponto da sessão.
  # Retorno: renderiza +show+; responde 403 se pedir o histórico de outra catraca.
  # Efeitos: nenhum no banco.
  def show
    return negar_outra_catraca if outra_catraca?

    @acessos = @ponto_acesso.acessos.includes(:user).mais_recentes
    @liberados = @acessos.count(&:liberado?)
    @total_debitado = @acessos.sum(&:valor_debitado)
  end

  private

  # Indica se a requisição pede o histórico de um ponto diferente do da sessão.
  #
  # Argumentos: +params[:ponto_id]+.
  # Retorno: +true+ se informado e diferente do ponto em operação.
  # Efeitos: nenhum.
  def outra_catraca?
    params[:ponto_id].present? && params[:ponto_id].to_i != @ponto_acesso.id
  end

  # Recusa a consulta ao histórico de outra catraca.
  #
  # Argumentos: nenhum.
  # Retorno: resposta em texto com status 403.
  # Efeitos: nenhum.
  def negar_outra_catraca
    render plain: "Você não pode acessar o histórico de outra catraca.",
      status: :forbidden
  end
end
