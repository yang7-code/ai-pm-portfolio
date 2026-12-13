-- 标注数据分析 | SQLite | 数据源：data/标注分析.db

-- q1_total
SELECT COUNT(*) AS 标注总数 FROM annotations;

-- q2_sentences
SELECT COUNT(DISTINCT id) AS 句子数 FROM annotations;
