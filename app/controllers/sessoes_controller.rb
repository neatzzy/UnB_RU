class SessoesController < ApplicationController
  before_action :exigir_login, only: :destroy

  def new
    redirect_to root_path if funcionario_logado
  end

  def create
    funcionario = Funcionario.autenticar(params[:siape], params[:senha])

    if funcionario
      reset_session
      session[:funcionario_id] = funcionario.id
      redirect_to ponto_acesso_path
    else
      flash.now[:alert] = "SIAPE ou senha inválidos"
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    sessao_operacao_atual&.update(encerrada_em: Time.current)
    reset_session
    redirect_to login_path, notice: "Você saiu do sistema"
  end

  def test_login
    session[:estudante_id] = params[:id]
    redirect_to extrato_estudante_path(params[:id])
  end

 def test_login_funcionario
    campus = Campus.find_or_create_by!(nome: "Darcy Ribeiro")
    restaurante = Restaurante.find_or_create_by!(campus: campus, nome: "RU Central", piso: 1, capacidade_lugares: 500)
    catraca = Catraca.find_or_create_by!(restaurante: restaurante, numero: 1, modo_operacional: "COMUM", status: "ONLINE")

    sessao = SessaoOperacao.find_or_create_by!(funcionario_id: params[:id], catraca: catraca, encerrada_em: nil) do |s|
      s.iniciada_em = Time.current
    end

    session[:funcionario_id] = params[:id]
    session[:restaurante_id] = restaurante.id
    session[:catraca_id] = catraca.id
    session[:sessao_operacao_id] = sessao.id

    redirect_to root_path
  end
end
