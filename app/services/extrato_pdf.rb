# PDF do extrato (#11): os lançamentos filtrados, com a mesma consulta da tela, sem paginação
# nem indicadores.
class ExtratoPdf
  include DocumentoPdf

  # Guarda o extrato; o PDF é montado em DocumentoPdf#render.
  #
  # Argumentos:: +extrato+, o Extrato com os filtros.
  # Retorno:: o novo ExtratoPdf.
  # Efeitos colaterais:: nenhum.
  def initialize(extrato)
    @extrato = extrato
  end

  private

  # Escreve o cabeçalho e um bloco por lançamento. Chamado por DocumentoPdf#render.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: escreve no documento +@pdf+.
  def escrever_conteudo
    cabecalho
    @extrato.filtradas.recentes.includes(:restaurante, catraca: :restaurante).each do |transacao|
      escrever_transacao(transacao)
    end
  end

  # Título, nome do aluno, período e filtros.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: escreve no +@pdf+.
  def cabecalho
    escrever "Extrato e Histórico de Refeições", size: 18, style: :bold
    @pdf.move_down 12
    escrever @extrato.aluno.nome, size: 11
    escrever periodo, size: 10
    escrever_filtros
    @pdf.move_down 16
  end

  # Período do extrato.
  #
  # Argumentos:: nenhum.
  # Retorno:: String como "01/11/2026 a 30/11/2026".
  # Efeitos colaterais:: nenhum.
  def periodo = "#{data(@extrato.data_inicial)} a #{data(@extrato.data_final)}"

  # Linha de filtros, só quando há algum.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: escreve no +@pdf+.
  def escrever_filtros
    escrever "Filtros: #{filtros.join(' / ')}", size: 10 if filtros.any?
  end

  # Filtros preenchidos: tipo, método e nome do restaurante.
  #
  # Argumentos:: nenhum.
  # Retorno:: Array de String.
  # Efeitos colaterais:: nenhum.
  def filtros
    @filtros ||= [ @extrato.tipo, @extrato.metodo, restaurante_filtrado&.nome ].compact
  end

  # Restaurante do filtro.
  #
  # Argumentos:: nenhum.
  # Retorno:: Restaurante, ou +nil+ sem filtro.
  # Efeitos colaterais:: nenhum.
  def restaurante_filtrado = @extrato.restaurantes_disponiveis.find_by(id: @extrato.restaurante_id)

  # Bloco de um lançamento: data e tipo, local e método, valor e uma linha separadora.
  #
  # Argumentos:: +transacao+.
  # Retorno:: nenhum.
  # Efeitos colaterais:: escreve no +@pdf+, abrindo página nova se faltar espaço.
  def escrever_transacao(transacao)
    garantir_espaco(78)
    escrever "#{data_hora(transacao)} | #{transacao.tipo}", size: 11, style: :bold
    escrever "#{transacao.local} | #{metodo(transacao)}", size: 10
    escrever number_to_currency(transacao.valor), size: 11
    separador
  end

  # Linha horizontal entre os lançamentos.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: escreve no +@pdf+.
  def separador
    @pdf.move_down 6
    @pdf.stroke_horizontal_rule
    @pdf.move_down 10
  end

  # Método de pagamento do lançamento.
  #
  # Argumentos:: +transacao+.
  # Retorno:: String, ou "Método não informado".
  # Efeitos colaterais:: nenhum.
  def metodo(transacao) = transacao.metodo.presence || "Método não informado"
  # Data como "dd/mm/aaaa".
  #
  # Argumentos:: +valor+ (Date).
  # Retorno:: String.
  # Efeitos colaterais:: nenhum.
  def data(valor) = valor.strftime("%d/%m/%Y")
  # Data e hora do lançamento como "dd/mm/aaaa hh:mm", no fuso do sistema.
  #
  # Argumentos:: +transacao+.
  # Retorno:: String.
  # Efeitos colaterais:: nenhum.
  def data_hora(transacao) = transacao.data_hora.in_time_zone.strftime("%d/%m/%Y %H:%M")
end
