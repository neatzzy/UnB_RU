# Cadastro de usuário (#1). Todo cadastro feito pela tela é de aluno.
class UsersController < ApplicationController
  allow_unauthenticated_access
  layout "sessao"

  # Abre o formulário de cadastro.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: renderiza o formulário.
  def new
    @user = User.new
  end

  # Cadastra um usuário com nome, matrícula e senha.
  #
  # Argumentos:: nenhum; lê <tt>params[:user]</tt>.
  # Retorno:: nenhum.
  # Efeitos colaterais:: grava o usuário e redireciona para o login com aviso de sucesso. Com dados
  #                      inválidos, matrícula repetida ou senhas diferentes, renderiza o formulário
  #                      com os erros e status 422.
  def create
    @user = User.new(user_params)

    if @user.save
      redirect_to login_path, notice: "Cadastro realizado com sucesso. Faça login para continuar."
    else
      flash.now[:alert] = "Não foi possível realizar cadastro"
      render :new, status: :unprocessable_entity
    end
  end

  private

  # Campos aceitos do formulário de cadastro. O perfil não entra, então ninguém se cadastra como
  # administrador pela tela.
  #
  # Argumentos:: nenhum; lê <tt>params[:user]</tt>.
  # Retorno:: os parâmetros +nome+, +matricula+, +password+ e +password_confirmation+.
  # Efeitos colaterais:: nenhum.
  def user_params
    params.expect(user: [ :nome, :matricula, :password, :password_confirmation ])
  end
end
