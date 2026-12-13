-- 标注数据分析 | SQLite | 数据源：data/标注分析.db

-- q4_qc
SELECT qc AS 质检结果, COUNT(*) AS 数量
        FROM annotations
        GROUP BY qc
        ORDER BY 数量 DESC;

-- q5_errors
SELECT id AS 句子ID, sentence AS 句子, entity AS 实体, label AS 标签, note AS 备注
        FROM annotations
        WHERE qc = '错误'
        ORDER BY CAST(id AS INTEGER);

-- q6_label_accuracy
SELECT label AS 标签,
               COUNT(*) AS 标注数,
               SUM(CASE WHEN qc_code = 'OK' THEN 1 ELSE 0 END) AS 正确数,
               SUM(CASE WHEN qc_code = 'ERR' THEN 1 ELSE 0 END) AS 错误数,
               ROUND(1.0 * SUM(CASE WHEN qc_code = 'OK' THEN 1 ELSE 0 END) / COUNT(*), 3) AS 准确率
        FROM annotations
        GROUP BY label
        ORDER BY 准确率 ASC, 标签;

-- q10_overall
SELECT COUNT(*) AS 总数,
               SUM(CASE WHEN qc_code = 'OK' THEN 1 ELSE 0 END) AS 正确数,
               SUM(CASE WHEN qc_code = 'ERR' THEN 1 ELSE 0 END) AS 错误数,
               ROUND(100.0 * SUM(CASE WHEN qc_code = 'OK' THEN 1 ELSE 0 END) / COUNT(*), 1) AS 准确率百分比
        FROM annotations;
