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
3. Pacientes: ficha, termos, família, prontuário, sessões, anexos, formulários, documentos, financeiro, material restrito
4. Mensagens: lembrete, novo horário, remarcação, falta, avulsas, "Confirmou", histórico; envio pelo agendamento do próprio WhatsApp
5. Financeiro: sessão, mensalidade, pacotes, despesas, previsão, Receita Saúde
6. Modelos: documentos, contrato, anamneses, formulários, posts
7. Ajustes: dados, logo, senha, sincronização, backup, prazo de guarda

## Etapas
- [x] 1. Base: senha, sincronização, backup, termos, guarda, material restrito, espaço do contrato (falta testar no aparelho real)
- [x] Modo demonstração em Ajustes (cria e apaga pacientes fictícios)
- [ ] 2. Dia a dia: completar as telas
  - [x] Agenda: dia, lista, mudar as seguintes, serviços, locais, duplicar, quem cancelou, desfazer, Google só "Ocupado"
  - [x] Pacientes: famílias, anamneses, texto formatado, anexos, planejamento, filtros, importar lista
  - [x] Formulários próprios, exportar lista (protegida por senha), anexos no backup, prazo de guarda ajustável
  - [x] Mensagens: aviso de novo horário, remarcação, cancelamento e falta; agenda do dia só com iniciais; mensagens de cada sessão. Documentos: atestado, laudo, parecer, protocolo de entrega, logo e páginas numeradas
  - [x] Financeiro: pacotes, parcelas, previsão, despesas repetidas, recibos e notas por data de pagamento, planilha para a contadora
  - Fiscal: recebe mais no CPF e também no CNPJ. A contadora emite a partir de dez/2026. De 2027 em diante, no CPF, são dois documentos (orientação do CRP-MG, 17/12/2026): Receita Saúde no dia do pagamento e NFS-e com o CNPJ técnico no mês do atendimento
  - [x] Página da contadora (pasta contabilidade/): convite único, senha própria, meses criptografados, marca de emissão. Dados reais só com o termo de sigilo assinado
  - [x] Endereço próprio: caderno-petroleo.github.io/meu-consultorio (separado do Nossos Rolês).
- [ ] 3. Etapa 3
  - [x] Reescrita sem nomes: no prontuário, nas sessões e em Documentos
  - [ ] Posts, secretária (só agenda, desligada)

## Fora
Diário do paciente (feito e apagado em 18/12/2026: o app é só para uso próprio). Grupos e casais. 16 cadastro por link, 24 escalas prontas, 27 formulário por link, 32 documento por link, 44 pagamentos, 45 ditado, 48 sugestões de IA, 49 prontuário por IA, 50 transcrição, 51 site de agendamento, 53 Primeira Sessão, 56 central de avisos, 57 digital e duas etapas.

## Dúvidas para o CRP (setor de Orientação) ou um advogado
1. Guarda: 5 anos (Resolução CFP 1/2009) ou 20 anos (Lei 13.787/2018)? Até a resposta, o app usa 20.
2. App próprio, com dados criptografados em servidor de terceiro (Supabase, São Paulo): o que precisa constar no termo?
3. Registro só digital: precisa de assinatura com certificado digital?
4. Adolescentes: o que o responsável pode ver e quem assina o termo?
5. Uso de IA para revisar textos clínicos sem nomes: pode, e precisa constar no termo?
