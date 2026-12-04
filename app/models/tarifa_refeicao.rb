# Tarifa das refeições (#2 e #15). O preço é atributo do turno (TipoRefeicao#tarifa); esta classe
# responde às duas perguntas que o resto do sistema faz e mantém a regra num lugar só.
class TarifaRefeicao
  # Vale enquanto não houver turno cadastrado (banco recém-criado, cenários de teste).
  PADRAO = BigDecimal("4.50")

  # Preço unitário de um pacote de recarga. Usa a maior tarifa entre os turnos para que N refeições
  # compradas cubram N refeições de qualquer turno; a diferença de um turno mais barato fica como saldo.
  #
  # Argumentos:: nenhum.
  # Retorno:: BigDecimal, ou PADRAO sem turnos cadastrados.
  # Efeitos colaterais:: nenhum.
  def self.referencia
    TipoRefeicao.maximum(:tarifa) || PADRAO
  end

  # Valor debitado na catraca: a tarifa do turno em que a leitura aconteceu.
  #
  # Argumentos:: +turno+ (TipoRefeicao, ou +nil+ fora dos turnos).
  # Retorno:: BigDecimal, ou PADRAO sem turno.
  # Efeitos colaterais:: nenhum.
  def self.do_turno(turno)
    turno&.tarifa || PADRAO
  end
end
