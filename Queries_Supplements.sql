-- =====================================================================
-- SUPPLEMENTS DATABASE: 100 QUERIES, FROM EASY TO ADVANCED
-- Every query has a numbered question above it.
--
-- LEVEL 1  Explore the database                 (Q1-Q11)
-- LEVEL 2  Filter rows (WHERE, LIKE, IN)        (Q12-Q23)
-- LEVEL 3  Count and summarise (GROUP BY)       (Q24-Q32)
-- LEVEL 4  Combine tables (JOIN)                (Q33-Q51)
-- LEVEL 5  Calculations and CASE                (Q52-Q67)
-- LEVEL 6  Subqueries, CTEs, window functions   (Q68-Q86)
-- LEVEL 7  Views, data checks, changing data    (Q87-Q100)
--
-- Units: vitamin C, iron, zinc, magnesium = mg. Food amounts are PER
-- SERVING; the serving_desc column shows the serving size.
-- To try another group, change the text 'Adult female 19-50' etc.
-- Group names: Toddler 1-3, Child 4-8, Pre-teen 9-13, Teen male 14-18,
--   Teen female 14-18, Pregnant teen 14-18, Adult male 19-50,
--   Adult female 19-50, Pregnant female 19-50, Lactating female 19-50,
--   Senior male 51+, Senior female 51+
-- Nutrient IDs used below: 1 vitamin D3, 3 magnesium, 5 zinc, 9 iron,
--   12 vitamin C, 17 protein, 18 creatine
-- =====================================================================

USE supplements;


-- =====================================================================
-- LEVEL 1  EXPLORE THE DATABASE
-- =====================================================================

-- Q1: Which tables are in the database?
SHOW TABLES;

-- Q2: Which columns does the nutrient table have?
DESCRIBE dim_nutrient;

-- Q3: Which columns does the source (food/supplement) table have?
DESCRIBE dim_source;

-- Q4: What is in the nutrient table?
SELECT *
FROM dim_nutrient;

-- Q5: What are the name and unit of every nutrient?
SELECT nutrient_name, unit
FROM dim_nutrient;

-- Q6: Which source types exist (food, herb, supplement...)?
SELECT DISTINCT source_type
FROM dim_source;

-- Q7: What are the first 10 sources in alphabetical order?
SELECT source_name
FROM dim_source
ORDER BY source_name
LIMIT 10;

-- Q8: Which age groups exist, youngest first?
SELECT group_label, sex, age_min, age_max, is_pregnant
FROM dim_demographic
ORDER BY age_min, sex, is_pregnant;

-- Q9: Which ethnicity groups are in the database?
SELECT *
FROM dim_ethnicity;

-- Q10: Which food groups exist?
SELECT DISTINCT food_group
FROM dim_source
WHERE food_group IS NOT NULL
ORDER BY food_group;

-- Q11: Which conditions are in the database, grouped by body system?
SELECT body_system, condition_name
FROM dim_condition
ORDER BY body_system, condition_name;


-- =====================================================================
-- LEVEL 2  FILTER ROWS
-- =====================================================================

-- Q12: Which nutrients are minerals, sorted A-Z?
SELECT nutrient_name, unit
FROM dim_nutrient
WHERE category = 'mineral'
ORDER BY nutrient_name;

-- Q13: Which nutrients are vitamins, sorted A-Z?
SELECT nutrient_name, unit
FROM dim_nutrient
WHERE category = 'vitamin'
ORDER BY nutrient_name;

-- Q14: Which nutrients are measured in micrograms (mcg)?
SELECT nutrient_name, category
FROM dim_nutrient
WHERE unit = 'mcg'
ORDER BY nutrient_name;

-- Q15: Which groups are pregnant?
SELECT group_label, age_min, age_max
FROM dim_demographic
WHERE is_pregnant = 1;

-- Q16: Which groups are female (including pregnant groups)?
SELECT group_label, age_min, age_max, is_pregnant
FROM dim_demographic
WHERE group_label LIKE '%female%' OR is_pregnant = 1
ORDER BY age_min;

-- Q17: Which conditions affect the nervous system?
SELECT condition_name, typical_signs
FROM dim_condition
WHERE body_system = 'nervous';

-- Q18: Which conditions list fatigue as a typical sign?
SELECT condition_name, body_system, typical_signs
FROM dim_condition
WHERE typical_signs LIKE '%fatigue%';

-- Q19: Which sources have "oil" or "seed" in their name?
SELECT source_name, source_type
FROM dim_source
WHERE source_name LIKE '%oil%' OR source_name LIKE '%seed%';

-- Q20: Which sources are fish or meat?
SELECT source_name, food_group
FROM dim_source
WHERE food_group IN ('fish_seafood', 'meat_poultry');

-- Q21: Which sources are supplements, and what is one dose?
SELECT source_name, serving_desc
FROM dim_source
WHERE source_type = 'supplement'
ORDER BY source_name;

-- Q22: What are vitamin C, iron and zinc in the nutrient table?
SELECT *
FROM dim_nutrient
WHERE nutrient_name IN ('Vitamin C', 'Iron', 'Zinc');

-- Q23: Which ethnicity risks are rated High?
SELECT *
FROM fact_ethnicity_risk
WHERE risk_level = 'High';


-- =====================================================================
-- LEVEL 3  COUNT AND SUMMARISE
-- =====================================================================

-- Q24: How many sources are there in total?
SELECT COUNT(*) AS total_sources
FROM dim_source;

-- Q25: How many sources are there of each type?
SELECT source_type, COUNT(*) AS how_many
FROM dim_source
GROUP BY source_type
ORDER BY how_many DESC;

-- Q26: How many sources are in each food group?
SELECT food_group, COUNT(*) AS how_many
FROM dim_source
WHERE food_group IS NOT NULL
GROUP BY food_group
ORDER BY how_many DESC;

-- Q27: How many nutrients are in each category?
SELECT category, COUNT(*) AS how_many
FROM dim_nutrient
GROUP BY category
ORDER BY how_many DESC;

-- Q28: How many conditions does each body system have?
SELECT body_system, COUNT(*) AS conditions
FROM dim_condition
GROUP BY body_system
ORDER BY conditions DESC;

-- Q29: What are the lowest, highest and average magnesium amounts per serving in all sources?
SELECT MIN(amount_per_serving) AS lowest_per_serving,
       MAX(amount_per_serving) AS highest_per_serving,
       ROUND(AVG(amount_per_serving), 1) AS average_per_serving
FROM fact_source_nutrient
WHERE nutrient_id = 3;

-- Q30: How many ethnicity risks are High and how many are Moderate?
SELECT risk_level, COUNT(*) AS how_many
FROM fact_ethnicity_risk
GROUP BY risk_level;

-- Q31: How many food amounts come from each data basis (e.g. usda_approx)?
SELECT data_basis, COUNT(*) AS how_many
FROM fact_source_nutrient
GROUP BY data_basis
ORDER BY how_many DESC;

-- Q32: How many rows does every table have?
SELECT 'dim_nutrient' AS table_name, COUNT(*) AS row_count FROM dim_nutrient
UNION ALL SELECT 'dim_demographic', COUNT(*) FROM dim_demographic
UNION ALL SELECT 'dim_condition', COUNT(*) FROM dim_condition
UNION ALL SELECT 'dim_source', COUNT(*) FROM dim_source
UNION ALL SELECT 'dim_ethnicity', COUNT(*) FROM dim_ethnicity
UNION ALL SELECT 'fact_nutrient_requirement', COUNT(*) FROM fact_nutrient_requirement
UNION ALL SELECT 'fact_condition_deficiency', COUNT(*) FROM fact_condition_deficiency
UNION ALL SELECT 'fact_source_nutrient', COUNT(*) FROM fact_source_nutrient
UNION ALL SELECT 'fact_ethnicity_risk', COUNT(*) FROM fact_ethnicity_risk
UNION ALL SELECT 'fact_intake_guideline', COUNT(*) FROM fact_intake_guideline
UNION ALL SELECT 'fact_vitamin_d_guideline', COUNT(*) FROM fact_vitamin_d_guideline;


-- =====================================================================
-- LEVEL 4  COMBINE TABLES (JOIN)
-- =====================================================================

-- Q33: What does an adult woman (19-50) need per day?
SELECT n.nutrient_name, r.rda_amount, n.unit
FROM fact_nutrient_requirement r
JOIN dim_nutrient n    ON n.nutrient_id = r.nutrient_id
JOIN dim_demographic d ON d.demographic_id = r.demographic_id
WHERE d.group_label = 'Adult female 19-50'
ORDER BY n.nutrient_name;

-- Q34: What is the minimum daily amount (RDA) of vitamin C, iron and zinc for each age group?
SELECT n.nutrient_name, d.group_label, d.age_min, d.age_max,
       r.rda_amount AS minimum_per_day, n.unit
FROM fact_nutrient_requirement r
JOIN dim_demographic d ON d.demographic_id = r.demographic_id
JOIN dim_nutrient n    ON n.nutrient_id = r.nutrient_id
WHERE n.nutrient_name IN ('Vitamin C', 'Iron', 'Zinc')
ORDER BY n.nutrient_name, d.age_min, d.sex, d.is_pregnant;

-- Q35: What is the minimum amount (RDA/AI) of EVERY vitamin and mineral that each age group needs per day, side by side?
SELECT d.group_label, d.sex, d.age_min, d.age_max,
       MAX(CASE WHEN n.nutrient_id = 1  THEN r.rda_amount END) AS vitamin_d3_mcg,
       MAX(CASE WHEN n.nutrient_id = 2  THEN r.rda_amount END) AS vitamin_k_mcg,
       MAX(CASE WHEN n.nutrient_id = 6  THEN r.rda_amount END) AS vitamin_b12_mcg,
       MAX(CASE WHEN n.nutrient_id = 7  THEN r.rda_amount END) AS vitamin_b1_mg,
       MAX(CASE WHEN n.nutrient_id = 13 THEN r.rda_amount END) AS vitamin_b6_mg,
       MAX(CASE WHEN n.nutrient_id = 16 THEN r.rda_amount END) AS biotin_mcg,
       MAX(CASE WHEN n.nutrient_id = 10 THEN r.rda_amount END) AS folate_mcg,
       MAX(CASE WHEN n.nutrient_id = 12 THEN r.rda_amount END) AS vitamin_c_mg,
       MAX(CASE WHEN n.nutrient_id = 3  THEN r.rda_amount END) AS magnesium_mg,
       MAX(CASE WHEN n.nutrient_id = 4  THEN r.rda_amount END) AS potassium_mg,
       MAX(CASE WHEN n.nutrient_id = 11 THEN r.rda_amount END) AS calcium_mg,
       MAX(CASE WHEN n.nutrient_id = 5  THEN r.rda_amount END) AS zinc_mg,
       MAX(CASE WHEN n.nutrient_id = 9  THEN r.rda_amount END) AS iron_mg,
       MAX(CASE WHEN n.nutrient_id = 8  THEN r.rda_amount END) AS iodine_mcg,
       MAX(CASE WHEN n.nutrient_id = 15 THEN r.rda_amount END) AS selenium_mcg
FROM fact_nutrient_requirement r
JOIN dim_demographic d ON d.demographic_id = r.demographic_id
JOIN dim_nutrient n    ON n.nutrient_id = r.nutrient_id
WHERE n.category IN ('vitamin', 'mineral')
GROUP BY d.demographic_id, d.group_label, d.sex, d.age_min, d.age_max, d.is_pregnant
ORDER BY d.age_min, d.sex, d.is_pregnant;

-- Q36: How do the daily needs of adult men and adult women (19-50) differ for every vitamin and mineral?
SELECT n.nutrient_name, n.unit,
       m.rda_amount AS men,
       f.rda_amount AS women,
       f.rda_amount - m.rda_amount AS women_minus_men
FROM fact_nutrient_requirement m
JOIN fact_nutrient_requirement f ON f.nutrient_id = m.nutrient_id
JOIN dim_nutrient n ON n.nutrient_id = m.nutrient_id
WHERE m.demographic_id = (SELECT demographic_id FROM dim_demographic WHERE group_label = 'Adult male 19-50')
  AND f.demographic_id = (SELECT demographic_id FROM dim_demographic WHERE group_label = 'Adult female 19-50')
  AND n.category IN ('vitamin', 'mineral')
ORDER BY n.category, n.nutrient_name;

-- Q37: Which nutrients are linked to muscle cramps, strongest first?
SELECT c.condition_name, n.nutrient_name, f.association_strength
FROM fact_condition_deficiency f
JOIN dim_condition c ON c.condition_id = f.condition_id
JOIN dim_nutrient n  ON n.nutrient_id = f.nutrient_id
WHERE c.condition_name LIKE '%cramps%'
ORDER BY f.association_strength DESC;

-- Q38: Which 5 sources contain the most magnesium?
SELECT s.source_name, s.serving_desc, fs.amount_per_serving, n.unit
FROM fact_source_nutrient fs
JOIN dim_source s   ON s.source_id = fs.source_id
JOIN dim_nutrient n ON n.nutrient_id = fs.nutrient_id
WHERE n.nutrient_name = 'Magnesium'
ORDER BY fs.amount_per_serving DESC
LIMIT 5;

-- Q39: Which sources contain 50 to 200 mg of magnesium per serving, and how big is one serving?
SELECT s.source_name, s.serving_desc, fs.amount_per_serving AS magnesium_mg
FROM fact_source_nutrient fs
JOIN dim_source s ON s.source_id = fs.source_id
WHERE fs.nutrient_id = 3
  AND fs.amount_per_serving BETWEEN 50 AND 200
ORDER BY fs.amount_per_serving DESC;

-- Q40: What is the average, lowest and highest magnesium per serving for each source type?
SELECT s.source_type,
       ROUND(AVG(fs.amount_per_serving), 1) AS avg_mg_per_serving,
       MIN(fs.amount_per_serving) AS min_mg_per_serving,
       MAX(fs.amount_per_serving) AS max_mg_per_serving
FROM fact_source_nutrient fs
JOIN dim_source s ON s.source_id = fs.source_id
WHERE fs.nutrient_id = 3
GROUP BY s.source_type;

-- Q41: Which conditions are linked to 4 or more nutrients?
SELECT c.condition_name, COUNT(*) AS nutrient_count
FROM fact_condition_deficiency f
JOIN dim_condition c ON c.condition_id = f.condition_id
GROUP BY c.condition_id, c.condition_name
HAVING COUNT(*) >= 4
ORDER BY nutrient_count DESC;

-- Q42: Which 5 nutrients are linked to the most conditions?
SELECT n.nutrient_name, COUNT(*) AS condition_count
FROM fact_condition_deficiency f
JOIN dim_nutrient n ON n.nutrient_id = f.nutrient_id
GROUP BY n.nutrient_id, n.nutrient_name
ORDER BY condition_count DESC
LIMIT 5;

-- Q43: Which nutrient risks does each ethnicity group have?
SELECT e.ethnicity_group, n.nutrient_name, er.risk_level, er.reason
FROM fact_ethnicity_risk er
JOIN dim_ethnicity e ON e.ethnicity_id = er.ethnicity_id
JOIN dim_nutrient n  ON n.nutrient_id = er.nutrient_id
ORDER BY e.ethnicity_group, er.risk_level;

-- Q44: How many risks does each ethnicity group have, and how many of them are High?
SELECT e.ethnicity_group,
       COUNT(*) AS total_risks,
       SUM(er.risk_level = 'High') AS high_risks
FROM fact_ethnicity_risk er
JOIN dim_ethnicity e ON e.ethnicity_id = er.ethnicity_id
GROUP BY e.ethnicity_id, e.ethnicity_group
ORDER BY total_risks DESC;

-- Q45: How many sources contain each nutrient (0 = no source yet)?
SELECT n.nutrient_name, COUNT(fs.source_id) AS source_count
FROM dim_nutrient n
LEFT JOIN fact_source_nutrient fs ON fs.nutrient_id = n.nutrient_id
GROUP BY n.nutrient_id, n.nutrient_name
ORDER BY source_count DESC;

-- Q46: Which 5 foods contain the most vitamin C per serving?
SELECT s.source_name, s.serving_desc, fs.amount_per_serving AS vitamin_c_mg
FROM fact_source_nutrient fs
JOIN dim_source s ON s.source_id = fs.source_id
WHERE fs.nutrient_id = 12 AND s.source_type <> 'supplement'
ORDER BY fs.amount_per_serving DESC
LIMIT 5;

-- Q47: Which 5 foods contain the most iron per serving?
SELECT s.source_name, s.serving_desc, fs.amount_per_serving AS iron_mg
FROM fact_source_nutrient fs
JOIN dim_source s ON s.source_id = fs.source_id
WHERE fs.nutrient_id = 9 AND s.source_type <> 'supplement'
ORDER BY fs.amount_per_serving DESC
LIMIT 5;

-- Q48: Which 5 foods contain the most zinc per serving?
SELECT s.source_name, s.serving_desc, fs.amount_per_serving AS zinc_mg
FROM fact_source_nutrient fs
JOIN dim_source s ON s.source_id = fs.source_id
WHERE fs.nutrient_id = 5 AND s.source_type <> 'supplement'
ORDER BY fs.amount_per_serving DESC
LIMIT 5;

-- Q49: Which conditions are linked to a shortage of vitamin C, iron or zinc?
SELECT n.nutrient_name, c.condition_name, c.body_system, f.association_strength
FROM fact_condition_deficiency f
JOIN dim_condition c ON c.condition_id = f.condition_id
JOIN dim_nutrient n  ON n.nutrient_id = f.nutrient_id
WHERE n.nutrient_name IN ('Vitamin C', 'Iron', 'Zinc')
ORDER BY n.nutrient_name, f.association_strength DESC;

-- Q50: Which ethnicity groups have a risk for vitamin C, iron or zinc?
SELECT n.nutrient_name, e.ethnicity_group, er.risk_level, er.reason
FROM fact_ethnicity_risk er
JOIN dim_ethnicity e ON e.ethnicity_id = er.ethnicity_id
JOIN dim_nutrient n  ON n.nutrient_id = er.nutrient_id
WHERE n.nutrient_name IN ('Vitamin C', 'Iron', 'Zinc')
ORDER BY n.nutrient_name, er.risk_level;

-- Q51: Which food group gives the most iron per serving on average?
SELECT s.food_group,
       COUNT(*) AS foods,
       ROUND(AVG(fs.amount_per_serving), 1) AS avg_iron_mg
FROM fact_source_nutrient fs
JOIN dim_source s ON s.source_id = fs.source_id
WHERE fs.nutrient_id = 9 AND s.source_type <> 'supplement'
GROUP BY s.food_group
ORDER BY avg_iron_mg DESC;


-- =====================================================================
-- LEVEL 5  CALCULATIONS AND CASE
-- =====================================================================

-- Q52: How much more does a pregnant woman need than a non-pregnant woman (19-50)?
SELECT n.nutrient_name, n.unit,
       np.rda_amount AS not_pregnant,
       p.rda_amount  AS pregnant,
       ROUND(p.rda_amount / np.rda_amount, 2) AS ratio
FROM fact_nutrient_requirement np
JOIN fact_nutrient_requirement p ON p.nutrient_id = np.nutrient_id
JOIN dim_nutrient n ON n.nutrient_id = np.nutrient_id
WHERE np.demographic_id = (SELECT demographic_id FROM dim_demographic WHERE group_label = 'Adult female 19-50')
  AND p.demographic_id  = (SELECT demographic_id FROM dim_demographic WHERE group_label = 'Pregnant female 19-50')
ORDER BY ratio DESC;

-- Q53: How much more vitamin C, iron and zinc does a pregnant teen need than a non-pregnant teen girl?
SELECT n.nutrient_name, n.unit,
       t.rda_amount AS teen_female,
       p.rda_amount AS pregnant_teen,
       p.rda_amount - t.rda_amount AS extra_per_day
FROM fact_nutrient_requirement t
JOIN fact_nutrient_requirement p ON p.nutrient_id = t.nutrient_id
JOIN dim_nutrient n ON n.nutrient_id = t.nutrient_id
WHERE t.demographic_id = (SELECT demographic_id FROM dim_demographic WHERE group_label = 'Teen female 14-18')
  AND p.demographic_id = (SELECT demographic_id FROM dim_demographic WHERE group_label = 'Pregnant teen 14-18')
  AND n.nutrient_name IN ('Vitamin C', 'Iron', 'Zinc');

-- Q54: How do the needs of a breastfeeding woman differ from a non-pregnant woman (19-50)?
SELECT n.nutrient_name, n.unit,
       a.rda_amount AS adult_female,
       l.rda_amount AS lactating,
       l.rda_amount - a.rda_amount AS difference
FROM fact_nutrient_requirement a
JOIN fact_nutrient_requirement l ON l.nutrient_id = a.nutrient_id
JOIN dim_nutrient n ON n.nutrient_id = a.nutrient_id
WHERE a.demographic_id = (SELECT demographic_id FROM dim_demographic WHERE group_label = 'Adult female 19-50')
  AND l.demographic_id = (SELECT demographic_id FROM dim_demographic WHERE group_label = 'Lactating female 19-50')
ORDER BY difference DESC;

-- Q55: Which needs change when a woman turns 51 (Senior female vs Adult female)?
SELECT n.nutrient_name, n.unit,
       a.rda_amount AS adult_female_19_50,
       s.rda_amount AS senior_female_51,
       s.rda_amount - a.rda_amount AS change_per_day
FROM fact_nutrient_requirement a
JOIN fact_nutrient_requirement s ON s.nutrient_id = a.nutrient_id
JOIN dim_nutrient n ON n.nutrient_id = a.nutrient_id
WHERE a.demographic_id = (SELECT demographic_id FROM dim_demographic WHERE group_label = 'Adult female 19-50')
  AND s.demographic_id = (SELECT demographic_id FROM dim_demographic WHERE group_label = 'Senior female 51+')
  AND s.rda_amount <> a.rda_amount
ORDER BY n.nutrient_name;

-- Q56: How many times higher is Dr. Berg's amount than the official RDA?
SELECT d.group_label, n.nutrient_name, n.unit,
       r.rda_amount, r.berg_suggested_amount,
       ROUND(r.berg_suggested_amount / r.rda_amount, 1) AS times_rda
FROM fact_nutrient_requirement r
JOIN dim_demographic d ON d.demographic_id = r.demographic_id
JOIN dim_nutrient n    ON n.nutrient_id = r.nutrient_id
WHERE r.berg_suggested_amount IS NOT NULL
ORDER BY times_rda DESC;

-- Q57: What are the vitamin D RDA and Berg amounts in IU (1 mcg = 40 IU)?
SELECT d.group_label, d.sex,
       r.rda_amount * 40 AS rda_iu,
       r.berg_suggested_amount * 40 AS berg_iu
FROM fact_nutrient_requirement r
JOIN dim_demographic d ON d.demographic_id = r.demographic_id
WHERE r.nutrient_id = 1;

-- Q58: How many grams of protein per kg body weight does each group need?
SELECT d.group_label, d.sex, d.ref_weight_kg,
       g.official_amount AS protein_g,
       ROUND(g.official_amount / d.ref_weight_kg, 2) AS g_per_kg
FROM fact_intake_guideline g
JOIN dim_demographic d ON d.demographic_id = g.demographic_id
WHERE g.nutrient_id = 17;

-- Q59: Is one serving of each food Low, Medium or High in magnesium?
SELECT s.source_name, s.serving_desc, fs.amount_per_serving AS magnesium_mg,
       CASE WHEN fs.amount_per_serving < 30  THEN 'Low'
            WHEN fs.amount_per_serving < 100 THEN 'Medium'
            ELSE 'High' END AS magnesium_level
FROM fact_source_nutrient fs
JOIN dim_source s ON s.source_id = fs.source_id
WHERE fs.nutrient_id = 3 AND s.source_type <> 'supplement'
ORDER BY fs.amount_per_serving DESC;

-- Q60: Is one serving of each food Low, Medium or High in iron for an adult woman (% of her daily need)?
SELECT s.source_name, s.serving_desc, fs.amount_per_serving AS iron_mg,
       ROUND(100 * fs.amount_per_serving / r.rda_amount, 1) AS pct_of_daily_need,
       CASE WHEN 100 * fs.amount_per_serving / r.rda_amount < 10 THEN 'Low'
            WHEN 100 * fs.amount_per_serving / r.rda_amount < 25 THEN 'Medium'
            ELSE 'High' END AS iron_level
FROM fact_source_nutrient fs
JOIN dim_source s ON s.source_id = fs.source_id
JOIN fact_nutrient_requirement r
  ON r.nutrient_id = fs.nutrient_id
 AND r.demographic_id = (SELECT demographic_id FROM dim_demographic
                         WHERE group_label = 'Adult female 19-50')
WHERE fs.nutrient_id = 9 AND s.source_type <> 'supplement'
ORDER BY pct_of_daily_need DESC;

-- Q61: What percentage of an adult woman's daily need is in one serving of each food (top 20)?
SELECT s.source_name, s.serving_desc, n.nutrient_name,
       ROUND(100 * fs.amount_per_serving / r.rda_amount, 1) AS pct_of_rda
FROM fact_source_nutrient fs
JOIN dim_source s   ON s.source_id = fs.source_id
JOIN dim_nutrient n ON n.nutrient_id = fs.nutrient_id
JOIN fact_nutrient_requirement r
  ON r.nutrient_id = fs.nutrient_id
 AND r.demographic_id = (SELECT demographic_id FROM dim_demographic
                         WHERE group_label = 'Adult female 19-50')
WHERE s.source_type <> 'supplement'
ORDER BY pct_of_rda DESC
LIMIT 20;

-- Q62: How many servings of each food does an adult woman need for her daily magnesium?
SELECT s.source_name, s.serving_desc,
       ROUND(r.rda_amount / fs.amount_per_serving, 1) AS servings_needed
FROM fact_source_nutrient fs
JOIN dim_source s ON s.source_id = fs.source_id
JOIN fact_nutrient_requirement r
  ON r.nutrient_id = fs.nutrient_id
 AND r.demographic_id = (SELECT demographic_id FROM dim_demographic
                         WHERE group_label = 'Adult female 19-50')
WHERE fs.nutrient_id = 3 AND s.source_type <> 'supplement'
ORDER BY servings_needed;

-- Q63: How many servings of each food does a pregnant woman need for her daily iron?
SELECT s.source_name, s.serving_desc, fs.amount_per_serving AS iron_mg,
       r.rda_amount AS daily_need_mg,
       ROUND(r.rda_amount / NULLIF(fs.amount_per_serving, 0), 1) AS servings_needed
FROM fact_source_nutrient fs
JOIN dim_source s ON s.source_id = fs.source_id
JOIN fact_nutrient_requirement r
  ON r.nutrient_id = fs.nutrient_id
 AND r.demographic_id = (SELECT demographic_id FROM dim_demographic
                         WHERE group_label = 'Pregnant female 19-50')
WHERE fs.nutrient_id = 9 AND s.source_type <> 'supplement'
ORDER BY servings_needed;

-- Q64: How many times an adult woman's daily need is in one dose of each supplement?
SELECT s.source_name, s.serving_desc, n.nutrient_name, fs.amount_per_serving, n.unit,
       ROUND(fs.amount_per_serving / r.rda_amount, 1) AS times_rda
FROM fact_source_nutrient fs
JOIN dim_source s   ON s.source_id = fs.source_id AND s.source_type = 'supplement'
JOIN dim_nutrient n ON n.nutrient_id = fs.nutrient_id
JOIN fact_nutrient_requirement r
  ON r.nutrient_id = fs.nutrient_id
 AND r.demographic_id = (SELECT demographic_id FROM dim_demographic
                         WHERE group_label = 'Adult female 19-50')
ORDER BY times_rda DESC;

-- Q65: How much protein and creatine does one serving of fish and meat contain, side by side?
SELECT s.source_name, s.serving_desc,
       MAX(CASE WHEN fs.nutrient_id = 17 THEN fs.amount_per_serving END) AS protein_g,
       MAX(CASE WHEN fs.nutrient_id = 18 THEN fs.amount_per_serving END) AS creatine_g
FROM fact_source_nutrient fs
JOIN dim_source s ON s.source_id = fs.source_id
WHERE fs.nutrient_id IN (17, 18)
  AND s.food_group IN ('fish_seafood', 'meat_poultry')
GROUP BY s.source_id, s.source_name, s.serving_desc
ORDER BY protein_g DESC;

-- Q66: How much vitamin C, iron and zinc does one serving of each food contain, side by side?
SELECT s.source_name, s.serving_desc,
       MAX(CASE WHEN fs.nutrient_id = 12 THEN fs.amount_per_serving END) AS vitamin_c_mg,
       MAX(CASE WHEN fs.nutrient_id = 9  THEN fs.amount_per_serving END) AS iron_mg,
       MAX(CASE WHEN fs.nutrient_id = 5  THEN fs.amount_per_serving END) AS zinc_mg
FROM fact_source_nutrient fs
JOIN dim_source s ON s.source_id = fs.source_id
WHERE fs.nutrient_id IN (12, 9, 5)
  AND s.source_type <> 'supplement'
GROUP BY s.source_id, s.source_name, s.serving_desc
ORDER BY s.source_name;

-- Q67: How many times the official upper limit are the vitamin D doses from Berg and the user?
SELECT d.group_label, g.purpose, g.dose_iu_min AS dose_iu, g.dose_source,
       u.dose_iu_min AS upper_limit_iu,
       ROUND(g.dose_iu_min / u.dose_iu_min, 1) AS times_upper_limit
FROM fact_vitamin_d_guideline g
JOIN dim_demographic d ON d.demographic_id = g.demographic_id
JOIN fact_vitamin_d_guideline u
  ON u.demographic_id = g.demographic_id AND u.dose_source = 'NIH upper limit'
WHERE (g.dose_source LIKE 'Berg%' OR g.dose_source LIKE 'User%')
  AND g.dose_iu_min IS NOT NULL
ORDER BY times_upper_limit DESC;


-- =====================================================================
-- LEVEL 6  SUBQUERIES, CTEs AND WINDOW FUNCTIONS
-- =====================================================================

-- Q68: Which group needs the most vitamin C, iron and zinc?
SELECT n.nutrient_name, d.group_label, r.rda_amount, n.unit
FROM fact_nutrient_requirement r
JOIN dim_demographic d ON d.demographic_id = r.demographic_id
JOIN dim_nutrient n    ON n.nutrient_id = r.nutrient_id
WHERE n.nutrient_name IN ('Vitamin C', 'Iron', 'Zinc')
  AND r.rda_amount = (SELECT MAX(r2.rda_amount)
                      FROM fact_nutrient_requirement r2
                      WHERE r2.nutrient_id = r.nutrient_id)
ORDER BY n.nutrient_name;

-- Q69: Which group needs the least vitamin C, iron and zinc?
SELECT n.nutrient_name, d.group_label, r.rda_amount, n.unit
FROM fact_nutrient_requirement r
JOIN dim_demographic d ON d.demographic_id = r.demographic_id
JOIN dim_nutrient n    ON n.nutrient_id = r.nutrient_id
WHERE n.nutrient_name IN ('Vitamin C', 'Iron', 'Zinc')
  AND r.rda_amount = (SELECT MIN(r2.rda_amount)
                      FROM fact_nutrient_requirement r2
                      WHERE r2.nutrient_id = r.nutrient_id)
ORDER BY n.nutrient_name;

-- Q70: Which sources contain more magnesium per serving than the average?
SELECT s.source_name, s.serving_desc, fs.amount_per_serving AS magnesium_mg
FROM fact_source_nutrient fs
JOIN dim_source s ON s.source_id = fs.source_id
WHERE fs.nutrient_id = 3
  AND fs.amount_per_serving > (SELECT AVG(amount_per_serving)
                               FROM fact_source_nutrient
                               WHERE nutrient_id = 3)
ORDER BY magnesium_mg DESC;

-- Q71: Which groups need more iron than the average of all groups?
SELECT d.group_label, r.rda_amount AS iron_mg_per_day
FROM fact_nutrient_requirement r
JOIN dim_demographic d ON d.demographic_id = r.demographic_id
WHERE r.nutrient_id = 9
  AND r.rda_amount > (SELECT AVG(rda_amount)
                      FROM fact_nutrient_requirement
                      WHERE nutrient_id = 9)
ORDER BY iron_mg_per_day DESC;

-- Q72: Which sources contain both zinc and iron?
SELECT s.source_name
FROM dim_source s
WHERE EXISTS (SELECT 1 FROM fact_source_nutrient z
              WHERE z.source_id = s.source_id AND z.nutrient_id = 5)
  AND EXISTS (SELECT 1 FROM fact_source_nutrient i
              WHERE i.source_id = s.source_id AND i.nutrient_id = 9);

-- Q73: Which foods contain both vitamin C and iron (vitamin C helps the body absorb iron)?
SELECT s.source_name, s.serving_desc
FROM dim_source s
WHERE s.source_type <> 'supplement'
  AND EXISTS (SELECT 1 FROM fact_source_nutrient c
              WHERE c.source_id = s.source_id AND c.nutrient_id = 12)
  AND EXISTS (SELECT 1 FROM fact_source_nutrient i
              WHERE i.source_id = s.source_id AND i.nutrient_id = 9)
ORDER BY s.source_name;

-- Q74: Which nutrients have no condition linked to them (empty = all linked)?
SELECT n.nutrient_name
FROM dim_nutrient n
LEFT JOIN fact_condition_deficiency f ON f.nutrient_id = n.nutrient_id
WHERE f.nutrient_id IS NULL;

-- Q75: Which sources contain at least two of vitamin C, iron and zinc, and which ones?
SELECT s.source_name,
       COUNT(DISTINCT fs.nutrient_id) AS how_many_of_the_three,
       GROUP_CONCAT(n.nutrient_name ORDER BY n.nutrient_name SEPARATOR ', ') AS which_ones
FROM fact_source_nutrient fs
JOIN dim_source s   ON s.source_id = fs.source_id
JOIN dim_nutrient n ON n.nutrient_id = fs.nutrient_id
WHERE n.nutrient_name IN ('Vitamin C', 'Iron', 'Zinc')
GROUP BY s.source_id, s.source_name
HAVING COUNT(DISTINCT fs.nutrient_id) >= 2
ORDER BY how_many_of_the_three DESC, s.source_name;

-- Q76: I have muscle cramps: which nutrients help, and which foods contain the most?
SELECT c.condition_name, n.nutrient_name, s.source_name, s.serving_desc,
       fs.amount_per_serving, n.unit
FROM dim_condition c
JOIN fact_condition_deficiency f ON f.condition_id = c.condition_id
JOIN dim_nutrient n ON n.nutrient_id = f.nutrient_id
JOIN fact_source_nutrient fs ON fs.nutrient_id = f.nutrient_id
JOIN dim_source s ON s.source_id = fs.source_id
WHERE c.condition_name LIKE '%cramps%'
  AND s.source_type <> 'supplement'
ORDER BY n.nutrient_name, fs.amount_per_serving DESC;

-- Q77: What are all linked nutrients of each condition in ONE row?
SELECT c.condition_name,
       GROUP_CONCAT(n.nutrient_name ORDER BY f.association_strength DESC
                    SEPARATOR ', ') AS linked_nutrients
FROM dim_condition c
JOIN fact_condition_deficiency f ON f.condition_id = c.condition_id
JOIN dim_nutrient n ON n.nutrient_id = f.nutrient_id
GROUP BY c.condition_id, c.condition_name
ORDER BY c.condition_name;

-- Q78: How does each food rank for magnesium within its own source type?
SELECT s.source_type, s.source_name, s.serving_desc, fs.amount_per_serving AS mg,
       RANK() OVER (PARTITION BY s.source_type
                    ORDER BY fs.amount_per_serving DESC) AS rank_in_type
FROM fact_source_nutrient fs
JOIN dim_source s ON s.source_id = fs.source_id
WHERE fs.nutrient_id = 3;

-- Q79: What are the top 3 food sources of EVERY nutrient, per serving?
WITH ranked AS (
    SELECT n.nutrient_name, s.source_name, s.serving_desc, fs.amount_per_serving, n.unit,
           ROW_NUMBER() OVER (PARTITION BY fs.nutrient_id
                              ORDER BY fs.amount_per_serving DESC) AS rn
    FROM fact_source_nutrient fs
    JOIN dim_source s   ON s.source_id = fs.source_id
    JOIN dim_nutrient n ON n.nutrient_id = fs.nutrient_id
    WHERE s.source_type <> 'supplement'
)
SELECT nutrient_name, source_name, serving_desc, amount_per_serving, unit
FROM ranked
WHERE rn <= 3
ORDER BY nutrient_name, rn;

-- Q80: How do the groups rank by daily iron need (equal amounts share a rank)?
SELECT d.group_label, r.rda_amount AS iron_mg,
       DENSE_RANK() OVER (ORDER BY r.rda_amount DESC) AS iron_rank
FROM fact_nutrient_requirement r
JOIN dim_demographic d ON d.demographic_id = r.demographic_id
WHERE r.nutrient_id = 9
ORDER BY iron_rank, d.group_label;

-- Q81: How does a girl's/woman's daily iron need change from one life stage to the next?
SELECT d.group_label, d.age_min, r.rda_amount AS iron_mg,
       r.rda_amount - LAG(r.rda_amount) OVER (ORDER BY d.age_min) AS change_vs_previous_stage
FROM fact_nutrient_requirement r
JOIN dim_demographic d ON d.demographic_id = r.demographic_id
WHERE r.nutrient_id = 9
  AND d.is_pregnant = 0
  AND d.group_label NOT LIKE 'Lactating%'
  AND (d.group_label LIKE '%female%'
       OR d.group_label IN ('Toddler 1-3', 'Child 4-8', 'Pre-teen 9-13'))
ORDER BY d.age_min;

-- Q82: If an adult woman eats the best iron foods one serving each, when does she reach her daily need (running total)?
WITH iron_foods AS (
    SELECT s.source_name, s.serving_desc, fs.amount_per_serving AS iron_mg
    FROM fact_source_nutrient fs
    JOIN dim_source s ON s.source_id = fs.source_id
    WHERE fs.nutrient_id = 9 AND s.source_type <> 'supplement'
)
SELECT source_name, serving_desc, iron_mg,
       SUM(iron_mg) OVER (ORDER BY iron_mg DESC, source_name
                          ROWS UNBOUNDED PRECEDING) AS running_total_mg,
       (SELECT r.rda_amount
        FROM fact_nutrient_requirement r
        JOIN dim_demographic d ON d.demographic_id = r.demographic_id
        WHERE r.nutrient_id = 9 AND d.group_label = 'Adult female 19-50') AS daily_need_mg
FROM iron_foods
ORDER BY iron_mg DESC, source_name;

-- Q83: What percentage of all sources is each source type?
SELECT source_type, COUNT(*) AS how_many,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_all
FROM dim_source
GROUP BY source_type
ORDER BY how_many DESC;

-- Q84: Split all magnesium foods into 4 equal groups (1 = richest quarter)
SELECT s.source_name, s.serving_desc, fs.amount_per_serving AS magnesium_mg,
       NTILE(4) OVER (ORDER BY fs.amount_per_serving DESC) AS quartile
FROM fact_source_nutrient fs
JOIN dim_source s ON s.source_id = fs.source_id
WHERE fs.nutrient_id = 3 AND s.source_type <> 'supplement'
ORDER BY quartile, magnesium_mg DESC;

-- Q85: Shopping list for a pregnant woman: the 2 best foods for vitamin C, iron and zinc, and how many servings she needs
WITH best AS (
    SELECT n.nutrient_name, s.source_name, s.serving_desc,
           fs.amount_per_serving, n.unit, r.rda_amount,
           ROW_NUMBER() OVER (PARTITION BY fs.nutrient_id
                              ORDER BY fs.amount_per_serving DESC) AS rn
    FROM fact_source_nutrient fs
    JOIN dim_source s   ON s.source_id = fs.source_id
    JOIN dim_nutrient n ON n.nutrient_id = fs.nutrient_id
    JOIN fact_nutrient_requirement r
      ON r.nutrient_id = fs.nutrient_id
     AND r.demographic_id = (SELECT demographic_id FROM dim_demographic
                             WHERE group_label = 'Pregnant female 19-50')
    WHERE n.nutrient_name IN ('Vitamin C', 'Iron', 'Zinc')
      AND s.source_type <> 'supplement'
)
SELECT nutrient_name, source_name, serving_desc, amount_per_serving, unit,
       rda_amount AS daily_need,
       ROUND(rda_amount / amount_per_serving, 1) AS servings_needed
FROM best
WHERE rn <= 2
ORDER BY nutrient_name, rn;

-- Q86: Which foods contain 3 mg or more of iron OR zinc per serving (one list, using UNION)?
SELECT s.source_name, 'Iron' AS nutrient, fs.amount_per_serving AS mg
FROM fact_source_nutrient fs
JOIN dim_source s ON s.source_id = fs.source_id
WHERE fs.nutrient_id = 9 AND fs.amount_per_serving >= 3 AND s.source_type <> 'supplement'
UNION ALL
SELECT s.source_name, 'Zinc', fs.amount_per_serving
FROM fact_source_nutrient fs
JOIN dim_source s ON s.source_id = fs.source_id
WHERE fs.nutrient_id = 5 AND fs.amount_per_serving >= 3 AND s.source_type <> 'supplement'
ORDER BY source_name, nutrient;


-- =====================================================================
-- LEVEL 7  VIEWS, DATA CHECKS AND CHANGING DATA
-- =====================================================================

-- Q87: How do I save the daily requirements as a ready-to-use view?
CREATE OR REPLACE VIEW v_requirements AS
SELECT d.group_label, d.sex, d.age_min, d.age_max, d.is_pregnant,
       n.nutrient_name, n.category, r.rda_amount,
       r.berg_suggested_amount, n.unit
FROM fact_nutrient_requirement r
JOIN dim_demographic d ON d.demographic_id = r.demographic_id
JOIN dim_nutrient n    ON n.nutrient_id = r.nutrient_id;

-- Q88: What is the magnesium requirement per group, using the view?
SELECT * FROM v_requirements
WHERE nutrient_name = 'Magnesium'
ORDER BY rda_amount DESC;

-- Q89: How do I save all source contents as a view (useful for Power BI)?
CREATE OR REPLACE VIEW v_source_nutrients AS
SELECT s.source_name, s.source_type, s.food_group, s.serving_desc,
       n.nutrient_name, fs.amount_per_serving, n.unit, fs.data_basis
FROM fact_source_nutrient fs
JOIN dim_source s   ON s.source_id = fs.source_id
JOIN dim_nutrient n ON n.nutrient_id = fs.nutrient_id;

-- Q90: What do fish contain, using the view?
SELECT * FROM v_source_nutrients
WHERE food_group = 'fish_seafood'
ORDER BY nutrient_name;

-- Q91: How much vitamin C, iron and zinc do pregnant groups need, using the view?
SELECT group_label, nutrient_name, rda_amount, unit
FROM v_requirements
WHERE nutrient_name IN ('Vitamin C', 'Iron', 'Zinc')
  AND is_pregnant = 1
ORDER BY nutrient_name, group_label;

-- Q92: Are there duplicate source names (empty = good)?
SELECT source_name, COUNT(*) AS copies
FROM dim_source
GROUP BY source_name
HAVING COUNT(*) > 1;

-- Q93: Are there orphan rows in the fact table (empty = good)?
SELECT fs.*
FROM fact_source_nutrient fs
LEFT JOIN dim_source s ON s.source_id = fs.source_id
WHERE s.source_id IS NULL;

-- Q94: Are there sources without any nutrient data (empty = good)?
SELECT s.source_name
FROM dim_source s
LEFT JOIN fact_source_nutrient fs ON fs.source_id = s.source_id
WHERE fs.source_id IS NULL;

-- Q95: Are there nutrients without any food or supplement source (empty = every nutrient has a source)?
SELECT n.nutrient_name
FROM dim_nutrient n
LEFT JOIN fact_source_nutrient fs ON fs.nutrient_id = n.nutrient_id
WHERE fs.nutrient_id IS NULL;

-- Q96: Are there requirement rows without an RDA amount (empty = good)?
SELECT *
FROM fact_nutrient_requirement
WHERE rda_amount IS NULL;

-- Q97: How do I make searches on nutrient_id faster?
CREATE INDEX idx_fs_nutrient ON fact_source_nutrient (nutrient_id);

-- Q98: How do I add a new food (turkey breast) with its protein?
INSERT INTO dim_source (source_id, source_name, source_type, serving_desc, food_group)
VALUES (59, 'Turkey breast, cooked', 'food', '3 oz (85 g)', 'meat_poultry');
INSERT INTO fact_source_nutrient VALUES (59, 17, 26, 'usda_approx');

-- Q99: How do I correct the protein amount of that food?
UPDATE fact_source_nutrient
SET amount_per_serving = 27
WHERE source_id = 59 AND nutrient_id = 17;

-- Q100: How do I delete that food again? (remove the -- to run it)
-- DELETE FROM fact_source_nutrient WHERE source_id = 59;
-- DELETE FROM dim_source WHERE source_id = 59;
