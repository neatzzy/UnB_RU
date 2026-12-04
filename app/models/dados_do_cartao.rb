# Confere os dados do cartão usados na recarga de demonstração.
# Os dados ficam neste objeto em memória, sem gravação no banco.
# A validação não comprova que o cartão existe ou tem limite.
class DadosDoCartao
  include ActiveModel::Model

  # Dados recebidos do formulário, usados somente na validação.
  attr_accessor :numero, :cpf, :nome, :validade, :cvv

  validate :validar_numero
  validate :validar_cpf
  validate :validar_nome
  validate :validar_validade
  validate :validar_cvv

  private

  # Confere o formato do número e o cálculo de Luhn.
  # Não recebe argumentos.
  # O Rails não utiliza seu retorno; consulta os erros adicionados.
  # Adiciona uma mensagem ao objeto se o número for inválido.
  def validar_numero
    digitos = numero.to_s.delete(" -")
    return if formato_numero_valido?(digitos) && luhn_valido?(digitos)

    errors.add(:base, "Insira um número válido.")
  end

  # Confere a quantidade de dígitos e recusa números todos iguais.
  # Recebe: número sem espaços ou hífens.
  # Retorna: true ou false.
  # Não altera o objeto nem o banco.
  def formato_numero_valido?(digitos)
    digitos.match?(/\A\d{13,19}\z/) &&
      digitos.chars.uniq.length > 1
  end

  # Aplica o cálculo de Luhn ao número informado.
  # Recebe: número formado por dígitos.
  # Retorna: true se a soma for múltipla de dez, ou false.
  # Não altera o objeto nem o banco.
  def luhn_valido?(digitos)
    soma = digitos.reverse.chars.each_with_index.sum { |digito, indice| peso_luhn(digito.to_i, indice) }
    (soma % 10).zero?
  end

  # Valor de um dígito no cálculo de Luhn.
  # Recebe: o dígito e sua posição contada da direita (a partir de zero).
  # Retorna: o dígito, ou o dobro dele menos 9 quando passa de 9, nas
  # posições ímpares.
  # Não altera o objeto nem o banco.
  def peso_luhn(digito, indice)
    return digito if indice.even?

    dobro = digito * 2
    dobro > 9 ? dobro - 9 : dobro
  end

  # Confere o formato e os dígitos verificadores do CPF.
  # Não recebe argumentos.
  # O Rails não utiliza seu retorno; consulta os erros adicionados.
  # Adiciona uma mensagem ao objeto se o CPF for inválido.
  def validar_cpf
    return if formato_cpf_valido? && digitos_cpf_validos?

    errors.add(:base, "Insira um CPF válido.")
  end

  # Dígitos do CPF sem pontos e hífen.
  # Não recebe argumentos.
  # Retorna: Array de Integer.
  # Não altera o objeto nem o banco.
  def digitos_do_cpf
    cpf.to_s.delete(".-").chars.map(&:to_i)
  end

  # Aceita CPF com onze dígitos ou no formato 000.000.000-00.
  # Não recebe argumentos.
  # Retorna: true ou false.
  # Não altera o objeto nem o banco.
  def formato_cpf_valido?
    cpf.to_s.match?(/\A(?:\d{11}|\d{3}\.\d{3}\.\d{3}-\d{2})\z/)
  end

  # Recusa CPF com dígitos iguais e confere os dois verificadores.
  # Não recebe argumentos.
  # Retorna: true ou false.
  # Não altera o objeto nem o banco.
  def digitos_cpf_validos?
    digitos = digitos_do_cpf
    return false if digitos.uniq.length == 1

    [ 9, 10 ].all? do |tamanho|
      digitos[tamanho] == calcular_verificador_cpf(digitos, tamanho)
    end
  end

  # Calcula um dos dígitos verificadores do CPF.
  # Recebe: lista de dígitos e quantidade usada no cálculo (9 ou 10).
  # Retorna: o dígito verificador calculado.
  # Não altera o objeto nem o banco.
  def calcular_verificador_cpf(digitos, tamanho)
    soma = digitos.first(tamanho).each_with_index.sum do |digito, indice|
      digito * (tamanho + 1 - indice)
    end

    resultado = (soma * 10) % 11
    resultado == 10 ? 0 : resultado
  end

  # Confere se o nome foi preenchido.
  # Não recebe argumentos.
  # O Rails não utiliza seu retorno; consulta os erros adicionados.
  # Adiciona uma mensagem ao objeto se o nome estiver vazio.
  def validar_nome
    if nome.to_s.strip.empty?
      errors.add(:base, "Informe o nome no cartão.")
    end
  end

  # Confere o formato da validade e se o cartão ainda está no prazo.
  # Não recebe argumentos.
  # O Rails não utiliza seu retorno; consulta os erros adicionados.
  # Adiciona uma mensagem ao objeto se a validade for inválida.
  def validar_validade
    return if formato_validade_valido? && validade_no_prazo?

    errors.add(:base, "Insira uma data válida (mm/aa).")
  end

  # Aceita mês de 01 a 12 e ano com dois dígitos.
  # Não recebe argumentos.
  # Retorna: true ou false.
  # Não altera o objeto nem o banco.
  def formato_validade_valido?
    validade.to_s.match?(/\A(0[1-9]|1[0-2])\/\d{2}\z/)
  end

  # Considera o cartão válido até o último dia do mês informado.
  # Não recebe argumentos; é chamado depois de conferir o formato.
  # Retorna: true ou false.
  # Não altera o objeto nem o banco.
  def validade_no_prazo?
    mes, ano = validade.split("/").map(&:to_i)
    vencimento = Date.new(2000 + ano, mes, 1).end_of_month

    vencimento >= Date.current
  end

  # Confere se o CVV tem três ou quatro dígitos.
  # Não recebe argumentos.
  # O Rails não utiliza seu retorno; consulta os erros adicionados.
  # Adiciona uma mensagem ao objeto se o CVV for inválido.
  def validar_cvv
    unless cvv.to_s.match?(/\A\d{3,4}\z/)
      errors.add(:base, "CVV inválido.")
    end
  end
end
