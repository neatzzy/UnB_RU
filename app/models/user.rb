# Representa um usuario do sistema UnB RU (estudante, funcionario ou administrador).
class User < ApplicationRecord
  has_secure_password

  # Permite usar tanto :nome (MER) quanto :name (Issue #1 e specs existentes)
  alias_attribute :name, :nome

  # Perfis de acesso permitidos para usuarios do sistema.
  PERFIS = %w[estudante funcionario administrador].freeze

  has_many :accesses, dependent: :nullify
  has_many :recargas, dependent: :destroy
  
  validates :name, presence: true
  validates :perfil, presence: true, inclusion: { in: PERFIS }
  validates :matricula, presence: true, uniqueness: { message: 'já cadastrada' }
  validates :saldo, numericality: { greater_than_or_equal_to: 0 }

  # Estudantes: 9 dígitos (UnB)
  validates :matricula,
            format: { with: /\A\d{9}\z/, message: 'inválida', allow_blank: true },
            if: -> { perfil == 'estudante' }

  # Funcionários e administradores: 7 dígitos (SIAPE)
  validates :matricula,
            format: { with: /\A\d{7}\z/, message: 'inválida', allow_blank: true },
            if: :operador_autorizado?

  validate :matricula_must_not_be_repeated_digit

  # Verifica se o usuario possui perfil autorizado a operar o terminal.
  # args: nenhum.
  # retorna: Boolean (true para funcionario ou administrador, false caso contrario).
  # efeito: nenhum.
  def operador_autorizado?
    %w[funcionario administrador].include?(perfil)
  end

  private

  def matricula_must_not_be_repeated_digit
    return if matricula.blank?

    # Bloqueia sequências totalmente repetidas de qualquer tamanho (ex: 1111111 ou 111111111)
    return unless matricula.match?(/\A(\d)\1+\z/)

    errors.add(:matricula, 'inválida')
  end
end
