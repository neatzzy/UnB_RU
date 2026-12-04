# Tela do admin para configurar os horários dos turnos (café, almoço e jantar).
# Todas as ações exigem um admin logado.
class AdminShiftsController < ApplicationController
  layout "admin"
  before_action :exigir_admin

  ##
  # GET /admin/shifts
  #
  # Mostra o formulário com os três turnos, já salvos ou ainda vazios.
  #
  # Não recebe parâmetros. Antes da ação, #exigir_admin verifica a sessão;
  # sem administrador autenticado, a requisição é redirecionada para o login.
  #
  # Efeitos colaterais: #load_shifts preenche `@shifts` com um Shift para
  # cada tipo de refeição. Turnos ainda não cadastrados ficam como objetos
  # não persistidos. A renderização implícita usa `admin_shifts/show` e não
  # grava dados no banco.
  def show
    load_shifts
  end

  ##
  # PATCH /admin/shifts
  #
  # Recebe em `params[:shifts]` o início e o fim de cada turno.
  #
  # Não recebe argumentos Ruby; usa os parâmetros HTTP permitidos por
  # #shifts_params. Antes da ação, #exigir_admin verifica a sessão.
  #
  # Se todos os turnos selecionados por #configured_shifts forem válidos,
  # grava-os numa única transação e redireciona para `admin_shifts_path` com
  # uma mensagem de sucesso. Se algum for inválido, não grava nenhum, mantém
  # os erros nos objetos, define uma mensagem de alerta e renderiza `show`
  # com status HTTP 422. Não retorna um valor de domínio.
  def update
    load_shifts
    shifts_to_save = configured_shifts

    if shifts_to_save.all?(&:valid?)
      Shift.transaction { shifts_to_save.each(&:save!) }
      redirect_to admin_shifts_path, notice: "Configuração salva com sucesso."
    else
      flash.now[:alert] = "Horário inválido. Verifique os horários e evite sobreposição entre turnos."
      render :show, status: :unprocessable_entity
    end
  end

  private

  ##
  # Restringe as ações a administradores autenticados.
  #
  # Não recebe argumentos. Consulta #current_admin, disponibilizado pela
  # autenticação da aplicação. Se houver administrador, permite que a ação
  # continue; caso contrário, redireciona para `new_admin_session_path` com
  # uma mensagem de alerta. Como é um `before_action`, o redirecionamento
  # interrompe o processamento da ação solicitada.
  def exigir_admin
    return if current_admin

    redirect_to new_admin_session_path, alert: "Faça login para continuar."
  end

  ##
  # Carrega ou inicializa um objeto Shift para cada refeição configurável.
  #
  # Não recebe argumentos. Consulta `Shift::MEAL_TYPES` e usa
  # `find_or_initialize_by` para café da manhã, almoço e jantar.
  # Retorna a lista criada por `map` e também a atribui a `@shifts`, usada
  # pelas views e por #configured_shifts. Pode consultar o banco, mas não
  # persiste os objetos que ainda não existem.
  def load_shifts
    @shifts = Shift::MEAL_TYPES.map do |meal_type|
      Shift.find_or_initialize_by(meal_type: meal_type)
    end
  end

  ##
  # Aplica os horários enviados e seleciona os turnos que devem ser validados.
  #
  # Não recebe argumentos. Usa `@shifts`, preparado por #load_shifts, e os
  # atributos permitidos por #shifts_params. Atribui os horários enviados
  # aos objetos em memória e retorna os turnos já persistidos ou com pelo
  # menos um horário preenchido. Assim, campos vazios de refeições ainda
  # não configuradas não são salvos. Não grava no banco; isso ocorre em
  # #update depois que todos os objetos selecionados passam nas validações.
  def configured_shifts
    submitted_shifts = shifts_params
    @shifts.each do |shift|
      attributes = submitted_shifts[shift.meal_type]
      shift.assign_attributes(attributes) if attributes
    end

    @shifts.select do |shift|
      shift.persisted? || [ shift.starts_at, shift.ends_at ].any?(&:present?)
    end
  end

  ##
  # Filtra os parâmetros aceitos para os horários dos turnos.
  #
  # Não recebe argumentos. Lê `params[:shifts]` e permite somente `starts_at`
  # e `ends_at` para `breakfast`, `lunch` e `dinner`; se `shifts` estiver
  # ausente, usa um conjunto vazio de parâmetros. Retorna um objeto de
  # parâmetros permitidos do Rails. Não altera objetos nem grava no banco.
  def shifts_params
    params.fetch(:shifts, ActionController::Parameters.new).permit(
      breakfast: [ :starts_at, :ends_at ],
      lunch: [ :starts_at, :ends_at ],
      dinner: [ :starts_at, :ends_at ]
    )
  end
end
