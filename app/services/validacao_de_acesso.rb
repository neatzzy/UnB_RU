# Fluxo único da leitura de catraca, no modo comum e no FastPass (#6 e #15): decide, registra,
# debita e manda o comando. Cada leitura tem uma chave; repetir a chave repete o resultado sem
# novo débito.
class ValidacaoDeAcesso
  # A chave já foi usada por outra leitura (outra catraca, outro aluno ou outro modo).
  class EventoIncompativel < StandardError; end

  # Modos de validação aceitos.
  MODOS = %w[FastPass Comum].freeze

  # Processa uma leitura. Se outra requisição gravar a mesma chave ao mesmo tempo, tenta de novo
  # para ler o evento já gravado.
  #
  # Argumentos:: +catraca+; +matricula+, a matrícula ou o QR Code lido; +chave+, a chave da leitura;
  #              +modo+ (opcional, "FastPass" ou "Comum"); +agora+ (opcional, o momento da leitura);
  #              +dispositivo+ (opcional, o adaptador de catraca).
  # Retorno:: o ProcessamentoAcesso da leitura. Modo inválido ou chave vazia levanta ArgumentError;
  #           chave de outra leitura levanta EventoIncompativel.
  # Efeitos colaterais:: na primeira vez que a chave aparece, grava a decisão e, com aluno
  #                      identificado, o histórico; liberada, debita o saldo e cria a Transacao.
  #                      Sempre tenta mandar o comando à catraca.
  def self.processar!(catraca:, matricula:, chave:, modo: "FastPass", agora: Time.current, dispositivo: Catracas.dispositivo)
    new(catraca: catraca, matricula: matricula, chave: chave, modo: modo, agora: agora, dispositivo: dispositivo).processar!
  rescue ActiveRecord::RecordNotUnique
    # Outra requisição concorrente gravou a mesma chave de idempotência antes desta transação:
    # reexecuta o fluxo, com uma instância nova, para carregar o evento persistido e verificar compatibilidade.
    retry
  end

  # Guarda os dados da leitura.
  #
  # Argumentos:: os mesmos de ::processar!, todos obrigatórios aqui: +catraca+, +matricula+,
  #              +chave+, +modo+, +agora+ e +dispositivo+.
  # Retorno:: a nova instância.
  # Efeitos colaterais:: nenhum.
  def initialize(catraca:, matricula:, chave:, modo:, agora:, dispositivo:)
    @catraca = catraca
    @codigo = matricula.to_s.strip
    @chave = chave
    @modo = modo
    @agora = agora
    @dispositivo = dispositivo
  end

  # Processa a leitura (ver ::processar!).
  #
  # Argumentos:: nenhum.
  # Retorno:: o ProcessamentoAcesso da leitura.
  # Efeitos colaterais:: os de ::processar!.
  def processar!
    validar_argumentos!
    evento = ProcessamentoAcesso.find_by(chave: @chave) || registrar_decisao
    garantir_compatibilidade!(evento)
    evento.enviar_comando!(dispositivo: @dispositivo)
    evento
  end

  private

  # Confere o modo e a chave e põe o momento da leitura no fuso do sistema.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum. Modo inválido ou chave vazia levanta ArgumentError.
  # Efeitos colaterais:: nenhum.
  def validar_argumentos!
    raise ArgumentError, "Modo inválido" unless MODOS.include?(@modo)
    raise ArgumentError, "Chave obrigatória" if @chave.blank?

    @agora = @agora.in_time_zone
  end

  # Decide a leitura numa transação, com lock no aluno e na catraca, para duas leituras
  # simultâneas não debitarem nem liberarem duas vezes.
  #
  # Argumentos:: nenhum.
  # Retorno:: o ProcessamentoAcesso criado.
  # Efeitos colaterais:: grava a decisão e o histórico; liberada, debita o saldo e cria a transação.
  def registrar_decisao
    ProcessamentoAcesso.transaction do
      # Lock pessimista no aluno e na catraca evita corrida entre duas leituras simultâneas
      # (duplo débito de saldo ou dupla liberação no mesmo ponto de acesso).
      aluno&.lock!
      @catraca.lock!
      evento = criar_evento
      registrar_historico(evento) if aluno
      debitar!(evento) if evento.liberado?
      evento
    end
  end

  # Grava a decisão da leitura com o motivo.
  #
  # Argumentos:: nenhum.
  # Retorno:: o ProcessamentoAcesso criado.
  # Efeitos colaterais:: grava o ProcessamentoAcesso.
  def criar_evento
    motivo = motivo_do_bloqueio
    ProcessamentoAcesso.create!(chave: @chave, catraca: @catraca, aluno: aluno, matricula: matricula_esperada,
      modo: @modo, data_hora: @agora, liberado: motivo.nil?, motivo: motivo || "Validação concluída")
  end

  # Primeiro motivo que impede a passagem, nesta ordem: catraca offline, dispositivo indisponível,
  # aluno não encontrado, fora do turno, regras do FastPass e saldo insuficiente.
  #
  # Argumentos:: nenhum.
  # Retorno:: String, ou +nil+ quando a passagem é liberada.
  # Efeitos colaterais:: nenhum.
  def motivo_do_bloqueio
    return "Catraca offline" unless @catraca.online?
    return "Dispositivo de catraca indisponível" unless @dispositivo.disponivel?
    return "Aluno não encontrado" unless aluno
    return "Fora do turno de refeição" unless turno

    motivo_do_fastpass || ("Saldo insuficiente" if aluno.saldo < tarifa)
  end

  # Motivo de bloqueio do FastPass, só no modo FastPass (RegraFastpass).
  #
  # Argumentos:: nenhum.
  # Retorno:: String, ou +nil+.
  # Efeitos colaterais:: nenhum.
  def motivo_do_fastpass
    return unless @modo == "FastPass"

    RegraFastpass.motivo_bloqueio(aluno: aluno, catraca: @catraca, turno: turno, agora: @agora)
  end

  # Grava a leitura em +historicos_catraca+, na mesma transação da decisão. O histórico local (#7)
  # e o relatório global (#9) leem estes campos direto.
  #
  # Argumentos:: +evento+, o ProcessamentoAcesso da leitura.
  # Retorno:: nenhum.
  # Efeitos colaterais:: grava o HistoricoCatraca e liga o evento a ele.
  def registrar_historico(evento)
    historico = @catraca.historicos_catraca.create!(aluno: aluno, data_hora: @agora, modo_validacao: @modo,
      status: evento.liberado? ? "Liberado" : "Bloqueado", tarifa: tarifa_cobrada(evento), motivo: evento.motivo)
    evento.update!(historico_catraca: historico)
  end

  # Tarifa gravada no histórico.
  #
  # Argumentos:: +evento+, o ProcessamentoAcesso da leitura.
  # Retorno:: a tarifa do turno se liberada, 0 se bloqueada.
  # Efeitos colaterais:: nenhum.
  def tarifa_cobrada(evento) = evento.liberado? ? tarifa : 0

  # Debita a refeição.
  #
  # Argumentos:: +evento+, o ProcessamentoAcesso liberado.
  # Retorno:: nenhum.
  # Efeitos colaterais:: tira a tarifa do saldo do aluno, cria a transação e liga o evento a ela.
  def debitar!(evento)
    aluno.update!(saldo: aluno.saldo - tarifa)
    evento.update!(transacao: registrar_transacao)
  end

  # Débito que aparece no extrato do aluno.
  #
  # Argumentos:: nenhum.
  # Retorno:: a Transacao criada.
  # Efeitos colaterais:: grava a transação.
  def registrar_transacao
    restaurante = @catraca.restaurante
    aluno.transacoes.create!(catraca: @catraca, restaurante: restaurante, refeicao: refeicao_do_turno(restaurante),
      data_hora: @agora, tipo: turno.nome, metodo: @modo, valor: -tarifa)
  end

  # Cardápio do turno de hoje no restaurante, para ligar à transação.
  #
  # Argumentos:: +restaurante+.
  # Retorno:: Refeicao, ou +nil+ sem cardápio cadastrado.
  # Efeitos colaterais:: nenhum.
  def refeicao_do_turno(restaurante)
    restaurante.refeicoes.find_by(data: @agora.to_date, tipo_refeicao: turno)
  end

  # A mesma chave só pode ser reaproveitada pela mesma leitura (catraca, aluno e modo).
  #
  # Argumentos:: +evento+, o ProcessamentoAcesso da chave.
  # Retorno:: nenhum. Chave usada em outra leitura levanta EventoIncompativel.
  # Efeitos colaterais:: nenhum.
  def garantir_compatibilidade!(evento)
    return if evento.catraca_id == @catraca.id && evento.matricula == matricula_esperada && evento.modo == @modo

    raise EventoIncompativel, "Evento já utilizado em outra leitura"
  end

  # Aluno da leitura. O operador pode digitar a matrícula ou ler o QR Code da carteirinha.
  #
  # Argumentos:: nenhum.
  # Retorno:: User, ou +nil+ se não encontrar.
  # Efeitos colaterais:: nenhum.
  def aluno
    return @aluno if defined?(@aluno)

    @aluno = User.aluno.find_by(matricula: @codigo) || User.aluno.find_by(qr_code: @codigo)
  end

  # Matrícula gravada no evento: a do aluno encontrado ou o código lido.
  #
  # Argumentos:: nenhum.
  # Retorno:: String.
  # Efeitos colaterais:: nenhum.
  def matricula_esperada = aluno&.matricula || @codigo

  # Turno em andamento no momento da leitura.
  #
  # Argumentos:: nenhum.
  # Retorno:: TipoRefeicao, ou +nil+ fora dos turnos.
  # Efeitos colaterais:: nenhum.
  def turno
    return @turno if defined?(@turno)

    @turno = TipoRefeicao.vigente_em(@agora)
  end

  # Tarifa da leitura. Cada turno tem a sua, e o débito é sempre o do turno da leitura.
  #
  # Argumentos:: nenhum.
  # Retorno:: BigDecimal.
  # Efeitos colaterais:: nenhum.
  def tarifa = @tarifa ||= TarifaRefeicao.do_turno(turno)
end
