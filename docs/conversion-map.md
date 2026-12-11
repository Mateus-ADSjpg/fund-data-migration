# De-para: rotina legada → nova implementação

| Rotina legada | Destino legado | Depende de | Regras escondidas | Nova implementação | Status |
|---|---|---|---|---|---|
| rot_01_resumo_diario | tb_rpt_resumo_diario | — | Exclui fundos com PL <= 0 | | Pendente |
| rot_02_captacao_mensal | tb_rpt_captacao_mensal | — | PL de fechamento = último dia informado no mês; subclasse nula vira '-' | | Pendente |
| rot_03_rentabilidade_mensal | tb_rpt_rentabilidade_mensal | — | Sem mês anterior usa cota do 1º dia; exclui cota zero; % com 4 casas | | Pendente |
| rot_04_pl_gestor | tb_rpt_pl_gestor | rot_02 | CNPJ sem pontuação; cadastro deduplicado pela situação mais recente; classe tem prioridade sobre fundo; sem gestor vira 'NAO IDENTIFICADO'; DISTINCT ON (só PostgreSQL) | | Pendente |
| rot_05_ranking_fundos | tb_rpt_ranking_fundos | rot_02, rot_03 | Só classes (sem subclasse); sem classificação vira 'NAO CLASSIFICADO'; RANK com empate pode passar de 10; lógica de CNPJ duplicada da rot_04 | | Pendente |