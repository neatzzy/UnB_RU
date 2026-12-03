class PainelController < ApplicationController
  before_action :exigir_login
  before_action :exigir_ponto_de_acesso

  def index
  end
end
