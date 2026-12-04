# Representa estudantes, funcionários e administradores do RU.
class User < ApplicationRecord
  has_secure_password

  has_many :recargas, dependent: :restrict_with_exception

  has_many :consumos, dependent: :restrict_with_exception
  has_many :inscricoes_fastpass, class_name: "InscricaoFastpass", dependent: :restrict_with_exception

  # Perfis de acesso aceitos: estudante, funcionário comum e administrador.
  ROLES = %w[estudante funcionario administrador].freeze

  #  grupos de pagamento da parte 2
  GRUPOS_PAGAMENTO = {
    isento: "1",
    estudante_pagante: "2",
    visitante: "3"
  }.freeze

  validates :saldo, numericality: {
    greater_than_or_equal_to: 0,
    less_than_or_equal_to: 500
  }

  validates :grupo_pagamento, inclusion: {
    in: GRUPOS_PAGAMENTO.values
  }
  # grupos de pagamento da parte 2

  validates :nome, presence: { message: "nome completo é obrigatório" }
  validates :role, inclusion: { in: ROLES }
  validates :matricula, presence: { message: "matrícula é obrigatória" }, if: :estudante?
  validates :matricula, uniqueness: { message: "Matricula já existente" }, allow_blank: true
  validates :password_confirmation, presence: { message: "confirmação de senha é obrigatória" }, if: -> { estudante? && new_record? }
  validates :siape, uniqueness: true, allow_blank: true
  validates :siape, format: { with: /\A\d{6}-\d\z/, message: "deve ter o formato 123456-7" }, allow_blank: true
  validates :sigaa, uniqueness: true, allow_blank: true
  validate :identificadores_nao_pertencem_a_outra_conta
  validate :validar_matricula_estudantil, if: :estudante?
  validate :validar_senha_estudantil, if: -> { estudante? && (new_record? || password.present?) }

  # Retorna verdadeiro quando a conta tem perfil de estudante.
  def estudante? = role == "estudante"
  # Retorna verdadeiro quando a conta tem perfil de funcionário.
  def funcionario? = role == "funcionario"
  # Retorna verdadeiro quando a conta tem perfil de administrador.
  def administrador? = role == "administrador"
  # Retorna verdadeiro quando o perfil pode acessar a área institucional.
  def operador? = funcionario? || role == "administrador"

  # verificação de isenção da parte 2
  # Retorna verdadeiro se o grupo de pagamento dispensa cobrança.
  def isento?
    grupo_pagamento == GRUPOS_PAGAMENTO[:isento]
  end
  # verificação de isenção da parte 2

  # Indica se o saldo cobre uma quantia.
  #
  # Argumento: +quantia+ (BigDecimal) a debitar.
  # Retorno: +true+ se o saldo é igual ou maior que a quantia.
  # Efeitos: nenhum.
  def saldo_suficiente?(quantia)
    saldo >= quantia
  end

  # Desconta uma quantia do saldo e salva.
  #
  # Argumento: +quantia+ (BigDecimal).
  # Retorno: +true+ ao salvar.
  # Efeitos: altera o saldo no banco; lança +ActiveRecord::RecordInvalid+ se o
  # saldo ficaria negativo.
  def debitar!(quantia)
    update!(saldo: saldo - quantia)
  end

  # Busca uma única conta institucional pelo SIAPE ou SIGAA e verifica sua senha.
  # Argumentos: +identificador+ é SIAPE/SIGAA; +senha+ é a credencial informada.
  # Retorno: conta autenticada ou +nil+ se faltar dado, houver ambiguidade ou erro.
  # Efeitos: consulta o banco, sem alterar a conta nem criar sessão.
  def self.autenticar_funcionario(identificador, senha)
    return nil if identificador.blank? || senha.blank?

    candidatos = where(role: %w[funcionario administrador])
      .where("siape = :identificador OR sigaa = :identificador", identificador: identificador)
      .to_a
    return nil unless candidatos.one?

    candidatos.first.authenticate(senha) || nil
  end

  private

  # Impede que SIAPE e SIGAA de contas distintas usem o mesmo identificador.
  # Argumentos: lê os atributos da conta atual. Retorno: coleção de erros.
  # Efeitos: consulta outras contas e adiciona erros de validação quando preciso.
  def identificadores_nao_pertencem_a_outra_conta
    outras_contas = User.where.not(id: id)
    conferir_identificador(outras_contas, :siape, :sigaa, "já está cadastrado como usuário SIGAA em outra conta")
    conferir_identificador(outras_contas, :sigaa, :siape, "já está cadastrado como matrícula SIAPE em outra conta")
  end

  # Confere se o valor de um identificador já é usado no outro campo por
  # outra conta.
  # Argumentos: +outras_contas+ (relação sem a conta atual), +campo+ desta
  # conta, +campo_alheio+ a consultar e +mensagem+ do erro.
  # Retorno: nenhum relevante.
  # Efeitos: consulta o banco e adiciona o erro em +campo+ quando há conflito.
  def conferir_identificador(outras_contas, campo, campo_alheio, mensagem)
    valor = public_send(campo)
    errors.add(campo, mensagem) if valor.present? && outras_contas.exists?(campo_alheio => valor)
  end

  # Valida os dígitos, o semestre e o ano da matrícula estudantil.
  # Argumentos: lê +matricula+. Retorno: erros de validação ou +nil+.
  # Efeitos: não persiste dados; acrescenta erros quando alguma regra falha.
  def validar_matricula_estudantil
    return if matricula.blank?
    return unless matricula_numerica? && matricula_com_nove_digitos?

    validar_semestre_matricula
    validar_ano_matricula
  end

  # Verifica se a matrícula contém somente dígitos.
  # Retorno: booleano; acrescenta o erro correspondente quando inválida.
  def matricula_numerica?
    return true if matricula.match?(/\A\d+\z/)

    errors.add(:matricula, "deve conter apenas dígitos numéricos")
    false
  end

  # Verifica o comprimento obrigatório da matrícula.
  # Retorno: booleano; acrescenta o erro correspondente quando inválida.
  def matricula_com_nove_digitos?
    return true if matricula.length == 9

    errors.add(:matricula, "deve ter exatamente 9 dígitos")
    false
  end

  # Aceita apenas os semestres 1 e 2 no terceiro dígito.
  # Retorno: resultado da validação; acrescenta erro quando necessário.
  def validar_semestre_matricula
    errors.add(:matricula, "deve indicar o semestre 1 ou 2") unless %w[1 2].include?(matricula[2])
  end

  # Impede matrículas cujo ano inicial está no futuro.
  # Retorno: resultado da validação; acrescenta erro quando necessário.
  def validar_ano_matricula
    ano = matricula[0, 2].to_i
    ano_atual = Date.current.year % 100
    errors.add(:matricula, "não pode indicar um ano futuro") if ano > ano_atual
  end

  # Valida presença e requisitos de força da senha de estudante.
  # Retorno: erros de validação ou +nil+; não altera dados persistidos.
  def validar_senha_estudantil
    if password.blank?
      errors.add(:password, "senha é obrigatória")
      return
    end

    regras_senha_estudantil.each do |mensagem, valido|
      errors.add(:password, mensagem) unless valido
    end
  end

  # Avalia comprimento e classes de caracteres da senha.
  # Retorno: hash que associa cada mensagem de erro a um booleano.
  # Efeitos: nenhum; apenas lê a senha em memória.
  def regras_senha_estudantil
    {
      "deve ter pelo menos 8 caracteres" => password.length >= 8,
      "deve conter uma letra maiúscula" => password.match?(/[A-Z]/),
      "deve conter uma letra minúscula" => password.match?(/[a-z]/),
      "deve conter um dígito numérico" => password.match?(/\d/),
      "deve conter um caractere especial" => password.match?(/[^[:alnum:]]/)
    }
  end
end
