# Regras de cadastro de restaurantes e catracas pela administração.
#
# Restaurantes e catracas usam IDs informados pelo administrador, de 1 a 6.
# Todo restaurante precisa terminar o cadastro com ao menos uma catraca, e uma
# catraca só pode pertencer a um restaurante. Violações dessas regras lançam
# +ErroValidacao+ com a mensagem que deve ser mostrada ao administrador.
class GerenciarRestauranteCatraca
  # Erro de regra de negócio; a mensagem é exibida ao administrador.
  class ErroValidacao < StandardError; end

  # IDs aceitos para restaurantes e catracas.
  IDS_VALIDOS = (1..6).freeze

  # Campus usado quando o formulário não informa outro.
  CAMPUS_PADRAO = "UnB Darcy Ribeiro".freeze

  # Cadastra um restaurante já com a sua catraca inicial, tudo ou nada.
  #
  # Se já existir uma catraca com +catraca_codigo+, ela é associada ao novo
  # restaurante; senão, uma catraca com esse ID é criada.
  # Argumentos: +id+ do restaurante; +catraca_codigo+, ID da catraca inicial;
  # +nome+ e +campus+ opcionais (vazios usam "RU <id>" e +CAMPUS_PADRAO+).
  # Retorno: o +Restaurante+ criado.
  # Efeitos: grava restaurante e catraca em uma transação; se qualquer regra
  # falhar, lança +ErroValidacao+ e nada fica gravado.
  def self.cadastrar_com_catraca_inicial(id:, catraca_codigo:, nome: nil, campus: nil)
    Restaurante.transaction do
      restaurante = cadastrar_restaurante(id: id, nome: nome, campus: campus.presence || CAMPUS_PADRAO)
      vincular_catraca_inicial(restaurante, catraca_codigo) if catraca_codigo.present?
      validar_restaurante_com_catraca!(restaurante)
      restaurante
    end
  end

  # Cadastra um restaurante sem catracas.
  #
  # Argumentos: +id+ (1 a 6); +nome+ opcional ("RU <id>" se vazio); +campus+.
  # Retorno: o +Restaurante+ criado.
  # Efeitos: grava o restaurante; lança +ErroValidacao+ se o ID for inválido
  # ou já existir.
  def self.cadastrar_restaurante(id:, nome: nil, campus: CAMPUS_PADRAO)
    id_int = validar_id!(id)
    raise ErroValidacao, "O restaurante já existe" if Restaurante.exists?(id: id_int)

    Restaurante.create!(
      id: id_int,
      nome: nome.presence || "RU #{id_int}",
      campus: campus
    )
  end

  # Cadastra uma catraca ativa em um restaurante.
  #
  # Argumentos: +id+ (1 a 6); +restaurante+; +nome+ opcional ("Catraca <id>"
  # se vazio); +campus+, usado só se o restaurante não tiver campus.
  # Retorno: o +PontoAcesso+ criado, com identificador "CAT-<id>".
  # Efeitos: grava a catraca; lança +ErroValidacao+ se o ID for inválido ou
  # já existir.
  def self.cadastrar_catraca(id:, restaurante:, nome: nil, campus: CAMPUS_PADRAO)
    id_int = validar_id!(id)
    raise ErroValidacao, "A catraca já existe" if PontoAcesso.exists?(id: id_int)

    PontoAcesso.create!(
      id: id_int,
      restaurante: restaurante,
      identificador: "CAT-#{id_int}",
      nome: nome.presence || "Catraca #{id_int}",
      campus: restaurante.campus.presence || campus,
      status: "Ativo"
    )
  end

  # Associa uma catraca existente a um restaurante.
  #
  # Argumentos: +catraca_id+ (1 a 6) e +restaurante+.
  # Retorno: o +PontoAcesso+ associado.
  # Efeitos: altera o restaurante da catraca; lança +ErroValidacao+ se o ID
  # for inválido, se a catraca não existir ou se pertencer a outro restaurante.
  def self.associar_catraca!(catraca_id:, restaurante:)
    id_int = validar_id!(catraca_id)
    catraca = PontoAcesso.find_by(id: id_int)
    raise ErroValidacao, "A catraca informada não existe" unless catraca

    dono = catraca.restaurante_id
    raise ErroValidacao, "A catraca já está sendo utilizada" if dono.present? && dono != restaurante.id

    catraca.update!(restaurante: restaurante)
    catraca
  end

  # Garante que o restaurante tenha ao menos uma catraca.
  #
  # Argumentos: +restaurante+.
  # Retorno: nenhum relevante.
  # Efeitos: relê as catracas do banco; se não houver nenhuma, remove o
  # restaurante e lança +ErroValidacao+.
  def self.validar_restaurante_com_catraca!(restaurante)
    if restaurante.pontos_acesso.reload.empty?
      restaurante.destroy
      raise ErroValidacao, "O restaurante precisa de uma catraca"
    end
  end

  # Confere se um ID informado é um número inteiro de 1 a 6.
  #
  # Argumentos: +id+, texto ou número; espaços nas pontas são ignorados.
  # Retorno: o ID como Integer.
  # Efeitos: lança +ErroValidacao+ ("O ID é inválido") se não for válido.
  def self.validar_id!(id)
    texto = id.to_s.strip
    numero = texto.to_i
    raise ErroValidacao, "O ID é inválido" unless texto.match?(/\A\d+\z/) && IDS_VALIDOS.include?(numero)

    numero
  end

  # Liga a catraca inicial a um restaurante recém-criado.
  #
  # Argumentos: +restaurante+ e +catraca_codigo+ informado no formulário.
  # Retorno: o +PontoAcesso+ associado ou criado.
  # Efeitos: associa a catraca existente com esse número ou cria uma nova;
  # lança +ErroValidacao+ nas mesmas situações de +associar_catraca!+ e
  # +cadastrar_catraca+.
  def self.vincular_catraca_inicial(restaurante, catraca_codigo)
    catraca = PontoAcesso.find_by(id: catraca_codigo.to_s.strip.to_i)
    if catraca
      associar_catraca!(catraca_id: catraca.id, restaurante: restaurante)
    else
      cadastrar_catraca(id: catraca_codigo, restaurante: restaurante)
    end
  end
  private_class_method :vincular_catraca_inicial
end
