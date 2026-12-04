# Controller para a autenticação de Admin.
class AdminSessionsController < ApplicationController
  include Authentication
  before_action :require_no_admin, only: %i[new create]

  ##
  # GET /admin/login
  #
  # Chamado durante o processo, mas não realiza nada.
  def new
  end

  ##
  # POST /admin/login
  #
  # Verifica as credenciais passadas como parâmetro do formulário,
  # e então compara-as com a database.
  #
  # Caso exista algum Admin com as mesmas credenciais, cria-se uma nova sessão.
  # O administrador é redirecionado para RestaurantsController#index.
  #
  # Caso as credenciais não sejam válidas, avisa que os valores não foram
  # escritos corretamente. O usuário retorna para AdminSessionsController#new.
  #
  # Caso as credenciais são válidas mas não tem correspondência, avisa que
  # algo está errado, mas não *o quê* (questões de segurança).
  # O usuário retorna para AdminSessionsController#new.
  def create
    account_values = admin_params
    if authenticate_admin(account_values)
      session[:admin_id] = account_values[:user]
      redirect_to restaurants_path, notice: "Sucesso na autenticação."
    else
      failed_login(account_values)
    end
  end

  ##
  # DELETE /admin/login
  #
  # Remove o registro de sessão e, portanto, a autenticação como
  # administrador.
  #
  # Redireciona o usuário para a página de login de admins.
  def destroy
    session.delete(:admin_id)
    redirect_to new_admin_session_path, notice: "Você saiu da conta."
  end

  private

  ##
  # Campos do formulário de login de admin que o controller aceita.
  #
  # Não recebe argumentos. Retorna os parâmetros permitidos de `params[:admin]` (`:user` e
  # `:password`); sem efeitos colaterais.
  def admin_params
    params.require(:admin).permit(:user, :password)
  end

  ##
  # Diz se a matrícula tem o formato de admin (7 dígitos).
  #
  # Recebe a matrícula digitada (`userid`). Retorna 0 quando o formato está certo e `nil` quando não
  # está; sem efeitos colaterais.
  def valid_userid(userid)
    userid =~ Account.user_format_for("admin")
  end

  ##
  # Confere a matrícula e a senha de um admin.
  #
  # Recebe os campos do formulário (`account_values`, com `:user` e `:password`). Retorna a Account do
  # admin quando a senha confere, ou `false` quando a conta não existe, não é de admin ou a senha está
  # errada. Só lê o banco.
  def authenticate_admin(account_values)
    admin = Account.find_by(user: account_values[:user], role: "admin")
    if admin
      admin.authenticate(account_values[:password])
    else
      false
    end
  end

  ##
  # Mostra o login de novo com o motivo da falha: "Matrícula inválida." quando o formato está errado,
  # ou "Matrícula ou senha incorretas." quando o formato está certo, sem dizer qual dos dois errou.
  #
  # Recebe os campos do formulário (`account_values`). Não retorna valor útil; responde com status 422
  # e não altera o banco.
  def failed_login(account_values)
    if valid_userid(account_values[:user])
      flash.now[:alert] = "Matrícula ou senha incorretas."
    else
      flash.now[:alert] = "Matrícula inválida."
    end
    render :new, status: :unprocessable_entity
  end
end
