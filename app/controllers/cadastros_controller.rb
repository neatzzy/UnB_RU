# Cria contas públicas exclusivamente com o perfil de estudante.
class CadastrosController < ApplicationController
  include GerenciaSessao

  # Prepara uma conta de estudante para o formulário de cadastro.
  # Argumentos: nenhum. Retorno: página de cadastro.
  # Efeitos: cria apenas um objeto em memória, sem gravá-lo no banco.
  def new
    @user = User.new(role: "estudante")
  end

  # Persiste uma nova conta estudantil após validar os dados enviados.
  # Argumentos: lê os campos permitidos em +params[:user]+.
  # Retorno: redireciona ao início no sucesso ou responde 422 com erros.
  # Efeitos: grava a conta no banco e abre a sessão no sucesso.
  def create
    @user = User.new(cadastro_params.merge(role: "estudante"))
    if @user.save
      iniciar_sessao(@user, destino: root_path, mensagem: "Conta criada com sucesso.")
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  # Seleciona os campos aceitos pelo cadastro público.
  # Argumentos: lê +params[:user]+ da requisição.
  # Retorno: parâmetros permitidos com nome, matrícula e senha/confirmação.
  # Efeitos: nenhum; o perfil é imposto pelo servidor em +create+.
  def cadastro_params
    params.require(:user).permit(:nome, :matricula, :password, :password_confirmation)
  end
end
