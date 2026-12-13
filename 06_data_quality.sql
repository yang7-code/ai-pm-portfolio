-- 标注数据分析 | SQLite | 数据源：data/标注分析.db

-- q12_duplicates
SELECT id AS 句子ID, entity AS 实体, COUNT(*) AS 次数
        FROM annotations
        GROUP BY id, entity
        HAVING COUNT(*) > 1;

-- q13_nulls
SELECT COUNT(*) AS 空值行数
        FROM annotations
        WHERE id IS NULL OR sentence IS NULL OR entity IS NULL
           OR label IS NULL OR qc IS NULL;

-- q14_label_kinds
SELECT COUNT(DISTINCT label) AS 标签种类,
               GROUP_CONCAT(DISTINCT label) AS 标签列表
        FROM annotations;
