module MessageTexts
  def message_kind(message_alias)
    case message_alias

    # Restaurant
    when /nome do restaurante está vazio/
      'Nome não pode ser vazio'
    when /campus do restaurante está vazio/
      'Campus não pode ser vazio'
    when /restaurante existente/
      'Restaurante já existente'

    # Turnstile
    when /catracas em operação/
      'Há catracas em operação'
    when /catraca em operação/
      'Um operador está atuando na catraca'
    when /nome da catraca está vazio/
      'Nome não pode ser vazio'
    when /catraca existente/
      'Catraca já existente'

    # Shift configuration
    when /turno inválido/
      "Horário inválido. Verifique os horários e evite sobreposição entre turnos."

    when /credenciais incorretas|incorrect credentials/
      'Matrícula ou senha incorretas.'
    when /matrícula inválida|invalid (admin|operator|student) id/
      'Matrícula inválida.'

    when /recarga realizada/
      'Recarga realizada com sucesso.'
    when /quantidade inválida/
      'Quantidade inválida.'
    when /dados do cartão inválidos/
      'Dados do cartão inválidos.'
    when /extrato vazio/
      'Você ainda não tem lançamentos.'

    when /estudante existente/
      'Matrícula já registrada.'
    when /nome do estudante está vazio/
      'Nome não pode ser vazio.'
    when /senha muito curta/
      'Senha deve ter 8 ou mais caracteres.'

    when /acesso liberado/
      'Acesso liberado'
    when /saldo insuficiente/
      'Saldo insuficiente'
    when /matrícula não cadastrada/
      'Matrícula não cadastrada'

    when /histórico global vazio/
      'Ainda não há histórico de acessos.'

    when /cota inválida/
      'Cota inválida.'

    when /escolha uma catraca/
      "Escolha um ponto de acesso para iniciar a operação."
    when /catraca inativa/
      "O ponto de acesso escolhido está inativo."
    when /catraca já em operação/
      "O ponto de acesso escolhido já está em operação."

    else
      pending "Can't find mapping from \"#{message_alias}\" to a message.\n" +
            "Now, go and add a mapping in #{__FILE__}"
    end
  end
end

World(MessageTexts)
