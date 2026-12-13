-- 标注数据分析 | SQLite | 数据源：data/标注分析.db

-- q3_labels
SELECT label AS 标签, COUNT(*) AS 数量
        FROM annotations
        GROUP BY label
        ORDER BY 数量 DESC, 标签;
