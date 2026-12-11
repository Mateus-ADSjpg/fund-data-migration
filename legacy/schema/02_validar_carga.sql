-- =====================================================================
-- Validação da carga do sistema legado
-- Conferir com os números de docs/exploracao.txt
-- =====================================================================

-- Linhas por tabela
SELECT 'tb_inf_diario' AS tabela, COUNT(*) AS linhas FROM dw.tb_inf_diario
UNION ALL SELECT 'tb_cad_fundo', COUNT(*) FROM dw.tb_cad_fundo
UNION ALL SELECT 'tb_cad_classe', COUNT(*) FROM dw.tb_cad_classe
UNION ALL SELECT 'tb_cad_subclasse', COUNT(*) FROM dw.tb_cad_subclasse;

-- Linhas do informe diário por mês
SELECT DATE_TRUNC('month', dt_comptc)::date AS mes, COUNT(*) AS linhas
FROM dw.tb_inf_diario
GROUP BY 1
ORDER BY 1;