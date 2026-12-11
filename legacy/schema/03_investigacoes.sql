-- =====================================================================
-- Investigações feitas nos dados do legado
-- Cada bloco sustenta uma decisão registrada em docs/decisions.md
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. Grão do informe diário: combinações duplicadas
--    Resultado (11/12/2026): 3 combinações duplicadas
-- ---------------------------------------------------------------------
SELECT COUNT(*) AS combinacoes_duplicadas
FROM (
    SELECT cnpj_fundo_classe, id_subclasse, dt_comptc
    FROM dw.tb_inf_diario
    GROUP BY cnpj_fundo_classe, id_subclasse, dt_comptc
    HAVING COUNT(*) > 1
) d;


-- ---------------------------------------------------------------------
-- 2. Detalhe das duplicatas
--    Resultado: 2 linhas idênticas (49.963.346/0001-84, 07 e 08/07)
--    e 1 caso "FI" x "CLASSES - FIF" no mesmo dia (37.378.922/0001-47, 09/07)
-- ---------------------------------------------------------------------
SELECT i.*
FROM dw.tb_inf_diario i
JOIN (
    SELECT cnpj_fundo_classe, id_subclasse, dt_comptc
    FROM dw.tb_inf_diario
    GROUP BY cnpj_fundo_classe, id_subclasse, dt_comptc
    HAVING COUNT(*) > 1
) d
    ON  d.cnpj_fundo_classe = i.cnpj_fundo_classe
    AND d.id_subclasse IS NOT DISTINCT FROM i.id_subclasse
    AND d.dt_comptc = i.dt_comptc
ORDER BY i.cnpj_fundo_classe, i.dt_comptc;


-- ---------------------------------------------------------------------
-- 3. Rentabilidade: negativos, zerados e positivos por mês
--    Resultado: outubro com 12.970 negativos (média dos outros meses: 3,6 a 5,8 mil)
--    e zerados no nível normal (45). Queda real do mercado, não erro de dado
-- ---------------------------------------------------------------------
SELECT dt_mes,
       SUM(CASE WHEN pc_rentab_mes < 0 THEN 1 ELSE 0 END) AS negativos,
       SUM(CASE WHEN pc_rentab_mes = 0 THEN 1 ELSE 0 END) AS zerados,
       SUM(CASE WHEN pc_rentab_mes > 0 THEN 1 ELSE 0 END) AS positivos
FROM dw.tb_rpt_rentabilidade_mensal
GROUP BY dt_mes
ORDER BY dt_mes;


-- ---------------------------------------------------------------------
-- 4. Cobertura: último dia informado por fundo (set e out)
--    Resultado: a grande maioria informou até o último dia útil do mês
-- ---------------------------------------------------------------------
SELECT mes, dt_ult, COUNT(*) AS fundos
FROM (
    SELECT cnpj_fundo_classe, id_subclasse,
           DATE_TRUNC('month', dt_comptc)::date AS mes,
           MAX(dt_comptc) AS dt_ult
    FROM dw.tb_inf_diario
    WHERE dt_comptc >= '2026-09-01'
    GROUP BY 1, 2, 3
) x
GROUP BY mes, dt_ult
ORDER BY mes, fundos DESC;


-- ---------------------------------------------------------------------
-- 5. Rentabilidades absurdas (erro de cota na fonte)
--    Resultado: máximo de 1.801.072% em outubro (64.632.548/0001-37)
-- ---------------------------------------------------------------------
SELECT *
FROM dw.tb_rpt_rentabilidade_mensal
ORDER BY pc_rentab_mes DESC
LIMIT 10;


-- ---------------------------------------------------------------------
-- 6. CNPJ sem tratamento não casa com o cadastro
--    Resultado: 0 casamentos
-- ---------------------------------------------------------------------
SELECT COUNT(*) AS casamentos
FROM dw.tb_rpt_captacao_mensal r
JOIN dw.tb_cad_classe c ON c.cnpj_classe = r.cnpj_fundo_classe;


-- ---------------------------------------------------------------------
-- 7. PL por gestor: nenhum real perdido ou duplicado no join
--    Resultado: diferença 0,00 nos 5 meses
-- ---------------------------------------------------------------------
SELECT g.dt_mes, g.pl_gestor, c.pl_captacao, g.pl_gestor - c.pl_captacao AS diferenca
FROM (SELECT dt_mes, SUM(vl_pl_total) AS pl_gestor
      FROM dw.tb_rpt_pl_gestor GROUP BY dt_mes) g
JOIN (SELECT dt_mes, SUM(vl_pl_fim_mes) AS pl_captacao
      FROM dw.tb_rpt_captacao_mensal WHERE vl_pl_fim_mes > 0 GROUP BY dt_mes) c
  ON c.dt_mes = g.dt_mes
ORDER BY g.dt_mes;


-- ---------------------------------------------------------------------
-- 8. PL sem gestor identificado
--    Resultado: 0,02% em todos os meses
-- ---------------------------------------------------------------------
SELECT dt_mes,
       ROUND(SUM(vl_pl_total) / 1e9, 2) AS pl_total_bi,
       ROUND(100 * SUM(CASE WHEN cpf_cnpj_gestor = 'NAO IDENTIFICADO' THEN vl_pl_total ELSE 0 END)
             / SUM(vl_pl_total), 2) AS pc_pl_sem_gestor
FROM dw.tb_rpt_pl_gestor
GROUP BY dt_mes
ORDER BY dt_mes;