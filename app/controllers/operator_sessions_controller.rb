# Controller para a autenticação de Operator.
class OperatorSessionsController < ApplicationController
  include Authentication
  before_action :require_no_operator, only: %i[new create]

  ##
  # GET /operator/login
  #
  # Chamado durante o processo, mas não realiza nada.
  def new
  end

  ##
  # POST /operator/login
  #
  # Verifica as credenciais passadas como parâmetro do formulário,
  # e então compara-as com a database.
  #
  # Caso exista algum Operator com as mesmas credenciais, cria-se uma nova sessão.
  # O operador é redirecionado para AccessPointsController#show.
  #
  # Caso as credenciais não sejam válidas, avisa que os valores não foram
  # escritos corretamente. O usuário retorna para OperatorSessionsController#new.
  #
  # Caso as credenciais são válidas mas não tem correspondência, avisa que
  # algo está errado, mas não *o quê* (questões de segurança).
  # O usuário retorna para OperatorSessionsController#new.
  def create
    account_values = operator_params
    if authenticate_operator(account_values)
      session[:operator_id] = account_values[:user]
      redirect_to new_access_point_path, notice: "Sucesso na autenticação."
    else
      failed_login(account_values)
    end
  end

  ##
  # DELETE /operator/login
  #
  # Encerra a sessão do operador. Não recebe argumentos.
  #
  # Se o operador ainda estiver conectado a uma catraca, ela é liberada
  # (fica sem operador e volta para "Ativa") antes de sair, para não ficar presa
  # a uma sessão que não existe mais. Remove o registro da sessão e redireciona
  # para OperatorSessionsController#new com "Você saiu da conta.".
  def destroy
    Turnstile.find_by(operator_id: session[:operator_id])&.update!(operator_id: nil, operation: "Ativa")
    session.delete(:operator_id)
    redirect_to new_operator_session_path, notice: "Você saiu da conta."
  end

  private

  ##
  # Campos do formulário de login de operador que o controller aceita.
  #
  # Não recebe argumentos. Retorna os parâmetros permitidos de `params[:operator]` (`:user` e
  # `:password`); sem efeitos colaterais.
  def operator_params
    params.require(:operator).permit(:user, :password)
  end

  ##
  # Diz se a matrícula tem o formato de operador (7 dígitos).
  #
  # Recebe a matrícula digitada (`userid`). Retorna 0 quando o formato está certo e `nil` quando não
  # está; sem efeitos colaterais.
  def valid_userid(userid)
    userid =~ Account.user_format_for("operator")
  end

  ##
  # Confere a matrícula e a senha de um operador.
  #
  # Recebe os campos do formulário (`account_values`, com `:user` e `:password`). Retorna a Account do
  # operador quando a senha confere, ou `false` quando a conta não existe, não é de operador ou a senha
  # está errada. Só lê o banco.
  def authenticate_operator(account_values)
    operator = Account.find_by(user: account_values[:user], role: "operator")
    if operator
      operator.authenticate(account_values[:password])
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
