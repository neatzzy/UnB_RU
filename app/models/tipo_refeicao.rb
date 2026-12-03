# Café da manhã, almoço ou jantar, com o horário em que é servido e a tarifa cobrada (#16).
class TipoRefeicao < ApplicationRecord
  self.table_name = "tipos_refeicao"

  # Texto de um número inteiro, para conferir o que o admin digitou.
  NUMERO_INTEIRO = /\A-?\d+\z/

  has_many :refeicoes, dependent: :restrict_with_error
  has_many :time_frames, -> { order(:inicio) }, dependent: :destroy
  # Inscrições que somem junto quando as janelas do turno são apagadas.
  has_many :inscricoes_fastpass, through: :time_frames

  validates :nome, presence: true, uniqueness: true
  validates :hora_inicio, :hora_fim, presence: true, unless: :horario_invalido?
  validates :tarifa, numericality: { greater_than: 0 }
  validate :horario_reconhecido
  validate :fim_depois_do_inicio, :sem_sobreposicao, if: -> { hora_inicio && hora_fim }

  # Só rodam ao configurar os time-frames, para não bloquear a edição de horários.
  validate :granularidade_valida, :tolerancia_valida, on: :configuracao_time_frames

  # Janelas geradas para o horário antigo ficariam fora do turno: o admin gera de novo.
  after_update :descartar_time_frames, if: -> { saved_change_to_hora_inicio? || saved_change_to_hora_fim? }

  # Turnos ordenados pela hora local. O ORDER BY do banco usa os horários em UTC, e um turno depois
  # das 22:00 passa da meia-noite e vai para o começo da lista (#39).
  #
  # Argumentos:: nenhum.
  # Retorno:: Array de TipoRefeicao.
  # Efeitos colaterais:: nenhum.
  def self.em_ordem = all.sort_by(&:hora_inicio_formatada)

  # Turno em andamento num momento.
  #
  # Argumentos:: +agora+ (opcional, o momento atual por padrão).
  # Retorno:: TipoRefeicao, ou +nil+ fora dos turnos.
  # Efeitos colaterais:: nenhum.
  def self.vigente_em(agora = Time.current)
    momento = agora.in_time_zone
    data = momento.to_date
    all.detect do |tipo|
      inicio = horario_na_data(data, tipo.hora_inicio)
      fim = horario_na_data(data, tipo.hora_fim)
      momento.between?(inicio, fim)
    end
  end

  # Leva um horário para uma data. As colunas de horário guardam só a hora (com a data 2000-01-01).
  #
  # Argumentos:: +data+ (Date) e +horario+ (Time).
  # Retorno:: ActiveSupport::TimeWithZone.
  # Efeitos colaterais:: nenhum.
  def self.horario_na_data(data, horario)
    Time.zone.local(data.year, data.month, data.day, horario.hour, horario.min, horario.sec)
  end

  # Horário de início como "HH:MM".
  #
  # Argumentos:: nenhum.
  # Retorno:: String, vazia sem horário.
  # Efeitos colaterais:: nenhum.
  def hora_inicio_formatada
    formatar_horario(hora_inicio)
  end

  # Horário de fim como "HH:MM".
  #
  # Argumentos:: nenhum.
  # Retorno:: String, vazia sem horário.
  # Efeitos colaterais:: nenhum.
  def hora_fim_formatada
    formatar_horario(hora_fim)
  end

  # Grava a granularidade e a tolerância e, se a granularidade mudou ou o turno não tem janelas,
  # recria as janelas. Com a mesma granularidade, as janelas continuam e só a tolerância muda.
  #
  # Argumentos:: +granularidade+ e +tolerancia+, em minutos, como digitados no formulário.
  # Retorno:: +true+, ou +false+ com a configuração inválida (os erros ficam em +errors+).
  # Efeitos colaterais:: grava a configuração e recria as janelas numa transação. Recriar apaga as
  #                      janelas antigas e as inscrições nelas. Se for inválida, nada é gravado.
  def configurar_time_frames(granularidade:, tolerancia:)
    self.granularidade_minutos = granularidade
    self.tolerancia_minutos = tolerancia
    # Com a mesma granularidade as janelas atuais continuam valendo: só a tolerância muda.
    recriar = granularidade_minutos_changed? || time_frames.empty?

    transaction do
      save!(context: :configuracao_time_frames)
      recriar_time_frames if recriar
    end
    true
  rescue ActiveRecord::RecordInvalid => e
    # Só o erro do próprio turno tem mensagem para o admin. Se uma janela falhar,
    # o erro sobe em vez de virar um "não foi possível" sem explicação.
    raise unless e.record == self

    false
  end

  # Duração do turno.
  #
  # Argumentos:: nenhum.
  # Retorno:: Integer, em minutos.
  # Efeitos colaterais:: nenhum.
  def duracao_em_minutos
    ((hora_fim - hora_inicio) / 60).to_i
  end

  private

  # Horário como "HH:MM".
  #
  # Argumentos:: +horario+ (Time ou texto).
  # Retorno:: String.
  # Efeitos colaterais:: nenhum.
  def formatar_horario(horario)
    return horario.strftime("%H:%M") if horario.respond_to?(:strftime)

    horario.to_s.slice(0, 5)
  end

  # Apaga as janelas do turno e cria de novo, uma a cada granularidade.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: apaga as janelas e as inscrições nelas e grava as novas.
  def recriar_time_frames
    time_frames.destroy_all
    (duracao_em_minutos / granularidade_minutos).times do |i|
      time_frames.create!(inicio: inicio_da_janela(i), fim: inicio_da_janela(i + 1))
    end
  end

  # Início de uma janela: +indice+ granularidades depois do início do turno.
  #
  # Argumentos:: +indice+ (Integer, a partir de 0).
  # Retorno:: Time.
  # Efeitos colaterais:: nenhum.
  def inicio_da_janela(indice) = hora_inicio + (indice * granularidade_minutos).minutes

  # Callback +after_update+ quando o horário muda: as janelas do horário antigo ficariam fora do
  # turno, então são apagadas e o admin configura de novo.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: apaga as janelas e as inscrições nelas e limpa a granularidade e a tolerância.
  def descartar_time_frames
    time_frames.destroy_all
    update_columns(granularidade_minutos: nil, tolerancia_minutos: nil)
  end

  # Validação, só ao configurar time-frames: a granularidade é um inteiro positivo que divide a
  # duração do turno. Registra só o primeiro problema.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: adiciona o erro em <tt>errors[:base]</tt>.
  def granularidade_valida
    return errors.add(:base, :granularidade_nao_numerica) unless numero_inteiro?(granularidade_minutos_before_type_cast)
    return errors.add(:base, :granularidade_nao_positiva) unless granularidade_minutos.positive?

    errors.add(:base, :granularidade_nao_divide, duracao: duracao_em_minutos) unless granularidade_divide_o_turno?
  end

  # Diz se a granularidade divide a duração do turno. Sem os dois horários não há duração; a
  # validação de horário cuida disso.
  #
  # Argumentos:: nenhum.
  # Retorno:: +true+ ou +false+.
  # Efeitos colaterais:: nenhum.
  def granularidade_divide_o_turno?
    !(hora_inicio && hora_fim) || (duracao_em_minutos % granularidade_minutos).zero?
  end

  # Validação, só ao configurar time-frames: a tolerância é um inteiro maior ou igual a zero.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: fora disso, adiciona +:tolerancia_invalida+ em <tt>errors[:base]</tt>.
  def tolerancia_valida
    unless numero_inteiro?(tolerancia_minutos_before_type_cast) && tolerancia_minutos >= 0
      errors.add(:base, :tolerancia_invalida)
    end
  end

  # Confere o texto digitado: o Rails converteria "abc" ou "1.5" em número.
  #
  # Argumentos:: +valor+, o texto antes da conversão.
  # Retorno:: +true+ ou +false+.
  # Efeitos colaterais:: nenhum.
  def numero_inteiro?(valor) = valor.to_s.match?(NUMERO_INTEIRO)

  # Diz se algum horário digitado não foi reconhecido. O Rails converte "25:00" em +nil+, e o texto
  # digitado continua em +*_before_type_cast+.
  #
  # Argumentos:: nenhum.
  # Retorno:: +true+ ou +false+.
  # Efeitos colaterais:: nenhum.
  def horario_invalido?
    %i[hora_inicio hora_fim].any? do |campo|
      self[campo].nil? && read_attribute_before_type_cast(campo).present?
    end
  end

  # Validação: os horários digitados precisam ser reconhecidos.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: se não forem, adiciona +:horario_invalido+ em <tt>errors[:base]</tt>.
  def horario_reconhecido
    errors.add(:base, :horario_invalido) if horario_invalido?
  end

  # Validação: o fim do turno vem depois do início.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: se não vier, adiciona +:fim_antes_do_inicio+ em <tt>errors[:base]</tt>.
  def fim_depois_do_inicio
    errors.add(:base, :fim_antes_do_inicio) if hora_fim <= hora_inicio
  end

  # Validação: o turno não pode se sobrepor a outro. A comparação é feita em Ruby pela hora local,
  # e não pelo banco: em UTC os turnos depois das 22:00 passam da meia-noite e a comparação falha
  # (#39). Ela pula a busca quando já há erro de horário, por isso precisa ser declarada depois
  # das validações de horário.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: com sobreposição, adiciona +:sobreposicao+ em <tt>errors[:base]</tt>.
  def sem_sobreposicao
    return if errors.any?

    outro = turno_sobreposto
    errors.add(:base, :sobreposicao, turno: nome, outro: outro.nome) if outro
  end

  # Primeiro outro turno que se sobrepõe a este.
  #
  # Argumentos:: nenhum.
  # Retorno:: TipoRefeicao, ou +nil+.
  # Efeitos colaterais:: nenhum.
  def turno_sobreposto
    TipoRefeicao.where.not(id: id).em_ordem.detect { |turno| sobrepoe?(turno) }
  end

  # Dois intervalos se sobrepõem quando um começa antes de o outro terminar e vice-versa.
  #
  # Argumentos:: +turno+, o outro TipoRefeicao.
  # Retorno:: +true+ ou +false+.
  # Efeitos colaterais:: nenhum.
  def sobrepoe?(turno)
    turno.hora_inicio_formatada < hora_fim_formatada && turno.hora_fim_formatada > hora_inicio_formatada
  end
end
