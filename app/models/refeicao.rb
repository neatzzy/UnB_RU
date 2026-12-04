# Cardápio de um turno num restaurante e num dia (#10).
class Refeicao < ApplicationRecord
  belongs_to :restaurante
  belongs_to :tipo_refeicao

  has_many :inscricoes_fastpass, class_name: "InscricaoFastpass", dependent: :destroy
  has_many :transacoes, dependent: :nullify

  validates :data, presence: true
  validates :tipo_refeicao_id, uniqueness: { scope: [ :restaurante_id, :data ] }

  # Rótulo de cada categoria de +itens_extras+, na ordem da tela.
  ROTULOS_CATEGORIAS = {
    "bebidas" => "Bebidas",
    "panificacao" => "Panificação",
    "opcao_extra" => "Opção extra",
    "gordura" => "Gordura",
    "fruta" => "Fruta",
    "salada" => "Salada",
    "molho_para_salada" => "Molho para salada",
    "guarnicao" => "Guarnição",
    "sopa" => "Sopa",
    "torrada" => "Torrada",
    "acompanhamentos" => "Acompanhamentos",
    "sobremesa" => "Sobremesa",
    "bebida" => "Bebida"
  }.freeze

  # Painéis do cardápio, na ordem exibida na tela inicial.
  OPCOES = {
    "Opção padrão" => :opcao_normal,
    "Opção ovolactovegetariana" => :opcao_ovolactovegetariana,
    "Opção vegetariana estrita" => :opcao_vegetariana_estrita
  }.freeze

  # Um painel por opção: o prato da opção seguido dos itens comuns a todas.
  #
  # Argumentos:: nenhum.
  # Retorno:: Array de Hash com +:titulo+ e +:linhas+ (pares de rótulo e texto).
  # Efeitos colaterais:: nenhum.
  def opcoes_estruturadas
    extras = categorias_detalhadas
    OPCOES.map do |titulo, coluna|
      { titulo: titulo, linhas: [ [ rotulo_principal, prato(coluna) ] ] + extras }
    end
  end

  # Rótulo e texto de cada categoria preenchida, na ordem de ROTULOS_CATEGORIAS.
  #
  # Argumentos:: nenhum.
  # Retorno:: Array de pares de rótulo e texto.
  # Efeitos colaterais:: nenhum.
  def categorias_detalhadas
    dados = itens_agrupados
    ROTULOS_CATEGORIAS.filter_map do |chave, rotulo|
      valor = dados[chave]
      [ rotulo, formatar_item(valor) ] if valor.present?
    end
  end

  private

  # Rótulo do prato da opção. O café da manhã não tem prato principal, e sim complemento.
  #
  # Argumentos:: nenhum.
  # Retorno:: "Complemento" ou "Prato principal".
  # Efeitos colaterais:: nenhum.
  def rotulo_principal = tipo_refeicao&.nome == "Café da manhã" ? "Complemento" : "Prato principal"

  # Texto do prato de uma opção.
  #
  # Argumentos:: +coluna+, como +:opcao_normal+.
  # Retorno:: String, ou "Não informado".
  # Efeitos colaterais:: nenhum.
  def prato(coluna) = normalizar_texto(public_send(coluna).presence || "Não informado")

  # Itens extras, com +salada_1+ e +salada_2+ juntas na categoria "salada".
  #
  # Argumentos:: nenhum.
  # Retorno:: Hash.
  # Efeitos colaterais:: nenhum.
  def itens_agrupados
    dados = (itens_extras.presence || {}).dup
    saladas = [ dados.delete("salada_1"), dados.delete("salada_2") ].compact_blank
    dados["salada"] = saladas if saladas.any?
    dados
  end

  # Texto de um item, com as listas separadas por " · ".
  #
  # Argumentos:: +valor+ (String ou Array).
  # Retorno:: String.
  # Efeitos colaterais:: nenhum.
  def formatar_item(valor) = normalizar_texto(valor.is_a?(Array) ? valor.join(" · ") : valor.to_s)

  # Troca o "OU" em maiúsculas dos dados por "ou".
  #
  # Argumentos:: +texto+.
  # Retorno:: String.
  # Efeitos colaterais:: nenhum.
  def normalizar_texto(texto)
    texto.to_s.gsub(/\bOU\b/, "ou")
  end
end
