# Início da operação de uma catraca pelo funcionário.
class OperacoesController < ApplicationController
  before_action :exigir_funcionario

  # POST /operacao/iniciar/:id
  #
  # Associa a sessão do funcionário a um ponto de acesso ativo.
  # Argumentos: +params[:id]+ do ponto de acesso.
  # Retorno: redireciona ao terminal se o ponto está ativo; senão à área do
  # funcionário com alerta. Responde 404 se o ponto não existe.
  # Efeitos: grava +session[:ponto_acesso_id]+.
  def iniciar
    ponto = PontoAcesso.find(params[:id])
    if ponto.ativo?
      session[:ponto_acesso_id] = ponto.id
      redirect_to terminal_validacao_path,
        notice: "Operação iniciada em #{ponto.identificador}."
    else
      redirect_to area_funcionario_path,
        alert: "O ponto de acesso está inativo."
    end
  end
end
