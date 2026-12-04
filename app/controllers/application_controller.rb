# Base de todos os controllers: inclui a autenticação (Authentication) e aceita só navegadores modernos.
class ApplicationController < ActionController::Base
  include Authentication

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
end
