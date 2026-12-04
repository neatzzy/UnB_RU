ACCESS_CONTROL_STUDENT_BALANCE_CENTS = 1000
MEAL_COST_CENTS = 450

Dado(/^(?:que )?(?:eu )?sou a aplicação$/) do
  nil
end

Dado(/^(?:que )?existem estudantes com saldo suficiente$/) do
  conta = Account.create!(user: '232065432', password: 'senha123', name: 'Estudante', role: 'student')
  @student_with_balance = conta.student
  @student_with_balance.update!(balance_cents: ACCESS_CONTROL_STUDENT_BALANCE_CENTS)
end

Dado(/^(?:que )?existem estudantes sem saldo suficiente$/) do
  conta = Account.create!(user: '232076543', password: 'senha123', name: 'Estudante', role: 'student')
  @student_without_balance = conta.student
end

Quando(/^(?:eu )?verifico um estudante com saldo suficiente$/) do
  @student_checked = @student_with_balance
  @balance_before_check = @student_checked.balance_cents
  page.driver.browser.post('/access_control/check', registration: @student_checked.id)
end

Então(/^(?:eu )?devo enviar uma mensagem de acesso liberado$/) do
  resposta = page.driver.browser.last_response
  expect(resposta.status).to eq(200)
  expect(JSON.parse(resposta.body)['message']).to eq('Acesso Liberado')
end

Então(/^o saldo do estudante deve ter uma refeição a menos$/) do
  expect(@student_checked.reload.balance_cents).to eq(@balance_before_check - MEAL_COST_CENTS)
end

Então(/^o extrato do estudante deve mostrar uma entrada de refeição$/) do
  lancamento = @student_checked.transactions.debits.last
  expect(lancamento).to be_present
  expect(lancamento.amount_cents).to eq(MEAL_COST_CENTS)
end

Quando(/^(?:eu )?verifico um estudante sem saldo suficiente$/) do
  @student_checked = @student_without_balance
  @balance_before_check = @student_checked.balance_cents
  page.driver.browser.post('/access_control/check', registration: @student_checked.id)
end

Então(/^(?:eu )?devo enviar uma mensagem de bloqueio de estudante$/) do
  resposta = page.driver.browser.last_response
  expect(resposta.status).to eq(403)
  expect(JSON.parse(resposta.body)['message']).to eq('Saldo Insuficiente')
end

Então(/^o saldo do estudante não deve mudar$/) do
  expect(@student_checked.reload.balance_cents).to eq(@balance_before_check)
end

Então(/^o extrato do estudante não deve mostrar entradas$/) do
  expect(@student_checked.transactions.count).to eq(0)
end

Quando(/^(?:eu )?verifico um estudante não cadastrado$/) do
  page.driver.browser.post('/access_control/check', registration: '232054321')
end

Então(/^(?:eu )?devo enviar uma mensagem de estudante não cadastrado$/) do
  resposta = page.driver.browser.last_response
  expect(resposta.status).to eq(404)
  expect(JSON.parse(resposta.body)['message']).to eq('Estudante Não Cadastrado')
end
