# Controller para a autenticação de Student. É responsável tanto pelo
# login quanto signup, transmitindo tais ações para o model correspondente.
class StudentSessionsController < ApplicationController
  include Authentication
  before_action :require_no_student, only: %i[new create signup newacc]

  ##
  # GET /student/login
  #
  # Chamado durante o processo, mas não realiza nada.
  def new
  end

  ##
  # POST /student/login
  #
  # Verifica as credenciais passadas como parâmetro do formulário,
  # e então compara-as com a database.
  #
  # Caso exista algum Student com as mesmas credenciais, cria-se uma nova sessão.
  # O estudante é redirecionado para StudentPortalController#show.
  #
  # Caso as credenciais não sejam válidas, avisa que os valores não foram
  # escritos corretamente. O usuário retorna para StudentSessionsController#new.
  #
  # Caso as credenciais são válidas mas não tem correspondência, avisa que
  # algo está errado, mas não *o quê* (questões de segurança).
  # O usuário retorna para StudentSessionsController#new.
  def create
    account_values = student_params
    if authenticate_student(account_values)
      session[:student_id] = account_values[:user]
      redirect_to student_portal_path, notice: "Sucesso na autenticação."
    else
      failed_login(account_values)
    end
  end

  ##
  # GET /student/signup
  #
  # Chamado durante o processo, mas não realiza nada.
  def signup
  end

  ##
  # POST /student/login
  #
  # Verifica as informações passadas pelo formulário e tenta
  # registrar um novo Student.
  #
  # Em sucesso, o Student é salvo na database, e já é adicionado como
  # a sessão atual. O usuário é redirecionado para StudentPortalController#show.
  #
  # Em falha, o Student não é salvo na database. Os erros são mostrados.
  # O usuário retorna para StudentSessionsController#new.
  def newacc
    result, student = create_new_student(params)
    if result
      session[:student_id] = student.id
      redirect_to student_portal_path, notice: "Sucesso no cadastro."
    else
      flash.now[:alert] = student.errors.map { |erro| erro.message }
      render :signup, status: :unprocessable_entity
    end
  end

  ##
  # DELETE /student/login
  #
  # Encerra a sessão do estudante. Não recebe argumentos.
  #
  # Remove o registro da sessão e redireciona para
  # StudentSessionsController#new com "Você saiu da conta.".
  def destroy
    session.delete(:student_id)
    redirect_to new_student_session_path, notice: "Você saiu da conta."
  end

  private

  ##
  # Tenta criar a conta de um estudante novo com os dados do cadastro.
  #
  # Recebe os campos do formulário (`params`, com `:student_user`, `:student_name` e
  # `:student_password`). Retorna um array com dois valores: `true` ou `false` (se salvou) e a Account,
  # que traz os erros quando não salva. Quando salva, grava a conta e o perfil de estudante no banco.
  def create_new_student(params)
    student = Account.new(user: params[:student_user], name: params[:student_name], role: "student", password: params[:student_password])
    [ student.save, student ]
  end

  ##
  # Campos do formulário de login de estudante que o controller aceita.
  #
  # Não recebe argumentos. Retorna os parâmetros permitidos de `params[:student]` (`:user` e
  # `:password`); sem efeitos colaterais.
  def student_params
    params.require(:student).permit(:user, :password)
  end

  ##
  # Diz se a matrícula tem o formato de estudante (AA SS DDDDD, por exemplo 232012345).
  #
  # Recebe a matrícula digitada (`userid`). Retorna 0 quando o formato está certo e `nil` quando não
  # está; sem efeitos colaterais.
  def valid_userid(userid)
    userid =~ Account.user_format_for("student")
  end

  ##
  # Confere a matrícula e a senha de um estudante.
  #
  # Recebe os campos do formulário (`account_values`, com `:user` e `:password`). Retorna a Account do
  # estudante quando a senha confere, ou `false` quando a conta não existe, não é de estudante ou a
  # senha está errada. Só lê o banco.
  def authenticate_student(account_values)
    student = Account.find_by(user: account_values[:user], role: "student")
    if student
      student.authenticate(account_values[:password])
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
