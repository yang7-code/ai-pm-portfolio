-- 标注数据分析 | SQLite | 数据源：data/标注分析.db

-- q7_sentence_quality
SELECT id AS 句子ID,
               COUNT(*) AS 实体数,
               SUM(CASE WHEN qc_code = 'ERR' THEN 1 ELSE 0 END) AS 错误数,
               CASE WHEN SUM(CASE WHEN qc_code = 'ERR' THEN 1 ELSE 0 END) > 0
                    THEN '有错误' ELSE '无错误' END AS 质量状态
        FROM annotations
        GROUP BY id
        ORDER BY CAST(id AS INTEGER);

-- q8_error_types
SELECT entity AS 实体, label AS 标签, note AS 备注,
               CASE
                   WHEN note LIKE '%非机构%' THEN '非实体误标'
                   WHEN note LIKE '%应为地名%' THEN '类别混淆'
                   ELSE '其他'
               END AS 错误类型
        FROM annotations
        WHERE qc_code = 'ERR'
        ORDER BY 实体;

-- q9_label_rank
WITH label_stats AS (
            SELECT label,
                   COUNT(*) AS total,
                   SUM(CASE WHEN qc_code = 'ERR' THEN 1 ELSE 0 END) AS errors,
                   ROUND(1.0 * SUM(CASE WHEN qc_code = 'ERR' THEN 1 ELSE 0 END) / COUNT(*), 3) AS error_rate
            FROM annotations
            GROUP BY label
        )
        SELECT label AS 标签,
               total AS 标注数,
               errors AS 错误数,
               error_rate AS 错误率,
               RANK() OVER (ORDER BY error_rate DESC) AS 错误排名,
               SUM(errors) OVER () AS 错误总数,
               ROUND(1.0 * errors / SUM(errors) OVER (), 3) AS 错误占比
        FROM label_stats
        ORDER BY 错误排名, 标签;

-- q12_duplicates
SELECT id AS 句子ID, entity AS 实体, COUNT(*) AS 次数
        FROM annotations
        GROUP BY id, entity
        HAVING COUNT(*) > 1;
