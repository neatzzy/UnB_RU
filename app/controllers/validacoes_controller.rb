# Terminal de validação da catraca usado pelo funcionário durante a operação.
class ValidacoesController < ApplicationController
  # Quantidade de acessos recentes exibidos no terminal.
  LIMITE_RECENTES = 8

  include PontoEmOperacao

  before_action :exigir_funcionario
  exigir_ponto_em_operacao "iniciar a validação"

  # GET /operacao/terminal
  #
  # Exibe o terminal do ponto de acesso em operação.
  # Argumentos: nenhum parâmetro; o ponto vem da sessão.
  # Retorno: renderiza +show+ com os últimos acessos.
  # Efeitos: nenhum no banco.
  def show
    @ultimos_acessos = ultimos_acessos
  end

  # POST /operacao/terminal
  #
  # Valida a matrícula digitada na catraca.
  # Argumentos: +params[:matricula]+.
  # Retorno: renderiza +show+ com status 200 se liberado ou 422 se bloqueado.
  # Efeitos: grava um +Acesso+ e, se liberado, debita a refeição do estudante.
  def create
    @ultimo_acesso = ValidarEntrada.executar(
      matricula: params[:matricula],
      ponto_acesso: @ponto_acesso
    )
    @ultimos_acessos = ultimos_acessos
    render :show, status: (@ultimo_acesso.liberado? ? :ok : :unprocessable_content)
  end

  private

  # Consulta os acessos mais recentes do ponto em operação.
  #
  # Argumentos: nenhum.
  # Retorno: relação com até LIMITE_RECENTES acessos, do mais novo ao mais antigo.
  # Efeitos: nenhum.
  def ultimos_acessos
    @ponto_acesso.acessos.includes(:user).mais_recentes.limit(LIMITE_RECENTES)
  end
end
