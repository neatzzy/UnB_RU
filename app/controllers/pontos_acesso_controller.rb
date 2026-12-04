# Cadastro e edição dos pontos de acesso (catracas), restrito a administradores.
class PontosAcessoController < ApplicationController
  before_action :exigir_administrador
  before_action :buscar_ponto, only: [ :edit, :update ]

  # GET /pontos-de-acesso
  #
  # Lista os pontos de acesso e exibe o formulário de cadastro.
  # Argumentos: nenhum.
  # Retorno: renderiza +index+.
  # Efeitos: nenhum no banco.
  def index
    @ponto_acesso = PontoAcesso.new(status: "Ativo")
    carregar_dados
  end

  # POST /pontos-de-acesso
  #
  # Cadastra um novo ponto de acesso.
  # Argumentos: +params[:ponto_acesso]+ (ver +ponto_params+).
  # Retorno: redireciona à listagem se salvou; senão renderiza +index+ com 422.
  # Efeitos: grava o ponto de acesso no banco.
  def create
    @ponto_acesso = PontoAcesso.new(ponto_params)
    if @ponto_acesso.save
      redirect_to pontos_acesso_path,
        notice: "Ponto de acesso cadastrado com sucesso."
    else
      carregar_dados
      render :index, status: :unprocessable_content
    end
  end

  # GET /pontos-de-acesso/:id/editar
  #
  # Exibe o formulário de edição.
  # Argumentos: +params[:id]+.
  # Retorno: renderiza +edit+; 404 se o ponto não existe.
  # Efeitos: nenhum.
  def edit
    carregar_dados
  end

  # PATCH /pontos-de-acesso/:id
  #
  # Atualiza um ponto de acesso (status, modalidade, restaurante etc.).
  # Argumentos: +params[:id]+ e +params[:ponto_acesso]+.
  # Retorno: redireciona à listagem se salvou; senão renderiza +edit+ com 422.
  # Efeitos: altera o ponto de acesso no banco.
  def update
    if @ponto_acesso.update(ponto_params)
      redirect_to pontos_acesso_path,
        notice: "Ponto de acesso atualizado com sucesso."
    else
      carregar_dados
      render :edit, status: :unprocessable_content
    end
  end

  private

  # Carrega o ponto indicado na rota.
  #
  # Argumentos: +params[:id]+.
  # Retorno: o +PontoAcesso+; lança +RecordNotFound+ (404) se não existir.
  # Efeitos: nenhum.
  def buscar_ponto
    @ponto_acesso = PontoAcesso.find(params[:id])
  end

  # Prepara restaurantes e pontos usados pelas telas.
  #
  # Argumentos: nenhum.
  # Retorno: define +@restaurantes+ e +@pontos_acesso+ ordenados.
  # Efeitos: nenhum.
  def carregar_dados
    @restaurantes = Restaurante.order(:nome)
    @pontos_acesso = PontoAcesso.includes(:restaurante).order(:identificador)
  end

  # Filtra os atributos permitidos do formulário.
  #
  # Argumentos: +params[:ponto_acesso]+.
  # Retorno: parâmetros permitidos; lança +ParameterMissing+ (400) se faltar a chave.
  # Efeitos: nenhum.
  def ponto_params
    params.require(:ponto_acesso).permit(
      :identificador, :nome, :campus, :status, :modalidade, :restaurante_id
    )
  end
end
