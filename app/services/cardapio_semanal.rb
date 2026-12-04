require "json"

# Lê a programação semanal em JSON como alternativa ao cardápio do banco.
class CardapioSemanal
  # Nomes dos dias usados como chave no JSON semanal, de domingo (índice 0) a sábado.
  DIAS = %w[domingo segunda-feira terca-feira quarta-feira quinta-feira sexta-feira sabado].freeze
  # Horário de início e fim de cada refeição no formato "HH:MM".
  HORARIOS = {
    "cafe_da_manha" => [ "07:00", "09:30" ],
    "almoco" => [ "11:00", "14:30" ],
    "jantar" => [ "17:00", "19:30" ]
  }.freeze

  # Monta café, almoço e jantar para a data usando o dia correspondente do JSON.
  # Argumentos: +data+ escolhe o dia; +arquivo+ pode apontar a outro JSON.
  # Retorno: três refeições não persistidas ou lista vazia se faltar dado válido.
  # Efeitos: lê o arquivo; não escreve no banco.
  def self.para(data, arquivo: arquivo_padrao)
    dia = dia_do_menu(arquivo, data)
    HORARIOS.map { |tipo, horario| refeicao_do_menu(data, tipo, horario, dia.fetch(tipo)) }
  rescue Errno::ENOENT, JSON::ParserError, KeyError
    []
  end

  # Converte uma entrada do JSON em uma refeição apenas em memória.
  # Argumentos: +data+, +tipo+, +horario+ e +menu+ descrevem a refeição.
  # Retorno: objeto +Refeicao+ não persistido; lança +KeyError+ se faltar campo.
  # Efeitos: nenhum no banco.
  def self.refeicao_do_menu(data, tipo, horario, menu)
    inicio, fim = horario
    prefixo = tipo == "cafe_da_manha" ? "complemento" : "prato_principal"
    Refeicao.new(
      data: data, tipo: tipo, inicio: inicio, fim: fim,
      opcao_padrao: menu.fetch("#{prefixo}_padrao"),
      opcao_ovolactovegetariana: menu.fetch("#{prefixo}_ovolactovegetariano"),
      opcao_vegetariana_estrita: menu.fetch("#{prefixo}_vegetariano_estrito")
    )
  end
  # Caminho do JSON semanal: +CARDAPIO_FILE+ ou +cardapio.json+ na raiz.
  # Argumentos: nenhum.
  # Retorno: caminho do arquivo (String).
  # Efeitos: nenhum.
  def self.arquivo_padrao
    ENV.fetch("CARDAPIO_FILE", Rails.root.join("cardapio.json").to_s)
  end

  # Lê o JSON e devolve o cardápio do dia da semana da data.
  # Argumentos: +arquivo+ e +data+.
  # Retorno: Hash com as refeições do dia.
  # Efeitos: lê o arquivo; lança erro de leitura, de JSON ou de chave ausente.
  def self.dia_do_menu(arquivo, data)
    JSON.parse(File.read(arquivo)).fetch(DIAS.fetch(data.wday))
  end

  private_class_method :refeicao_do_menu, :dia_do_menu
end
