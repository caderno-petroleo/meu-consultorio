# Meu consultório: esqueleto do projeto

App pessoal de atendimentos em psicologia. Este arquivo é a anotação do combinado; mudou o plano, mude aqui.

## Regras fixas
- Custo zero: GitHub e Supabase gratuitos.
- Aparelho primeiro: funciona sem internet e sincroniza depois.
- Supabase em São Paulo, só com dados já criptografados.
- GitHub só com código. Nunca dados, backups ou senhas.
- Só pacientes fictícios até os testes acabarem e a LGPD ser confirmada com o CRP ou um advogado.

## Telas
1. Hoje: sessões, mensagens e pendências
2. Agenda: mês, semana, dia, lista; repetição (uma ou as seguintes); serviços; locais; férias; duplicar; quem cancelou; Google Agenda só "Ocupado"
3. Pacientes: ficha, termos, família, prontuário, sessões, anexos, formulários, diário, documentos, financeiro, material restrito
4. Mensagens: lembrete, novo horário, remarcação, falta, avulsas, "Confirmou", histórico; envio pelo agendamento do próprio WhatsApp
5. Financeiro: sessão, mensalidade, pacotes, despesas, previsão, Receita Saúde
6. Modelos: documentos, contrato, anamneses, formulários, posts
7. Ajustes: dados, logo, senha, sincronização, backup, prazo de guarda

## Diário do paciente (etapa 3)
Feed privado entre paciente e psicólogo, numa página separada: texto, foto, desenho e áudio curto. É só um espaço para compartilhar: sem propostas, tarefas nem perguntas. O psicólogo só comenta. Sem curtidas nem contato entre pacientes. Aviso de que não é acompanhado em tempo real. Menores só com autorização do responsável e combinado de sigilo com o adolescente.

## Etapas
- [x] 1. Base: senha, sincronização, backup, termos, guarda, material restrito, espaço do contrato (falta testar no aparelho real)
- [x] Modo demonstração em Ajustes (cria e apaga pacientes fictícios)
- [ ] 2. Dia a dia: completar as telas
  - [x] Agenda: dia, lista, mudar as seguintes, serviços, locais, duplicar, quem cancelou, desfazer, Google só "Ocupado"
  - [x] Pacientes: famílias, anamneses, texto formatado, anexos, planejamento, filtros, importar lista
  - [x] Formulários próprios, exportar lista (protegida por senha), anexos no backup, prazo de guarda ajustável
  - [ ] Mensagens e documentos
  - [ ] Financeiro
  - [x] Endereço próprio: caderno-petroleo.github.io/meu-consultorio (separado do Nossos Rolês). O diário terá outro
- [ ] 3. Etapa 3
  - [ ] Diário: página do paciente, aba do psicólogo e regras do banco prontas e testadas; tabelas criadas no Supabase em 18/12/2026; endereço: diario-pessoal.github.io (constante DIARIO no app.js); falta testar no celular
  - [ ] Reescrita sem nomes, posts, secretária (só agenda, desligada)

## Decisões sobre diário e prontuário
- O diário é um espaço próprio e também pode alimentar o prontuário: nada entra sozinho, o psicólogo escolhe o que registrar.
- O responsável legal pode pedir acesso ao prontuário. Com menores, o app sugere Material restrito e não copia as palavras do adolescente.

## Fora
Grupos e casais. 16 cadastro por link, 24 escalas prontas, 27 formulário por link, 32 documento por link, 44 pagamentos, 45 ditado, 48 sugestões de IA, 49 prontuário por IA, 50 transcrição, 51 site de agendamento, 53 Primeira Sessão, 56 central de avisos, 57 digital e duas etapas.

## Dúvidas para o CRP (setor de Orientação) ou um advogado
1. Guarda: 5 anos (Resolução CFP 1/2009) ou 20 anos (Lei 13.787/2018)? Até a resposta, o app usa 20.
2. App próprio, com dados criptografados em servidor de terceiro (Supabase, São Paulo): o que precisa constar no termo?
3. Registro só digital: precisa de assinatura com certificado digital?
4. Adolescentes: o que o responsável pode ver e quem assina o termo?
5. Diário do paciente: entra no prontuário? Como avisar que não é canal de urgência?
