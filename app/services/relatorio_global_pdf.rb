# Documento de auditoria do Relatório Global (#12): totais, consolidações e todos os acessos dos filtros.
class RelatorioGlobalPdf
  include DocumentoPdf

  # Guarda o relatório; o PDF é montado em DocumentoPdf#render.
  #
  # Argumentos:: +relatorio+, o RelatorioGlobal com os filtros.
  # Retorno:: o novo RelatorioGlobalPdf.
  # Efeitos colaterais:: nenhum.
  def initialize(relatorio)
    @relatorio = relatorio
  end

  private

  # Escreve as seções do documento. Chamado por DocumentoPdf#render.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: escreve no documento +@pdf+.
  def escrever_conteudo
    cabecalho
    indicadores
    secao("Consolidação por restaurante", @relatorio.consolidacao) { |linha| linha_restaurante(linha) }
    secao("Consolidação por catraca", @relatorio.consolidacao_por_catraca) { |linha| linha_catraca(linha) }
    lista_de_acessos
  end

  # Título, data de emissão e filtros.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: escreve no +@pdf+.
  def cabecalho
    escrever "Relatório Global de Operação", size: 18, style: :bold
    escrever "Emitido em #{I18n.l(Time.current)}", size: 9
    @pdf.move_down 8
    escrever "Filtros: #{descricao_dos_filtros}", size: 10
    @pdf.move_down 12
  end

  # Refeições servidas, arrecadação e acessos via FastPass.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: escreve no +@pdf+.
  def indicadores
    escrever "Refeições servidas: #{@relatorio.refeicoes_servidas} de #{@relatorio.total_acessos} acessos", size: 11
    escrever "Arrecadação global: #{number_to_currency(@relatorio.arrecadacao)}", size: 11, style: :bold
    escrever "Acessos via FastPass: #{@relatorio.acessos_fastpass}", size: 11
    @pdf.move_down 12
  end

  # Título seguido de uma linha por item; o bloco formata cada linha.
  #
  # Argumentos:: +titulo+, +linhas+ e um bloco que recebe cada +linha+ e devolve o texto dela.
  # Retorno:: nenhum.
  # Efeitos colaterais:: escreve no +@pdf+.
  def secao(titulo, linhas)
    escrever titulo, size: 13, style: :bold
    linhas.each { |linha| escrever yield(linha), size: 10 }
    @pdf.move_down 12
  end

  # Linha da consolidação por restaurante.
  #
  # Argumentos:: +linha+, uma RelatorioGlobal::Consolidacao.
  # Retorno:: String como "RU Gama: 2 liberados, 1 bloqueados, 0 FastPass, R$ 9,00".
  # Efeitos colaterais:: nenhum.
  def linha_restaurante(linha) = "#{linha.restaurante.nome}: #{totais(linha)}"

  # Linha da consolidação por catraca, com unidade, catraca e piso.
  #
  # Argumentos:: +linha+, uma RelatorioGlobal::ConsolidacaoDaCatraca.
  # Retorno:: String.
  # Efeitos colaterais:: nenhum.
  def linha_catraca(linha)
    catraca = linha.catraca
    "#{catraca.restaurante.nome}, #{catraca.identificacao} (piso #{catraca.piso}): #{totais(linha)}"
  end

  # Resumo de totais, igual nas duas consolidações.
  #
  # Argumentos:: +linha+, de qualquer uma das consolidações.
  # Retorno:: String com liberados, bloqueados, FastPass e arrecadação.
  # Efeitos colaterais:: nenhum.
  def totais(linha)
    "#{linha.liberados} liberados, #{linha.acessos - linha.liberados} bloqueados, " \
      "#{linha.fastpass} FastPass, #{number_to_currency(linha.arrecadacao)}"
  end

  # Lista todos os acessos, sem paginação, abrindo página nova quando falta espaço.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: escreve no +@pdf+.
  def lista_de_acessos
    escrever "Acessos", size: 13, style: :bold
    @pdf.move_down 4
    @relatorio.acessos.each do |acesso|
      garantir_espaco(40)
      escrever linha_acesso(acesso), size: 9
    end
  end

  # Linha de um acesso, com os campos separados por " | ".
  #
  # Argumentos:: +acesso+, um HistoricoCatraca.
  # Retorno:: String.
  # Efeitos colaterais:: nenhum.
  def linha_acesso(acesso)
    [ I18n.l(acesso.data_hora), *local_do_acesso(acesso), acesso.aluno.matricula,
      acesso.modo_validacao, acesso.status, number_to_currency(acesso.tarifa) ].join(" | ")
  end

  # Restaurante e catraca de um acesso.
  #
  # Argumentos:: +acesso+, um HistoricoCatraca.
  # Retorno:: Array com o nome do restaurante e a identificação da catraca.
  # Efeitos colaterais:: nenhum.
  def local_do_acesso(acesso) = [ acesso.catraca.restaurante.nome, acesso.catraca.identificacao ]

  # Texto da linha "Filtros:".
  #
  # Argumentos:: nenhum.
  # Retorno:: String com o período, o restaurante e a catraca, ou "nenhum (todos os acessos)".
  # Efeitos colaterais:: nenhum.
  def descricao_dos_filtros
    partes = [ data_do_filtro("de", @relatorio.data_inicial), data_do_filtro("até", @relatorio.data_final),
               @relatorio.restaurante&.nome, @relatorio.catraca&.identificacao ].compact
    partes.any? ? partes.join(", ") : "nenhum (todos os acessos)"
  end

  # Uma ponta do período, como "de 01/11/2026".
  #
  # Argumentos:: +prefixo+ ("de" ou "até") e +data+.
  # Retorno:: String, ou +nil+ sem data.
  # Efeitos colaterais:: nenhum.
  def data_do_filtro(prefixo, data) = ("#{prefixo} #{I18n.l(data)}" if data)
end
