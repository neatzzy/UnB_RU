##
# Página pública do cardápio do RU (`GET /menu`).
#
# Mostra o widget com a próxima refeição e o cardápio de um dia da semana,
# lidos de MenuCatalog. Não exige login e não altera o banco de dados.
class MenusController < ApplicationController
  ##
  # Exibe o cardápio.
  #
  # Rotas: `GET /menu` e `GET /menu?weekday=0..6`.
  #
  # Não recebe argumentos no método. Lê `params[:weekday]`, o dia da
  # semana escolhido (0 = domingo, 6 = sábado), que é opcional.
  #
  # Não retorna valor: renderiza a view `menus/show`. Não redireciona.
  #
  # Efeitos colaterais: lê o `cardapio.json` do disco e preenche as
  # variáveis da view: `@catalog`, `@today`, `@widget_menu`,
  # `@widget_weekday_name`, `@selected_weekday`,
  # `@weekday_name`, `@menus` e `@current_meal_key`
  # (ver #load_menus). Não altera o banco de dados. Se o JSON não existir ou
  # for inválido, o erro de MenuCatalog.new não é tratado e a página falha.
  def show
    @catalog = MenuCatalog.new
    @today = Time.current.wday
    @widget_menu = @catalog.widget_menu_at
    @selected_weekday = selected_weekday
    @weekday_name = @catalog.weekdays[@selected_weekday]
    @widget_weekday_name = @catalog.weekdays[@widget_menu[:weekday_index]]

    load_menus
  end

  private

  ##
  # Descobre qual dia da semana mostrar.
  #
  # Não recebe argumentos no método. Lê `params[:weekday]` e usa
  # `@today`, que precisa estar preenchido antes.
  #
  # Retorna um Integer de 0 a 6. Há dois retornos possíveis:
  # - o dia de `params[:weekday]`, quando é um único dígito de 0 a 6;
  # - `@today`, quando o parâmetro está ausente, vazio ou inválido
  #   (por exemplo `"9"`, `"-1"` ou `"abc"`).
  #
  # Não tem efeitos colaterais.
  def selected_weekday
    value = params[:weekday]
    return @today unless value.present? && value.match?(/\A[0-6]\z/)

    value.to_i
  end

  ##
  # Escolhe quais refeições a página lista.
  #
  # Não recebe argumentos no método. Usa `params[:weekday]`,
  # `@catalog` e `@selected_weekday`, preenchidos em #show.
  #
  # O valor de retorno não é usado.
  #
  # Efeitos colaterais: preenche as variáveis da view.
  # - Com `params[:weekday]` presente (mesmo inválido): `@menus`
  #   recebe todas as refeições do dia escolhido.
  # - Sem `params[:weekday]`: `@current_meal_key` recebe a
  #   refeição servida agora (ou `nil`), e `@menus` recebe só essa
  #   refeição, ou fica vazio (`[]`) fora do horário das refeições.
  #
  # Não altera o banco de dados.
  def load_menus
    if params[:weekday].present?
      @menus = @catalog.menus_for(@selected_weekday)
    else
      @current_meal_key = @catalog.current_meal_at
      @menus = @current_meal_key ? @catalog.menus_for(@selected_weekday).select { |menu| menu[:key] == @current_meal_key } : []
    end
  end
end
