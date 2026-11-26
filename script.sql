--------Модуль Б витрины-----
-- 1. Детальная витрина результатов
CREATE OR REPLACE VIEW rep1.v_b_results_detail AS
SELECT
    f.result_id,
    f.event_id,
    e.event_name,
    e.year,
    e.event_date,
    e.stage_type,
    e.city,
    f.comp_id,
    c.competency_name,
    f.category,
    f.region_id,
    r.region_name,
    f.place,
    f.is_medal,
    f.cnt_people,
    f.weight,
    CASE
        WHEN f.is_medal = 1 THEN 'Медальный'
        ELSE 'Немедальный'
    END AS result_type
FROM rep1.stg_fact_results_enriched f
LEFT JOIN rep1.raw_base_events e
    ON f.event_id = e.event_id
LEFT JOIN rep1.raw_base_regions r
    ON f.region_id = r.region_id
LEFT JOIN rep1.stg_competency_html c
    ON f.comp_id = c.comp_id;


-- 2. Общие KPI
CREATE OR REPLACE VIEW rep1.v_b_kpi_overall AS
SELECT
    COUNT(DISTINCT result_id) AS total_results,
    COUNT(DISTINCT event_id) AS total_events,
    COUNT(DISTINCT comp_id) AS total_competencies,
    COUNT(DISTINCT region_id) AS total_regions,
    COUNT(*) FILTER (WHERE is_medal = 1) AS medal_results,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE is_medal = 1)
        / NULLIF(COUNT(*), 0),
        2
    ) AS medal_share_percent,
    SUM(cnt_people) AS total_people,
    ROUND(AVG(place), 2) AS average_place,
    ROUND(
        percentile_cont(0.5) WITHIN GROUP (ORDER BY place)::numeric,
        2
    ) AS median_place
FROM rep1.v_b_results_detail;


-- 3. Аналитика по регионам
CREATE OR REPLACE VIEW rep1.v_b_region_analytics AS
SELECT
    region_id,
    region_name,
    COUNT(DISTINCT result_id) AS total_results,
    COUNT(DISTINCT event_id) AS total_events,
    COUNT(DISTINCT comp_id) AS total_competencies,
    COUNT(*) FILTER (WHERE is_medal = 1) AS medal_results,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE is_medal = 1)
        / NULLIF(COUNT(*), 0),
        2
    ) AS medal_share_percent,
    SUM(cnt_people) AS total_people,
    ROUND(AVG(place), 2) AS average_place
FROM rep1.v_b_results_detail
GROUP BY region_id, region_name;


-- 4. Аналитика по компетенциям
CREATE OR REPLACE VIEW rep1.v_b_competency_analytics AS
SELECT
    comp_id,
    competency_name,
    category,
    COUNT(DISTINCT result_id) AS total_results,
    COUNT(DISTINCT event_id) AS total_events,
    COUNT(DISTINCT region_id) AS total_regions,
    COUNT(*) FILTER (WHERE is_medal = 1) AS medal_results,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE is_medal = 1)
        / NULLIF(COUNT(*), 0),
        2
    ) AS medal_share_percent,
    SUM(cnt_people) AS total_people,
    ROUND(AVG(place), 2) AS average_place
FROM rep1.v_b_results_detail
GROUP BY comp_id, competency_name, category;


-- 5. Динамика по годам и этапам
CREATE OR REPLACE VIEW rep1.v_b_dynamics AS
SELECT
    year,
    stage_type,
    COUNT(DISTINCT result_id) AS total_results,
    COUNT(DISTINCT event_id) AS total_events,
    COUNT(DISTINCT comp_id) AS total_competencies,
    COUNT(DISTINCT region_id) AS total_regions,
    COUNT(*) FILTER (WHERE is_medal = 1) AS medal_results,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE is_medal = 1)
        / NULLIF(COUNT(*), 0),
        2
    ) AS medal_share_percent,
    SUM(cnt_people) AS total_people
FROM rep1.v_b_results_detail
GROUP BY year, stage_type;


CREATE OR REPLACE VIEW rep1.v_b_full AS
SELECT
    d.*,
    c.lead_region_name,
    c.short_description,
    c.status_text,
    c.comment_text
FROM rep1.v_b_results_detail d
LEFT JOIN rep1.stg_competency_html c
    ON d.comp_id = c.comp_id;

