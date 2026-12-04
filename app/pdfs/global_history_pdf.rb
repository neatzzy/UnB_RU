##
# Gera o relatório PDF do histórico global de acessos com Prawn.
#
# Recebe os acessos já filtrados e os rótulos dos filtros na inicialização.
# A renderização não altera o banco de dados.
class GlobalHistoryPdf
  # Diretório com as fontes DejaVu usadas para acentos e caracteres especiais.
  FONTS = Rails.root.join("vendor/fonts")
  # Cabeçalho da tabela de acessos, na ordem das colunas exibidas.
  HEADERS = [ "Data e hora", "Matrícula", "Estudante", "Restaurante",
              "Catraca", "Status", "Motivo" ].freeze

  ##
  # Guarda os acessos já filtrados e os rótulos dos filtros para a geração do PDF.
  #
  # Recebe a coleção de `Access` e as strings `restaurant:`, `turnstile:` e `date:` já formatadas.
  # Não retorna valor útil; inicializa as variáveis de instância. Não altera o banco.
  def initialize(accesses, restaurant:, turnstile:, date:)
    @accesses = accesses
    @restaurant = restaurant
    @turnstile = turnstile
    @date = date
  end

  ##
  # Gera o documento com cabeçalho e tabela dos acessos.
  #
  # Não recebe argumentos. Retorna uma String com os bytes do PDF.
  # Não altera o banco de dados.
  def render
    pdf = new_document
    write_header(pdf)
    write_table(pdf)
    pdf.render
  end

  private

  ##
  # Cria o documento A4 com a fonte DejaVu (para nomes com acento).
  #
  # Não recebe argumentos. Retorna o Prawn::Document vazio; não altera o banco.
  def new_document
    pdf = Prawn::Document.new(page_size: "A4")
    pdf.font_families.update("DejaVuSans" => {
      normal: FONTS.join("DejaVuSans.ttf").to_s,
      bold: FONTS.join("DejaVuSans-Bold.ttf").to_s
    })
    pdf.font "DejaVuSans"
    pdf
  end

  ##
  # Escreve no `pdf` o título, os filtros aplicados e a hora da exportação.
  #
  # Recebe o Prawn::Document. Não retorna valor útil; o efeito é o texto adicionado ao `pdf`.
  def write_header(pdf)
    pdf.text "Histórico Global de Acessos", size: 18, style: :bold
    pdf.text "Restaurante: #{@restaurant} · Catraca: #{@turnstile} · Data: #{@date}"
    pdf.text "Exportado em #{Time.current.strftime('%d/%m/%Y %H:%M')}", size: 9
    pdf.move_down 12
  end

  ##
  # Escreve no `pdf` a tabela dos acessos, com cabeçalho em negrito.
  #
  # Recebe o Prawn::Document. Não retorna valor útil; o efeito é a tabela adicionada ao `pdf`.
  def write_table(pdf)
    pdf.table(rows, header: true, width: pdf.bounds.width, cell_style: { size: 8 }) do
      row(0).font_style = :bold
      row(0).background_color = "EEEEEE"
    end
  end

  ##
  # Monta as linhas da tabela: cabeçalho + uma linha por acesso.
  #
  # Não recebe argumentos (usa `@accesses`). Retorna um array de arrays de strings.
  # Não altera o banco de dados.
  def rows
    [ HEADERS ] + @accesses.map { |access| access_row(access) }
  end

  ##
  # Monta uma linha da tabela com os dados de um acesso.
  #
  # Recebe um `Access`. Retorna um array de strings na ordem dos cabeçalhos.
  # Não altera o banco de dados.
  def access_row(access)
    [
      access.created_at.strftime("%d/%m/%Y %H:%M:%S"),
      access.registration,
      student_name(access),
      access.restaurant.name,
      access.turnstile.name,
      status_label(access),
      reason_label(access)
    ]
  end

  ##
  # Retorna o nome do estudante associado ao acesso, ou um rótulo para acessos sem cadastro.
  #
  # Recebe um `Access`. Retorna uma String. Não altera o banco de dados.
  def student_name(access)
    access.student&.account&.name || "Não cadastrado"
  end

  ##
  # Traduz o status do acesso para o rótulo exibido no PDF.
  #
  # Recebe um `Access`. Retorna "Liberado" ou "Bloqueado". Não altera o banco de dados.
  def status_label(access)
    access.status == "allowed" ? "Liberado" : "Bloqueado"
  end

  ##
  # Retorna o motivo do bloqueio ou um traço quando o acesso foi liberado.
  #
  # Recebe um `Access`. Retorna uma String. Não altera o banco de dados.
  def reason_label(access)
    access.reason.presence || "—"
  end
end
