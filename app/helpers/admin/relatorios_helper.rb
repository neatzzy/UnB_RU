module Admin
  # Helpers da tela do relatório global (#9).
  module RelatoriosHelper
    # Opções do seletor de catraca, agrupadas por restaurante porque vários têm uma "Catraca 01".
    # Todos os grupos vão para a página, mesmo com um restaurante filtrado, e o
    # catracas_do_restaurante_controller.js esconde os outros pelo +data-restaurante-id+.
    #
    # Argumentos:: +relatorio+, de onde vem a catraca selecionada.
    # Retorno:: HTML com um +optgroup+ por restaurante.
    # Efeitos colaterais:: nenhum.
    def opcoes_de_catraca(relatorio)
      restaurantes = Restaurante.includes(:catracas).order(:nome)
      safe_join(restaurantes.map { |restaurante| grupo_de_catracas(restaurante, relatorio.catraca_id) })
    end

    # Um +optgroup+ com as catracas de um restaurante, marcando a que está no filtro.
    #
    # Argumentos:: +restaurante+ e +catraca_selecionada+ (id da catraca do filtro, ou +nil+).
    # Retorno:: HTML do +optgroup+.
    # Efeitos colaterais:: nenhum.
    def grupo_de_catracas(restaurante, catraca_selecionada)
      opcoes = options_for_select(restaurante.catracas.map { |c| [ c.identificacao, c.id ] }, catraca_selecionada)
      tag.optgroup(opcoes, label: restaurante.nome, data: { restaurante_id: restaurante.id })
    end
  end
end
