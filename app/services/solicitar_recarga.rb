# Solicita uma recarga por PIX ou cartão em modo de demonstração.
# Não faz pagamentos reais.
class SolicitarRecarga
  # Erro apresentado quando a recarga não pode ser feita.
  class Erro < StandardError; end

  # Inicia a solicitação de recarga.
  # Recebe: usuário, valor, forma de pagamento e dados do cartão.
  # Retorna: a recarga criada.
  # No banco: cria a recarga e, no cartão, aumenta o saldo.
  def self.executar(usuario:, valor:, forma_pagamento:, dados_cartao: {})
    new(
      usuario: usuario,
      valor: valor,
      forma_pagamento: forma_pagamento,
      dados_cartao: dados_cartao
    ).executar
  end

  # Guarda os dados para usar durante a solicitação.
  # Recebe: usuário, valor, forma de pagamento e dados do cartão.
  # O objeto criado será usado por .executar.
  # Não salva nada no banco.
  def initialize(usuario:, valor:, forma_pagamento:, dados_cartao:)
    @usuario = usuario
    @valor = valor
    @forma_pagamento = forma_pagamento
    @dados_cartao = dados_cartao
  end

  # Executa as validações e cria a recarga.
  # Não recebe argumentos; usa os dados guardados no objeto.
  # Retorna: a recarga criada. Lança Erro se a solicitação for inválida.
  # No banco: bloqueia o usuário e faz as alterações na mesma transação.
  def executar
    validar_solicitacao!
    @usuario.with_lock { criar_recarga! }
  rescue ValorDaRecarga::ValorInvalido => erro
    raise Erro, erro.message
  end

  private

  # Confere os dados que não dependem do saldo atual do estudante.
  # Não recebe argumentos; usa os dados guardados no objeto.
  # Retorna nil quando tudo é válido; lança Erro ou ValorInvalido se não for.
  # Guarda o valor convertido em @quantia. Não altera o banco.
  def validar_solicitacao!
    validar_ambiente!
    @quantia = ValorDaRecarga.converter(@valor)
    validar_forma_pagamento!
    validar_cartao! if @forma_pagamento == "cartao"
  end

  # Cria a recarga; deve rodar com o usuário bloqueado.
  # Não recebe argumentos.
  # Retorna a recarga criada; lança Erro se o perfil ou o limite não permitir.
  # No banco: cancela PIX vencidos e grava a recarga (e o saldo, no cartão).
  def criar_recarga!
    validar_estudante!
    cancelar_pix_vencidos!
    validar_limite!
    @usuario.recargas.create!(atributos_da_recarga)
  end

  # Permite a demonstração apenas em desenvolvimento e teste.
  # Não recebe argumentos.
  # Retorna nil quando permitido ou lança Erro.
  # Não altera o banco.
  def validar_ambiente!
    return if Rails.env.development? || Rails.env.test?

    raise Erro, "O pagamento de demonstração não está disponível neste ambiente."
  end

  # Confere se a opção escolhida é PIX ou cartão.
  # Não recebe argumentos.
  # Retorna nil quando válida ou lança Erro.
  # Não altera o banco.
  def validar_forma_pagamento!
    return if %w[pix cartao].include?(@forma_pagamento)

    raise Erro, "Selecione uma forma de pagamento"
  end

  # Confere os dados do cartão usando DadosDoCartao.
  # Não recebe argumentos.
  # Retorna nil quando válidos ou lança Erro com as mensagens encontradas.
  # Os dados do cartão ficam em memória e não são salvos no banco.
  def validar_cartao!
    cartao = DadosDoCartao.new(@dados_cartao)
    return if cartao.valid?

    raise Erro, cartao.errors.full_messages.join(" ")
  end

  # Permite recarga somente para estudante não isento.
  # Não recebe argumentos.
  # Retorna nil quando permitido ou lança Erro.
  # Não altera o banco.
  def validar_estudante!
    unless @usuario.estudante?
      raise Erro, "Acesso permitido apenas a estudantes."
    end

    if @usuario.isento?
      raise Erro, "Estudantes do grupo 1 são isentos e não podem realizar recargas."
    end
  end

  # Cancela os PIX pendentes do usuário que já venceram.
  # Não recebe argumentos.
  # Retorna: quantidade de recargas atualizadas.
  # No banco: muda a situação dessas recargas para cancelada.
  def cancelar_pix_vencidos!
    @usuario.recargas
      .where(forma_pagamento: "pix", situacao: "pendente")
      .where("expira_em <= ?", Time.current)
      .update_all(situacao: "cancelada", updated_at: Time.current)
  end

  # Confere se saldo + recargas pendentes + nova recarga passam de R$500.
  # Não recebe argumentos.
  # Retorna nil quando o total é permitido ou lança Erro.
  # Consulta as recargas no banco, sem alterá-las.
  def validar_limite!
    valor_pendente = @usuario.recargas
      .where(situacao: "pendente")
      .sum(:valor)

    return if @usuario.saldo + valor_pendente + @quantia <= 500

    raise Erro, "O valor final do seu saldo não pode exceder R$500,00"
  end

  # Junta os dados comuns da recarga com os dados de PIX ou cartão.
  # Não recebe argumentos.
  # Retorna: um Hash com os dados para criar a recarga.
  # No cartão, chama o método que aumenta o saldo.
  def atributos_da_recarga
    atributos = {
      valor: @quantia,
      forma_pagamento: @forma_pagamento,
      situacao: "pendente"
    }

    especificos = if @forma_pagamento == "pix"
      atributos_pix
    else
      atributos_cartao
    end

    atributos.merge(especificos)
  end

  # Gera o código de demonstração do PIX e seu prazo de dez minutos.
  # Não recebe argumentos.
  # Retorna: um Hash com código e vencimento.
  # Não altera o saldo nem salva a recarga.
  def atributos_pix
    {
      codigo_pix: "DEMONSTRACAO-#{SecureRandom.hex(16)}",
      expira_em: 10.minutes.from_now
    }
  end

  # Simula a aprovação do cartão.
  # Não recebe argumentos.
  # Retorna: um Hash com a situação confirmada e o horário.
  # No banco: aumenta o saldo dentro da transação da solicitação.
  def atributos_cartao
    atributos = {
      situacao: "confirmada",
      confirmada_em: Time.current
    }

    @usuario.update!(saldo: @usuario.saldo + @quantia)

    atributos
  end
end
