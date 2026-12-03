# Helpers do extrato (#3).
module ExtratosHelper
  # Valor em reais com sinal.
  #
  # Argumentos:: +valor+ (BigDecimal).
  # Retorno:: String como "+R$ 45,00" para recarga e "-R$ 4,50" para débito.
  # Efeitos colaterais:: nenhum.
  def moeda_assinada(valor)
    valor.positive? ? "+#{number_to_currency(valor)}" : number_to_currency(valor)
  end

  # Dia de um lançamento, do jeito que o extrato mostra.
  #
  # Argumentos:: +momento+ (Time ou Date).
  # Retorno:: "Hoje", "Ontem" ou o dia da semana.
  # Efeitos colaterais:: nenhum.
  def dia_relativo(momento)
    data = momento.to_date

    case data
    when Date.current then "Hoje"
    when Date.yesterday then "Ontem"
    else l(data, format: "%A").capitalize
    end
  end

  # Classe CSS da etiqueta de cada tipo de lançamento.
  #
  # Argumentos:: +tipo+, como "Almoço" ou "Recarga de Saldo".
  # Retorno:: String como "etiqueta--almoco", ou "etiqueta--neutra" para tipo desconhecido.
  # Efeitos colaterais:: nenhum.
  def etiqueta_do_tipo(tipo)
    case tipo.to_s.downcase
    when /almoço/ then "etiqueta--almoco"
    when /jantar/ then "etiqueta--jantar"
    when /café/ then "etiqueta--cafe"
    when /recarga/ then "etiqueta--recarga"
    else "etiqueta--neutra"
    end
  end
end
