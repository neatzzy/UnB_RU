# Helpers da tela do FastPass (#13 e #14).
module FastpassHelper
  # Mensagem do painel de resultado (#14). Inscrição ainda "inscrito" depois do horário de
  # divulgação quer dizer que o sorteio ainda não rodou.
  #
  # Argumentos:: +inscricao+.
  # Retorno:: String com a mensagem do status. Status sem mensagem levanta ArgumentError, em vez de
  #           aparecer para o aluno como "processando".
  # Efeitos colaterais:: nenhum.
  def mensagem_do_resultado(inscricao)
    if inscricao.contemplado? then "Você ganhou o FastPass!"
    elsif inscricao.nao_contemplado? then "Você não ganhou o FastPass. Boa sorte na próxima vez."
    elsif inscricao.inscrito? then "O resultado do sorteio ainda está sendo processado. Volte em instantes."
    else raise ArgumentError, "status sem mensagem de resultado: #{inscricao.status}"
    end
  end
end
