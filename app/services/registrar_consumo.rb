# Registra o consumo de uma refeição liberada na catraca e debita o saldo.
#
# É idempotente pela +referencia+: repetir a mesma passagem com os mesmos dados
# devolve o consumo já existente sem debitar de novo.
class RegistrarConsumo
  # Erro de regra de negócio do consumo; a mensagem é exibível ao usuário.
  class Erro < StandardError; end

  # Valor em reais com até duas casas decimais, separado por ponto.
  FORMATO_VALOR = /\A\d+(?:\.\d{1,2})?\z/

  # Ponto de entrada do serviço.
  #
  # Argumentos: +usuario+ (User estudante), +restaurante+ (nome),
  # +valor+ (texto ou número, ex.: "2.50"), +referencia+ única da passagem e
  # +ocorrido_em+ (padrão: agora).
  # Retorno: o +Consumo+ criado ou o já existente para a mesma referência.
  # Efeitos: cria o consumo e reduz o saldo do estudante.
  # Lança +Erro+ se o valor, a referência, o perfil, a isenção ou o saldo
  # forem inválidos.
  def self.executar(usuario:, restaurante:, valor:, referencia:, ocorrido_em: Time.current)
    new(
      usuario: usuario,
      restaurante: restaurante,
      valor: valor,
      referencia: referencia,
      ocorrido_em: ocorrido_em
    ).executar
  end

  # Guarda os dados do consumo.
  #
  # Argumentos: os mesmos de RegistrarConsumo.executar, todos obrigatórios.
  # Retorno: a instância do serviço.
  # Efeitos: nenhum.
  def initialize(usuario:, restaurante:, valor:, referencia:, ocorrido_em:)
    @usuario = usuario
    @restaurante = restaurante
    @valor = valor
    @referencia = referencia
    @ocorrido_em = ocorrido_em
  end

  # Valida os dados e registra o consumo.
  #
  # Argumentos: nenhum.
  # Retorno: o +Consumo+ novo ou o repetido.
  # Efeitos: bloqueia a linha do usuário, grava o consumo e atualiza o saldo.
  # Lança +Erro+ quando alguma regra é violada.
  def executar
    quantia = converter_valor
    validar_referencia!

    usuario.with_lock do
      validar_usuario!(quantia)
      consumo_repetido(quantia) || debitar(quantia)
    end
  end

  private

  # Dados do consumo recebidos no construtor.
  attr_reader :usuario, :restaurante, :valor, :referencia, :ocorrido_em

  # Converte o valor informado em BigDecimal.
  #
  # Argumentos: nenhum.
  # Retorno: a quantia (BigDecimal).
  # Efeitos: lança +Erro+ se o texto não estiver no FORMATO_VALOR.
  def converter_valor
    texto = valor.to_s
    raise Erro, "Informe um valor de consumo válido." unless texto.match?(FORMATO_VALOR)

    BigDecimal(texto)
  end

  # Exige uma referência de passagem preenchida.
  #
  # Argumentos: nenhum.
  # Retorno: +nil+.
  # Efeitos: lança +Erro+ se a referência estiver vazia.
  def validar_referencia!
    raise Erro, "Informe a referência da passagem." if referencia.to_s.strip.empty?
  end

  # Confere o perfil e a isenção do usuário.
  #
  # Argumento: +quantia+ (BigDecimal) a debitar.
  # Retorno: +nil+.
  # Efeitos: lança +Erro+ se não for estudante ou se um isento for cobrado.
  def validar_usuario!(quantia)
    raise Erro, "O consumo deve pertencer a um estudante." unless usuario.estudante?
    return unless usuario.isento? && !quantia.zero?

    raise Erro, "Estudantes do grupo 1 devem ter consumo sem cobrança."
  end

  # Recupera o consumo já registrado com a mesma referência.
  #
  # Argumento: +quantia+ (BigDecimal) esperada.
  # Retorno: o +Consumo+ existente ou +nil+ se a referência é nova.
  # Efeitos: lança +Erro+ se a referência já foi usada com outros dados.
  def consumo_repetido(quantia)
    existente = Consumo.find_by(referencia: referencia)
    return unless existente
    unless existente.corresponde_a?(usuario: usuario, restaurante: restaurante, valor: quantia)
      raise Erro, "Referência de passagem já utilizada."
    end

    existente
  end

  # Cria o consumo e desconta a quantia do saldo.
  #
  # Argumento: +quantia+ (BigDecimal).
  # Retorno: o +Consumo+ criado.
  # Efeitos: grava o consumo e atualiza o saldo; lança +Erro+ se o saldo
  # for insuficiente.
  def debitar(quantia)
    raise Erro, "Saldo insuficiente" unless usuario.saldo_suficiente?(quantia)

    consumo = usuario.consumos.create!(
      restaurante: restaurante,
      valor_debitado: quantia,
      ocorrido_em: ocorrido_em,
      referencia: referencia
    )
    usuario.debitar!(quantia)
    consumo
  end
end
