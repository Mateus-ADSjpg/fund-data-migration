# Decisões do projeto

Registro das escolhas importantes: o que decidi, por quê, e o que descartei.

| Data | Decisão | Por quê |
|---|---|---|
| 11/12/2026 | Usar dados públicos da CVM: informe diário de fundos (jun a out/2026) e cadastro de fundos, classes e subclasses | Dados reais do setor financeiro, com volume grande (cerca de 540 mil linhas por mês) e atualização mensal, o que permite testar carga incremental |
| 11/12/2026 | Deixar novembro/2026 de fora da primeira carga | Ele vai ser o "mês novo que chegou" para testar a carga incremental |
| 11/12/2026 | Padronizar o CNPJ só com números antes de qualquer cruzamento | No informe diário o CNPJ vem com pontuação (00.017.024/0001-53) e no cadastro vem só com números. Do jeito que vem, nenhum cruzamento bate |
| 11/12/2026 | Investigar os IDs duplicados do cadastro antes de definir as chaves | O registro_fundo tem 91.481 linhas, mas só 90.333 IDs distintos, e o registro_classe tem 4 IDs repetidos. Preciso saber se são linhas idênticas ou versões diferentes do mesmo fundo |
| 11/12/2026 | Definir uma regra para o CNPJ que aparece mais de uma vez no cadastro | Existem 82.539 CNPJs distintos para 91.481 linhas, provavelmente fundos cancelados e registrados de novo |
| 11/12/2026 | Tratar patrimônio negativo como alerta, e não como erro que trava o pipeline | Uma classe aparece com patrimônio de -26,7 milhões. Pode ser legítimo, então o teste de qualidade avisa e não bloqueia |
| 11/12/2026 | Ler o informe em UTF-8 e o cadastro em Latin-1 | Os arquivos da CVM vêm com encodings diferentes. Ler errado quebra os acentos |
| 11/12/2026 | Guardar valores em NUMERIC, e não em FLOAT | A cota tem até 12 casas decimais, e FLOAT acumula erro de arredondamento em somas |
| 11/12/2026 | Tratar a mudança de nome das colunas na fonte | A CVM renomeou CNPJ_FUNDO para CNPJ_FUNDO_CLASSE e TP_FUNDO para TP_FUNDO_CLASSE em 2026. O pipeline precisa aguentar esse tipo de mudança |
| 11/12/2026 | Carregar o legado com COPY do PostgreSQL, desligando as aspas (QUOTE E'\b') | O COPY é muito mais rápido que inserir linha a linha, e os CSVs da CVM não usam aspas. Um nome de fundo com " no meio quebraria a carga |
| 11/12/2026 | Não criar chave primária nas tabelas do legado | O cadastro tem IDs duplicados e muitos sistemas antigos não têm PK. A unicidade vai ser garantida na camada silver |
| 11/12/2026 | O grão do informe diário é CNPJ + subclasse + data, com deduplicação na silver | Encontrei 3 combinações duplicadas em 2,7 milhões de linhas: 2 linhas idênticas (fundo 49.963.346/0001-84, 07 e 08/07) e 1 caso com tipo "FI" e "CLASSES - FIF" no mesmo dia (fundo 37.378.922/0001-47, 09/07), provavelmente o dia da adaptação à RCVM 175 |
| 11/12/2026 | Na duplicata com tipos diferentes, manter "CLASSES - FIF" | É o formato posterior à RCVM 175. Os valores das duas linhas são iguais, então a escolha não altera nenhum número |
| 11/12/2026 | Manter as duplicatas no legado | O legado representa o sistema antigo como ele é. A diferença causada por elas vai aparecer na reconciliação e fica documentada |
| 11/12/2026 | Usar mediana, e não média, para resumir rentabilidade | Um único fundo com cota errada "rendeu" 1.801.072% em outubro e levou a média do mês para 67%. A mediana não é afetada por esses extremos |
| 11/12/2026 | Criar teste de qualidade para rentabilidade acima de 100% no mês (alerta, não bloqueio) | Apareceram cotas claramente erradas na fonte, como 0,0000088 e saltos de 1,00 para 1.416 |
| 11/12/2026 | Mediana negativa em outubro/2026 é real, não erro de dado | Fundos zerados continuaram no nível normal (45) e o arquivo estava completo. O Ibovespa caiu 9,88% no mês e os juros futuros subiram com as eleições |
| 11/12/2026 | Padronizar CNPJ com REPLACE antes do cruzamento com o cadastro | Sem o tratamento, 0 fundos casaram entre o informe e o cadastro. Com ele, só 0,02% do patrimônio ficou sem gestor |
| 11/12/2026 | Deduplicar o cadastro antes do join (registro com situação mais recente) e priorizar o caminho pela classe | Evita multiplicar linhas: a soma do patrimônio por gestor bateu com a da rotina 02 em todos os meses (diferença 0,00) |
| 11/12/2026 | Investigar dupla contagem de FICs na camada gold | O patrimônio somado deu cerca de R$ 14 trilhões. Fundos que investem em outros fundos podem estar sendo contados duas vezes |
| 11/12/2026 | Centralizar o de-para de CNPJ e cadastro numa tabela da silver | A mesma lógica aparece copiada nas rotinas 04 e 05. Na migração ela fica num lugar só |
| 11/12/2026 | Manter RANK (e não ROW_NUMBER) na migração do ranking | Mudar a função altera o resultado em caso de empate, e a reconciliação não bateria |
| 11/12/2026 | Extrair o legado para CSV compactado (.csv.gz), um arquivo por mês no informe diário | Simula a exportação de um sistema antigo e prepara a carga incremental: no futuro chega só o arquivo do mês novo |
| 11/12/2026 | Padronizar todos os arquivos extraídos em UTF-8 | Na origem o cadastro vinha em Latin-1. Assim o Databricks lê tudo do mesmo jeito |
| 11/12/2026 | Gerar manifesto com linhas e hash SHA-256 de cada arquivo | Permite que a bronze confira se recebeu exatamente o que foi enviado |
| 11/12/2026 | Exportar também os relatórios do legado | Eles são o gabarito da reconciliação no Databricks |