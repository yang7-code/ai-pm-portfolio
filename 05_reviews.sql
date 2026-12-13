-- 标注数据分析 | SQLite | 数据源：data/标注分析.db

-- q11_reviews
SELECT sentiment AS 情感, COUNT(*) AS 数量
        FROM reviews
        GROUP BY sentiment
        ORDER BY 数量 DESC, 情感;

-- q15_reviews_total
SELECT COUNT(*) AS 评论总数 FROM reviews;
