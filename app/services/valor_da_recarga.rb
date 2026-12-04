# Converte o valor digitado para BigDecimal e recusa valores inválidos.
class ValorDaRecarga
  # Erro usado quando o valor informado não pode ser aceito.
  class ValorInvalido < StandardError; end

  # Converte o valor informado no formulário.
  # Recebe: texto como "R$15,00", "15.00" ou "15".
  # Retorna: um BigDecimal positivo ou lança ValorInvalido.
  # Não altera o banco. O limite de saldo é conferido no serviço da recarga.
  def self.converter(texto)
    valor = texto.to_s.strip.sub(/\AR\$\s*/, "")
    validar_formato!(valor)

    quantia = BigDecimal(valor.tr(",", "."))
    validar_quantia!(quantia)
    quantia
  end

  # Confere o texto do valor, já sem o prefixo "R$".
  # Recebe: o texto.
  # Retorna: nil quando o formato é válido; lança ValorInvalido se estiver
  # vazio, com uma casa decimal ou em formato inválido.
  # Não altera o banco.
  def self.validar_formato!(valor)
    raise ValorInvalido, "Selecione um valor" if valor.empty?
    raise ValorInvalido, "Complete as casas decimais" if valor.match?(/\A-?\d+[,.]\d\z/)
    raise ValorInvalido, "Informe um valor válido" unless valor.match?(/\A-?\d+(?:[,.]\d{2})?\z/)
  end

  # Confere se a quantia convertida é positiva.
  # Recebe: a quantia em BigDecimal.
  # Retorna: nil quando é positiva; lança ValorInvalido se for zero ou negativa.
  # Não altera o banco.
  def self.validar_quantia!(quantia)
    raise ValorInvalido, "Selecione um valor" if quantia.zero?
    raise ValorInvalido, "Selecione um valor positivo" if quantia.negative?
  end

  private_class_method :validar_formato!, :validar_quantia!
end
