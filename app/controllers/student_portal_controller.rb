##
# Portal do Estudante (`GET /portal`), a página inicial do estudante logado.
#
# Exige login de estudante (StudentAuthentication). Mostra o widget do cardápio
# com a próxima refeição.
class StudentPortalController < ApplicationController
  include StudentAuthentication

  ##
  # Exibe o Portal do Estudante.
  #
  # Rota: `GET /portal`. Não recebe argumentos nem parâmetros.
  #
  # Não retorna valor: renderiza a view `student_portal/show`. Antes disso, o
  # `before_action` de StudentAuthentication redireciona para o login do
  # estudante quando não há estudante na sessão, e esta ação não roda.
  #
  # Efeitos colaterais: lê o `cardapio.json` do disco e preenche as variáveis
  # da view `@widget_menu` (a refeição do widget, ver MenuCatalog#widget_menu_at)
  # e `@widget_weekday_name` (o nome do dia dessa refeição). Não altera o banco
  # de dados.
  def show
    catalog = MenuCatalog.new
    @widget_menu = catalog.widget_menu_at
    @widget_weekday_name = catalog.weekdays[@widget_menu[:weekday_index]]
  end
end
