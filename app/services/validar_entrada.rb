# Valida a entrada de um estudante em um ponto de acesso (catraca).
#
# Cada tentativa gera um registro de +Acesso+, liberado ou bloqueado com o
# motivo. Na entrada liberada, o valor da refeição é debitado por meio de
# +RegistrarConsumo+ dentro da mesma transação.
class ValidarEntrada
  # Preço cobrado do estudante pagante por refeição.
  VALOR_REFEICAO = BigDecimal("2.50")

  # Ponto de entrada do serviço.
  #
  # Argumentos: +matricula+ digitada na catraca; +ponto_acesso+ onde ocorreu a
  # tentativa; +ocorrido_em+ (padrão: agora); +refeicao+ (padrão: deduzida do
  # horário); +valor_refeicao+ (padrão: VALOR_REFEICAO).
  # Retorno: o +Acesso+ criado, com resultado "Liberado" ou "Bloqueado".
  # Efeitos: grava o acesso; na liberação, cria o consumo e debita o saldo.
  # Lança +RegistrarConsumo::Erro+ se o débito falhar, desfazendo o acesso.
  def self.executar(matricula:, ponto_acesso:, ocorrido_em: Time.current,
    refeicao: refeicao_atual(ocorrido_em), valor_refeicao: VALOR_REFEICAO)
    new(
      matricula: matricula,
      ponto_acesso: ponto_acesso,
      ocorrido_em: ocorrido_em,
      refeicao: refeicao,
      valor_refeicao: valor_refeicao
    ).executar
  end

  # Deduz a refeição servida em um horário.
  #
  # Argumento: +horario+ (Time) da tentativa.
  # Retorno: "Café" antes das 10h, "Almoço" até as 16h e "Jantar" depois.
  # Efeitos: nenhum.
  def self.refeicao_atual(horario)
    case horario.hour
    when 0...10 then "Café"
    when 10...16 then "Almoço"
    else "Jantar"
    end
  end

  # Guarda os dados da tentativa já normalizados.
  #
  # Argumentos: os mesmos de ValidarEntrada.executar, todos obrigatórios.
  # Retorno: a instância do serviço.
  # Efeitos: nenhum; remove espaços da matrícula e converte o valor em BigDecimal.
  def initialize(matricula:, ponto_acesso:, ocorrido_em:, refeicao:, valor_refeicao:)
    @matricula = matricula.to_s.strip
    @ponto_acesso = ponto_acesso
    @ocorrido_em = ocorrido_em
    @refeicao = refeicao
    @valor_refeicao = BigDecimal(valor_refeicao.to_s)
  end

  # Executa a validação completa da tentativa.
  #
  # Argumentos: nenhum (usa os dados recebidos no construtor).
  # Retorno: +Acesso+ bloqueado (ponto inativo, matrícula inexistente ou
  # impedimento do estudante) ou +Acesso+ liberado.
  # Efeitos: grava o acesso; bloqueia a linha do estudante enquanto decide,
  # para que duas catracas não debitem a mesma refeição.
  def executar
    return bloquear("Ponto de acesso inativo") unless ponto_acesso.ativo?

    estudante = User.find_by(role: "estudante", matricula: matricula)
    return bloquear("Matrícula não encontrada") unless estudante

    estudante.with_lock { decidir(estudante) }
  end

  private

  # Dados da tentativa recebidos no construtor.
  attr_reader :matricula, :ponto_acesso, :ocorrido_em, :refeicao, :valor_refeicao

  # Libera ou bloqueia um estudante já identificado.
  #
  # Argumento: +estudante+ (User) encontrado pela matrícula.
  # Retorno: o +Acesso+ criado.
  # Efeitos: grava o acesso e, se liberado, registra o consumo.
  def decidir(estudante)
    valor = valor_para(estudante)
    motivo = impedimento(estudante, valor)
    motivo ? bloquear(motivo, estudante) : liberar(estudante, valor)
  end

  # Calcula quanto o estudante paga pela refeição.
  #
  # Argumento: +estudante+ (User).
  # Retorno: zero para isentos; caso contrário, +valor_refeicao+.
  # Efeitos: nenhum.
  def valor_para(estudante)
    estudante.isento? ? BigDecimal("0") : valor_refeicao
  end

  # Procura o primeiro motivo que impede a entrada, na ordem das regras.
  #
  # Argumentos: +estudante+ (User) e +valor+ (BigDecimal) a debitar.
  # Retorno: texto do motivo do bloqueio ou +nil+ quando a entrada é permitida.
  # Efeitos: apenas consultas ao banco.
  def impedimento(estudante, valor)
    return "Entrada já registrada para este turno" if entrada_anterior?(estudante)

    motivo_fastpass = impedimento_fastpass(estudante) if ponto_acesso.fastpass?
    motivo_fastpass || ("Saldo insuficiente" unless estudante.saldo_suficiente?(valor))
  end

  # Verifica se o estudante já entrou na mesma refeição do dia.
  #
  # Argumento: +estudante+ (User).
  # Retorno: +true+ se existe acesso liberado no mesmo turno; senão +false+.
  # Efeitos: apenas consulta.
  def entrada_anterior?(estudante)
    Acesso.where(user: estudante, resultado: "Liberado", refeicao: refeicao,
      ocorrido_em: ocorrido_em.all_day).exists?
  end

  # Aplica as regras da catraca FastPass.
  #
  # Argumento: +estudante+ (User).
  # Retorno: +nil+ se o estudante foi sorteado e está dentro da faixa; senão o
  # motivo (sorteio não concluído, não sorteado ou fora da faixa).
  # Efeitos: apenas consultas.
  def impedimento_fastpass(estudante)
    turno = turno_fastpass
    return "Resultado do FastPass indisponível" unless turno&.sorteio_concluido_em?

    inscricao = estudante.inscricoes_fastpass.find_by(turno_fastpass: turno)
    return "Estudante não sorteado para o FastPass" unless inscricao&.sorteado?

    "Fora da faixa FastPass sorteada" unless dentro_da_faixa?(inscricao.faixa_fastpass)
  end

  # Busca o turno FastPass da refeição e da data da tentativa.
  #
  # Argumentos: nenhum.
  # Retorno: +TurnoFastpass+ correspondente ou +nil+.
  # Efeitos: apenas consulta.
  def turno_fastpass
    tipo_turno = refeicao == "Café" ? "Café da Manhã" : refeicao
    TurnoFastpass.find_by(data: ocorrido_em.to_date, tipo_refeicao: tipo_turno)
  end

  # Confere se o horário da tentativa está dentro da faixa sorteada.
  #
  # Argumento: +faixa+ (FaixaFastpass) do estudante.
  # Retorno: +true+ se o minuto da tentativa está na faixa (fim exclusivo).
  # Efeitos: nenhum.
  def dentro_da_faixa?(faixa)
    minutos = (ocorrido_em.hour * 60) + ocorrido_em.min
    (faixa.inicio_minutos...faixa.fim_minutos).cover?(minutos)
  end

  # Registra uma entrada liberada e debita a refeição.
  #
  # Argumentos: +estudante+ (User) e +valor+ (BigDecimal) a debitar.
  # Retorno: o +Acesso+ liberado.
  # Efeitos: grava acesso e consumo e reduz o saldo; se o consumo falhar, a
  # exceção desfaz a transação inteira.
  def liberar(estudante, valor)
    acesso = registrar("Liberado", estudante, valor)
    RegistrarConsumo.executar(
      usuario: estudante,
      restaurante: ponto_acesso.restaurante.nome,
      valor: valor.to_s("F"),
      ocorrido_em: ocorrido_em,
      referencia: "acesso-#{acesso.id}"
    )
    acesso
  end

  # Registra uma tentativa bloqueada, sem débito.
  #
  # Argumentos: +motivo+ (String) e, se identificado, +estudante+ (User).
  # Retorno: o +Acesso+ bloqueado.
  # Efeitos: grava o acesso no banco.
  def bloquear(motivo, estudante = nil)
    registrar("Bloqueado", estudante, 0, motivo)
  end

  # Cria o registro de acesso no ponto da catraca.
  #
  # Argumentos: +resultado+ ("Liberado"/"Bloqueado"), +estudante+ (User ou
  # +nil+), +valor+ debitado e +motivo+ opcional.
  # Retorno: o +Acesso+ salvo.
  # Efeitos: grava no banco; lança erro de validação se os dados forem inválidos.
  def registrar(resultado, estudante, valor, motivo = nil)
    ponto_acesso.acessos.create!(
      user: estudante,
      matricula: matricula,
      ocorrido_em: ocorrido_em,
      refeicao: refeicao,
      resultado: resultado,
      motivo: motivo,
      valor_debitado: valor
    )
  end
end
