# Regra da catraca no modo FastPass (#15): a janela sorteada vale com início e fim inclusivos,
# sem tolerância.
class RegraFastpass
  # Motivo que impede a passagem pelo FastPass.
  #
  # Argumentos:: +aluno+, +catraca+, +turno+ (o turno em andamento) e +agora+ (o momento da leitura).
  # Retorno:: String, ou +nil+ quando a passagem é liberada.
  # Efeitos colaterais:: nenhum.
  def self.motivo_bloqueio(aluno:, catraca:, turno:, agora:)
    new(aluno: aluno, catraca: catraca, turno: turno, agora: agora).motivo_bloqueio
  end

  # Guarda os dados da leitura.
  #
  # Argumentos:: +aluno+, +catraca+, +turno+ e +agora+, como em ::motivo_bloqueio.
  # Retorno:: a nova instância.
  # Efeitos colaterais:: nenhum.
  def initialize(aluno:, catraca:, turno:, agora:)
    @aluno = aluno
    @catraca = catraca
    @turno = turno
    @agora = agora
  end

  # Primeiro motivo que impede a passagem: sem inscrição contemplada no dia e no turno, inscrição
  # de outro restaurante ou de outra refeição, janela inexistente ou leitura fora da janela.
  #
  # Argumentos:: nenhum.
  # Retorno:: String, ou +nil+ quando a passagem é liberada.
  # Efeitos colaterais:: nenhum.
  def motivo_bloqueio
    return "Aluno sem contemplação para este dia e turno" unless inscricao
    return "Inscrição de outro restaurante" if outro_restaurante?
    return "Inscrição de outra refeição" if outra_refeicao?
    return "Janela indisponível" unless inscricao.time_frame

    "Fora do time-frame sorteado" unless dentro_da_janela?
  end

  private

  # Inscrição contemplada do aluno para hoje neste turno.
  #
  # Argumentos:: nenhum.
  # Retorno:: InscricaoFastpass, ou +nil+.
  # Efeitos colaterais:: nenhum.
  def inscricao
    return @inscricao if defined?(@inscricao)

    @inscricao = @aluno.inscricoes_fastpass.contemplado.joins(:time_frame)
      .where(data: @agora.to_date, time_frames: { tipo_refeicao_id: @turno.id }).first
  end

  # Diz se a inscrição é de outro restaurante.
  #
  # Argumentos:: nenhum.
  # Retorno:: verdadeiro ou falso.
  # Efeitos colaterais:: nenhum.
  def outro_restaurante?
    restaurante_id = inscricao.restaurante_id
    restaurante_id && restaurante_id != @catraca.restaurante_id
  end

  # Inscrição ligada a uma refeição só vale para a data, o restaurante e o turno dela.
  #
  # Argumentos:: nenhum.
  # Retorno:: verdadeiro se for de outra refeição, falso se não.
  # Efeitos colaterais:: nenhum.
  def outra_refeicao?
    refeicao = inscricao.refeicao
    refeicao && [ refeicao.data, refeicao.restaurante_id, refeicao.tipo_refeicao_id ] !=
                [ @agora.to_date, @catraca.restaurante_id, @turno.id ]
  end

  # Diz se a leitura está dentro da janela sorteada, com início e fim inclusivos.
  #
  # Argumentos:: nenhum.
  # Retorno:: +true+ ou +false+.
  # Efeitos colaterais:: nenhum.
  def dentro_da_janela?
    janela = inscricao.time_frame
    @agora.between?(horario_na_data(janela.inicio), horario_na_data(janela.fim))
  end

  # Horário da janela na data da inscrição.
  #
  # Argumentos:: +hora+, o início ou o fim da janela.
  # Retorno:: ActiveSupport::TimeWithZone.
  # Efeitos colaterais:: nenhum.
  def horario_na_data(hora) = TipoRefeicao.horario_na_data(inscricao.data, hora)
end
