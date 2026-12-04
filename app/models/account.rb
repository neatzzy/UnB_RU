##
# Conta de acesso ao sistema: admin, operador ou estudante.
#
# Guarda a matrícula (`user`), o nome, o cargo (`role`) e a senha criptografada.
# A matrícula identifica a conta no login e na sessão. Conta de estudante ganha
# automaticamente um Student, que guarda o saldo e os lançamentos.
class Account < ApplicationRecord
  # Admin e operador: 7 dígitos quaisquer.
  STAFF_USER_FORMAT = /\A\d{7}\z/
  # Estudante: AA SS DDDDD (ano 00–26, semestre 10 ou 20, 5 dígitos).
  STUDENT_USER_FORMAT = /\A(?:[01]\d|2[0-6])(?:10|20)\d{5}\z/

  has_secure_password validations: false
  has_one :student, foreign_key: :user, inverse_of: :account
  after_create :create_student, if: -> { role == "student" }

  validates :user, presence: { message: "Matrícula não pode ser vazia." }
  validates :name, presence: { message: "Nome não pode ser vazio." }
  validates :role, presence: { message: "Cargo não pode ser vazio." }
  validates :user, uniqueness: { message: "Matrícula já registrada." }
  validates :role, inclusion: { in: %w[admin operator student], message: "Cargo deve ser admin, operator ou student." }
  validates :user, format: { with: STAFF_USER_FORMAT, message: "Matrícula inválida." }, if: -> { role.in?(%w[admin operator]) }
  validates :user, format: { with: STUDENT_USER_FORMAT, message: "Matrícula inválida." }, if: -> { role == "student" }
  validates :password, length: { minimum: 8, too_short: "Senha deve ter 8 ou mais caracteres." }
  validates :password, presence: { message: "Senha não pode ser vazia." }

  ##
  # Informa o formato de matrícula aceito para um cargo.
  #
  # Recebe `role`, o cargo (`"admin"`, `"operator"` ou `"student"`).
  # Retorna uma Regexp. Há dois retornos possíveis:
  # - STUDENT_USER_FORMAT, quando `role` é `"student"`;
  # - STAFF_USER_FORMAT para qualquer outro valor (admin, operador ou cargo desconhecido).
  #
  # Não tem efeitos colaterais. É usado nos controllers de login para validar a
  # matrícula antes de consultar o banco.
  def self.user_format_for(role)
    role == "student" ? STUDENT_USER_FORMAT : STAFF_USER_FORMAT
  end

  ##
  # Cria o Student ligado a uma conta de estudante recém-criada.
  #
  # Não recebe argumentos: usa a matrícula (`user`) da própria conta. É chamado
  # pelo callback `after_create`, só quando `role` é `"student"`.
  #
  # O valor de retorno não é usado.
  #
  # Efeitos colaterais: grava no banco um Student com a mesma matrícula e saldo
  # zero. Se o Student não puder ser salvo, levanta `RuntimeError`, o que
  # desfaz a criação da conta, porque o callback roda na mesma transação.
  def create_student
    student_new = Student.create(user: user, balance_cents: 0)
    raise "Couldn't create account." unless student_new.save
  end
end
