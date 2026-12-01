-- =====================================================================
-- SUPPLEMENTS / FOODS / HERBS DATASET  (star-schema style)
-- Works on SQLite, PostgreSQL and MySQL (plain ANSI SQL).
--
-- DIM tables : dim_nutrient, dim_demographic, dim_condition,
--              dim_source, dim_ethnicity
-- FACT tables: fact_nutrient_requirement  (how much per demographic)
--              fact_condition_deficiency  (condition <-> deficiency)
--              fact_source_nutrient       (how much in food/herb/supplement)
--              fact_ethnicity_risk        (ethnicity <-> nutrient risk)
--
-- NOTES / DISCLAIMER
--  * "rda_amount"   = official RDA/AI (US NIH Office of Dietary Supplements).
--  * "berg_suggested_amount" = typical amounts Dr. Eric Berg mentions in his
--    videos (e.g. D3 5,000-10,000 IU, K2 100-180 mcg, Mg 300-400 mg,
--    K 4,700 mg mostly from food, Zn ~30 mg short-term). Only filled for
--    nutrients where he gives a clear number. Verify against his videos.
--  * Food/herb values are approximate (USDA-style). Herb values marked
--    'estimate' vary a lot by product.
--  * Teen rows use the lower (female) value where sexes differ.
--  * Seniors rows use the 71+ value for vitamin D (20 mcg).
--  * Educational use only. NOT medical advice.
-- =====================================================================

DROP TABLE IF EXISTS fact_ethnicity_risk;
DROP TABLE IF EXISTS fact_source_nutrient;
DROP TABLE IF EXISTS fact_condition_deficiency;
DROP TABLE IF EXISTS fact_nutrient_requirement;
DROP TABLE IF EXISTS dim_ethnicity;
DROP TABLE IF EXISTS dim_source;
DROP TABLE IF EXISTS dim_condition;
DROP TABLE IF EXISTS dim_demographic;
DROP TABLE IF EXISTS dim_nutrient;

-- ---------------------------------------------------------------------
-- DIMENSIONS
-- ---------------------------------------------------------------------
CREATE TABLE dim_nutrient (
    nutrient_id   INTEGER PRIMARY KEY,
    nutrient_name VARCHAR(60) NOT NULL,
    category      VARCHAR(20) NOT NULL,      -- vitamin / mineral
    unit          VARCHAR(10) NOT NULL       -- mg, mcg, g
);

CREATE TABLE dim_demographic (
    demographic_id INTEGER PRIMARY KEY,
    group_label    VARCHAR(40) NOT NULL,
    age_min        INTEGER NOT NULL,
    age_max        INTEGER NOT NULL,
    sex            VARCHAR(5)  NOT NULL,     -- M / F / Any
    is_pregnant    INTEGER NOT NULL,         -- 0/1
    is_lactating   INTEGER NOT NULL          -- 0/1
);

CREATE TABLE dim_condition (
    condition_id   INTEGER PRIMARY KEY,
    condition_name VARCHAR(80) NOT NULL,
    body_system    VARCHAR(30) NOT NULL,
    typical_signs  VARCHAR(160)
);

CREATE TABLE dim_source (
    source_id    INTEGER PRIMARY KEY,
    source_name  VARCHAR(80) NOT NULL,
    source_type  VARCHAR(15) NOT NULL,       -- food / nut_seed / herb / supplement
    serving_desc VARCHAR(40) NOT NULL
);

CREATE TABLE dim_ethnicity (
    ethnicity_id    INTEGER PRIMARY KEY,
    ethnicity_group VARCHAR(60) NOT NULL
);

-- ---------------------------------------------------------------------
-- FACTS
-- ---------------------------------------------------------------------
CREATE TABLE fact_nutrient_requirement (
    demographic_id        INTEGER NOT NULL,
    nutrient_id           INTEGER NOT NULL,
    rda_amount            DECIMAL(10,2) NOT NULL,   -- in dim_nutrient.unit per day
    berg_suggested_amount DECIMAL(10,2),            -- NULL = no clear number
    PRIMARY KEY (demographic_id, nutrient_id),
    FOREIGN KEY (demographic_id) REFERENCES dim_demographic(demographic_id),
    FOREIGN KEY (nutrient_id) REFERENCES dim_nutrient(nutrient_id)
);

CREATE TABLE fact_condition_deficiency (
    condition_id         INTEGER NOT NULL,
    nutrient_id          INTEGER NOT NULL,
    association_strength INTEGER NOT NULL,          -- 1 weak, 2 moderate, 3 strong
    PRIMARY KEY (condition_id, nutrient_id),
    FOREIGN KEY (condition_id) REFERENCES dim_condition(condition_id),
    FOREIGN KEY (nutrient_id) REFERENCES dim_nutrient(nutrient_id)
);

CREATE TABLE fact_source_nutrient (
    source_id            INTEGER NOT NULL,
    nutrient_id          INTEGER NOT NULL,
    amount_per_serving   DECIMAL(10,2) NOT NULL,    -- in dim_nutrient.unit
    data_basis           VARCHAR(15) NOT NULL,      -- usda_approx / label / estimate
    PRIMARY KEY (source_id, nutrient_id),
    FOREIGN KEY (source_id) REFERENCES dim_source(source_id),
    FOREIGN KEY (nutrient_id) REFERENCES dim_nutrient(nutrient_id)
);

CREATE TABLE fact_ethnicity_risk (
    ethnicity_id INTEGER NOT NULL,
    nutrient_id  INTEGER NOT NULL,
    risk_level   VARCHAR(10) NOT NULL,              -- Moderate / High
    reason       VARCHAR(120) NOT NULL,
    PRIMARY KEY (ethnicity_id, nutrient_id),
    FOREIGN KEY (ethnicity_id) REFERENCES dim_ethnicity(ethnicity_id),
    FOREIGN KEY (nutrient_id) REFERENCES dim_nutrient(nutrient_id)
);

-- ---------------------------------------------------------------------
-- DATA: dim_nutrient
-- ---------------------------------------------------------------------
INSERT INTO dim_nutrient VALUES
(1,  'Vitamin D3',            'vitamin', 'mcg'),   -- 1 mcg = 40 IU
(2,  'Vitamin K (K2 for suppl.)', 'vitamin', 'mcg'),
(3,  'Magnesium',             'mineral', 'mg'),
(4,  'Potassium',             'mineral', 'mg'),
(5,  'Zinc',                  'mineral', 'mg'),
(6,  'Vitamin B12',           'vitamin', 'mcg'),
(7,  'Vitamin B1 (Thiamine)', 'vitamin', 'mg'),
(8,  'Iodine',                'mineral', 'mcg'),
(9,  'Iron',                  'mineral', 'mg'),
(10, 'Folate',                'vitamin', 'mcg'),
(11, 'Calcium',               'mineral', 'mg'),
(12, 'Vitamin C',             'vitamin', 'mg');

-- ---------------------------------------------------------------------
-- DATA: dim_demographic
-- ---------------------------------------------------------------------
INSERT INTO dim_demographic VALUES
(1, 'Child 4-8',              4,   8,   'Any', 0, 0),
(2, 'Teen 14-18',             14,  18,  'Any', 0, 0),
(3, 'Adult male 19-50',       19,  50,  'M',   0, 0),
(4, 'Adult female 19-50',     19,  50,  'F',   0, 0),
(5, 'Pregnant female 19-50',  19,  50,  'F',   1, 0),
(6, 'Lactating female 19-50', 19,  50,  'F',   0, 1),
(7, 'Senior male 51+',        51,  120, 'M',   0, 0),
(8, 'Senior female 51+',      51,  120, 'F',   0, 0);

-- ---------------------------------------------------------------------
-- DATA: dim_ethnicity
-- ---------------------------------------------------------------------
INSERT INTO dim_ethnicity VALUES
(1, 'African / African American'),
(2, 'South Asian'),
(3, 'East Asian'),
(4, 'Hispanic / Latino'),
(5, 'European / Caucasian'),
(6, 'Middle Eastern / North African');

-- ---------------------------------------------------------------------
-- DATA: dim_condition
-- ---------------------------------------------------------------------
INSERT INTO dim_condition VALUES
(1,  'Muscle cramps / spasms / eye twitching', 'muscular',     'Night leg cramps, twitching eyelid'),
(2,  'Insomnia and anxiety',                   'nervous',      'Trouble sleeping, restlessness, tension'),
(3,  'Osteoporosis / weak bones',              'skeletal',     'Fractures, height loss, low bone density'),
(4,  'High blood pressure',                    'cardiovascular','Elevated BP, salt sensitivity'),
(5,  'Chronic fatigue',                        'general',      'Low energy, brain fog'),
(6,  'Neuropathy (tingling / numbness)',       'nervous',      'Pins and needles in hands and feet'),
(7,  'Hair loss',                              'skin_hair',    'Thinning hair, brittle nails'),
(8,  'Weak immunity / frequent infections',    'immune',       'Colds, slow wound healing'),
(9,  'Kidney stones',                          'renal',        'Recurrent stones, flank pain'),
(10, 'Hypothyroidism / goiter',                'endocrine',    'Cold intolerance, neck swelling, weight gain'),
(11, 'Anemia',                                 'blood',        'Pale skin, shortness of breath, weakness'),
(12, 'Neural tube defect risk (pregnancy)',    'pregnancy',    'Low folate before and during early pregnancy'),
(13, 'Scurvy / bleeding gums',                 'immune',       'Bleeding gums, easy bruising'),
(14, 'Heart palpitations / arrhythmia',        'cardiovascular','Skipped beats, irregular rhythm'),
(15, 'Arterial calcification',                 'cardiovascular','Calcium deposits in arteries'),
(16, 'Depression / low mood',                  'nervous',      'Low mood, low motivation'),
(17, 'Constipation',                           'digestive',    'Infrequent, hard stools'),
(18, 'Loss of taste or smell',                 'sensory',      'Reduced taste or smell');

-- ---------------------------------------------------------------------
-- DATA: dim_source  (foods, nuts/seeds, herbs, supplements)
-- ---------------------------------------------------------------------
INSERT INTO dim_source VALUES
-- foods
(1,  'Spinach, cooked',             'food',       '1 cup (180 g)'),
(2,  'Avocado',                     'food',       '1 medium (200 g)'),
(3,  'Wild salmon, cooked',         'food',       '3 oz (85 g)'),
(4,  'Beef liver, cooked',          'food',       '3 oz (85 g)'),
(5,  'Egg yolk',                    'food',       '1 large (17 g)'),
(6,  'Sardines with bones, canned', 'food',       '3.75 oz (92 g)'),
(7,  'Natto',                       'food',       '1/2 cup (75 g)'),
(8,  'Gouda cheese',                'food',       '1 oz (28 g)'),
(9,  'Sweet potato, baked',         'food',       '1 medium (130 g)'),
(10, 'Banana',                      'food',       '1 medium (118 g)'),
(11, 'Lentils, cooked',             'food',       '1 cup (198 g)'),
(12, 'Oysters, cooked',             'food',       '3 oz (85 g)'),
(13, 'Orange',                      'food',       '1 medium (131 g)'),
-- nuts & seeds
(14, 'Almonds',                     'nut_seed',   '1 oz (28 g)'),
(15, 'Pumpkin seeds',               'nut_seed',   '1 oz (28 g)'),
(16, 'Brazil nuts',                 'nut_seed',   '1 oz (28 g)'),
-- herbs
(17, 'Parsley, fresh',              'herb',       '1/4 cup (15 g)'),
(18, 'Dandelion greens, raw',       'herb',       '1 cup (55 g)'),
(19, 'Nettle leaf, dried',          'herb',       '1 tbsp (2 g)'),
(20, 'Kelp, dried',                 'herb',       '1 g'),
-- supplements
(21, 'Vitamin D3 softgel 5,000 IU',          'supplement', '1 softgel'),
(22, 'Vitamin K2 (MK-7) capsule',            'supplement', '1 capsule'),
(23, 'Magnesium glycinate capsule',          'supplement', '1 capsule'),
(24, 'Potassium citrate tablet (OTC)',       'supplement', '1 tablet'),
(25, 'Zinc picolinate capsule',              'supplement', '1 capsule'),
(26, 'Vitamin B12 methylcobalamin sublingual','supplement','1 tablet'),
(27, 'Vitamin B1 (thiamine) capsule',        'supplement', '1 capsule'),
(28, 'Methylfolate capsule',                 'supplement', '1 capsule'),
(29, 'Vitamin C capsule',                    'supplement', '1 capsule'),
(30, 'Iron bisglycinate capsule',            'supplement', '1 capsule');

-- ---------------------------------------------------------------------
-- DATA: fact_nutrient_requirement
-- columns: demographic_id, nutrient_id, rda_amount, berg_suggested_amount
-- demographics: 1 child, 2 teen, 3 adult M, 4 adult F, 5 pregnant,
--               6 lactating, 7 senior M, 8 senior F
-- ---------------------------------------------------------------------
INSERT INTO fact_nutrient_requirement VALUES
-- Vitamin D3 (mcg)  [Berg: 5,000 IU = 125 mcg]
(1,1,15,NULL),(2,1,15,NULL),(3,1,15,125),(4,1,15,125),
(5,1,15,NULL),(6,1,15,NULL),(7,1,20,125),(8,1,20,125),
-- Vitamin K (mcg)  [Berg: K2 ~100 mcg with D3]
(1,2,55,NULL),(2,2,75,NULL),(3,2,120,100),(4,2,90,100),
(5,2,90,NULL),(6,2,90,NULL),(7,2,120,100),(8,2,90,100),
-- Magnesium (mg)  [Berg: 300-400 mg]
(1,3,130,NULL),(2,3,360,NULL),(3,3,420,350),(4,3,320,350),
(5,3,360,NULL),(6,3,320,NULL),(7,3,420,350),(8,3,320,350),
-- Potassium (mg)  [Berg: 4,700 mg, mainly from food]
(1,4,2300,NULL),(2,4,2300,NULL),(3,4,3400,4700),(4,4,2600,4700),
(5,4,2900,NULL),(6,4,2800,NULL),(7,4,3400,4700),(8,4,2600,4700),
-- Zinc (mg)  [Berg: ~30 mg short term; upper limit is 40 mg]
(1,5,5,NULL),(2,5,9,NULL),(3,5,11,30),(4,5,8,30),
(5,5,11,NULL),(6,5,12,NULL),(7,5,11,30),(8,5,8,30),
-- Vitamin B12 (mcg)
(1,6,1.2,NULL),(2,6,2.4,NULL),(3,6,2.4,NULL),(4,6,2.4,NULL),
(5,6,2.6,NULL),(6,6,2.8,NULL),(7,6,2.4,NULL),(8,6,2.4,NULL),
-- Vitamin B1 (mg)
(1,7,0.6,NULL),(2,7,1.0,NULL),(3,7,1.2,NULL),(4,7,1.1,NULL),
(5,7,1.4,NULL),(6,7,1.4,NULL),(7,7,1.2,NULL),(8,7,1.1,NULL),
-- Iodine (mcg)
(1,8,90,NULL),(2,8,150,NULL),(3,8,150,NULL),(4,8,150,NULL),
(5,8,220,NULL),(6,8,290,NULL),(7,8,150,NULL),(8,8,150,NULL),
-- Iron (mg)
(1,9,10,NULL),(2,9,15,NULL),(3,9,8,NULL),(4,9,18,NULL),
(5,9,27,NULL),(6,9,9,NULL),(7,9,8,NULL),(8,9,8,NULL),
-- Folate (mcg DFE)
(1,10,200,NULL),(2,10,400,NULL),(3,10,400,NULL),(4,10,400,NULL),
(5,10,600,NULL),(6,10,500,NULL),(7,10,400,NULL),(8,10,400,NULL),
-- Calcium (mg)
(1,11,1000,NULL),(2,11,1300,NULL),(3,11,1000,NULL),(4,11,1000,NULL),
(5,11,1000,NULL),(6,11,1000,NULL),(7,11,1000,NULL),(8,11,1200,NULL),
-- Vitamin C (mg)
(1,12,25,NULL),(2,12,65,NULL),(3,12,90,NULL),(4,12,75,NULL),
(5,12,85,NULL),(6,12,120,NULL),(7,12,90,NULL),(8,12,75,NULL);

-- ---------------------------------------------------------------------
-- DATA: fact_condition_deficiency
-- columns: condition_id, nutrient_id, association_strength (1-3)
-- ---------------------------------------------------------------------
INSERT INTO fact_condition_deficiency VALUES
(1,3,3),(1,4,3),
(2,3,3),(2,7,1),
(3,1,3),(3,2,3),(3,3,2),(3,11,2),
(4,4,3),(4,3,2),
(5,6,2),(5,7,2),(5,3,2),(5,9,2),(5,1,1),
(6,7,3),(6,6,3),
(7,5,2),(7,9,2),
(8,1,3),(8,5,3),(8,12,2),
(9,3,2),(9,4,2),
(10,8,3),(10,5,1),
(11,9,3),(11,6,3),(11,10,3),
(12,10,3),
(13,12,3),
(14,3,3),(14,4,3),
(15,2,3),(15,1,2),
(16,1,2),(16,3,2),(16,6,2),(16,10,1),
(17,3,3),(17,4,2),
(18,5,3);

-- ---------------------------------------------------------------------
-- DATA: fact_source_nutrient
-- columns: source_id, nutrient_id, amount_per_serving, data_basis
-- nutrient ids: 1 D3(mcg) 2 K(mcg) 3 Mg(mg) 4 K+(mg) 5 Zn(mg) 6 B12(mcg)
--               7 B1(mg) 8 Iodine(mcg) 9 Fe(mg) 10 Folate(mcg) 11 Ca(mg) 12 C(mg)
-- ---------------------------------------------------------------------
INSERT INTO fact_source_nutrient VALUES
-- foods
(1,3,157,'usda_approx'),(1,4,839,'usda_approx'),(1,10,263,'usda_approx'),
(1,11,245,'usda_approx'),(1,9,6.4,'usda_approx'),(1,12,18,'usda_approx'),
(2,4,975,'usda_approx'),(2,3,58,'usda_approx'),(2,10,163,'usda_approx'),(2,12,20,'usda_approx'),
(3,1,11,'usda_approx'),(3,6,4.8,'usda_approx'),(3,4,400,'usda_approx'),(3,3,26,'usda_approx'),
(4,6,70,'usda_approx'),(4,9,5.2,'usda_approx'),(4,5,4.5,'usda_approx'),(4,10,215,'usda_approx'),
(5,1,1.1,'usda_approx'),(5,6,0.3,'usda_approx'),(5,8,24,'usda_approx'),
(6,11,351,'usda_approx'),(6,1,4.1,'usda_approx'),(6,6,7.6,'usda_approx'),(6,9,2.5,'usda_approx'),
(7,2,640,'usda_approx'),(7,3,64,'usda_approx'),(7,9,4.5,'usda_approx'),(7,4,450,'usda_approx'),
(8,2,21,'usda_approx'),(8,11,198,'usda_approx'),(8,5,1.1,'usda_approx'),
(9,4,541,'usda_approx'),(9,3,31,'usda_approx'),(9,12,22,'usda_approx'),
(10,4,422,'usda_approx'),(10,3,32,'usda_approx'),(10,12,10,'usda_approx'),
(11,10,358,'usda_approx'),(11,9,6.6,'usda_approx'),(11,5,2.5,'usda_approx'),
(11,4,731,'usda_approx'),(11,3,71,'usda_approx'),
(12,5,74,'usda_approx'),(12,6,16,'usda_approx'),(12,9,10,'usda_approx'),
(13,12,70,'usda_approx'),(13,10,40,'usda_approx'),(13,4,237,'usda_approx'),(13,11,52,'usda_approx'),
-- nuts & seeds
(14,3,76,'usda_approx'),(14,11,76,'usda_approx'),(14,4,208,'usda_approx'),(14,5,0.9,'usda_approx'),
(15,3,156,'usda_approx'),(15,5,2.2,'usda_approx'),(15,4,229,'usda_approx'),(15,9,2.3,'usda_approx'),
(16,3,107,'usda_approx'),(16,5,1.2,'usda_approx'),
-- herbs
(17,4,83,'usda_approx'),(17,12,20,'usda_approx'),(17,10,15,'usda_approx'),(17,9,0.9,'usda_approx'),
(18,4,112,'usda_approx'),(18,11,103,'usda_approx'),(18,9,1.7,'usda_approx'),(18,12,19,'usda_approx'),
(19,11,60,'estimate'),(19,3,15,'estimate'),(19,9,0.5,'estimate'),
(20,8,300,'estimate'),
-- supplements (label values)
(21,1,125,'label'),
(22,2,100,'label'),
(23,3,200,'label'),
(24,4,99,'label'),
(25,5,30,'label'),
(26,6,1000,'label'),
(27,7,100,'label'),
(28,10,400,'label'),
(29,12,500,'label'),
(30,9,25,'label');

-- ---------------------------------------------------------------------
-- DATA: fact_ethnicity_risk
-- (population-level tendencies from diet/skin/climate, not individual fate)
-- ---------------------------------------------------------------------
INSERT INTO fact_ethnicity_risk VALUES
(1,1,'High',    'Higher melanin reduces vitamin D synthesis from sun'),
(1,4,'Moderate','Lower average potassium intake from vegetables'),
(2,1,'High',    'Darker skin, indoor lifestyle, limited sun exposure'),
(2,6,'High',    'Higher rates of vegetarian diets'),
(2,9,'Moderate','Plant-based iron is absorbed poorly'),
(3,11,'Moderate','Higher lactose intolerance and lower dairy intake'),
(3,1,'Moderate','Sun-avoidance practices in some regions'),
(4,10,'Moderate','MTHFR C677T variant more common; may need active folate'),
(4,1,'Moderate','Darker skin tones in many individuals'),
(5,1,'Moderate','Low winter sun at northern latitudes'),
(5,3,'Moderate','Diets often low in leafy greens, nuts and seeds'),
(6,1,'High',    'Sun-covering clothing and hot-climate indoor living'),
(6,9,'Moderate','Higher anemia prevalence in some groups');

-- =====================================================================
-- SAMPLE QUERIES
-- =====================================================================

-- 1) What does a pregnant woman need per day, with units?
-- SELECT n.nutrient_name, r.rda_amount, n.unit
-- FROM fact_nutrient_requirement r
-- JOIN dim_nutrient n    ON n.nutrient_id = r.nutrient_id
-- JOIN dim_demographic d ON d.demographic_id = r.demographic_id
-- WHERE d.is_pregnant = 1;

-- 2) Which deficiencies match a condition (strongest first)?
-- SELECT c.condition_name, n.nutrient_name, f.association_strength
-- FROM fact_condition_deficiency f
-- JOIN dim_condition c ON c.condition_id = f.condition_id
-- JOIN dim_nutrient  n ON n.nutrient_id  = f.nutrient_id
-- WHERE c.condition_name LIKE '%cramps%'
-- ORDER BY f.association_strength DESC;

-- 3) Best food/herb/nut sources of magnesium
-- SELECT s.source_name, s.source_type, s.serving_desc,
--        fs.amount_per_serving, n.unit
-- FROM fact_source_nutrient fs
-- JOIN dim_source s   ON s.source_id = fs.source_id
-- JOIN dim_nutrient n ON n.nutrient_id = fs.nutrient_id
-- WHERE n.nutrient_name = 'Magnesium' AND s.source_type <> 'supplement'
-- ORDER BY fs.amount_per_serving DESC;

-- 4) How many servings of spinach cover an adult woman's magnesium RDA?
-- SELECT ROUND(r.rda_amount / fs.amount_per_serving, 2) AS servings_needed
-- FROM fact_nutrient_requirement r
-- JOIN fact_source_nutrient fs ON fs.nutrient_id = r.nutrient_id
-- WHERE r.demographic_id = 4 AND r.nutrient_id = 3 AND fs.source_id = 1;

-- 5) Ethnicity groups at HIGH risk of low vitamin D, plus the supplement dose
-- SELECT e.ethnicity_group, er.reason, s.source_name, fs.amount_per_serving
-- FROM fact_ethnicity_risk er
-- JOIN dim_ethnicity e ON e.ethnicity_id = er.ethnicity_id
-- JOIN fact_source_nutrient fs ON fs.nutrient_id = er.nutrient_id
-- JOIN dim_source s ON s.source_id = fs.source_id AND s.source_type = 'supplement'
-- WHERE er.nutrient_id = 1 AND er.risk_level = 'High';

-- 6) Berg-suggested vs RDA gap per nutrient for adult women
-- SELECT n.nutrient_name, r.rda_amount, r.berg_suggested_amount, n.unit
-- FROM fact_nutrient_requirement r
-- JOIN dim_nutrient n ON n.nutrient_id = r.nutrient_id
-- WHERE r.demographic_id = 4 AND r.berg_suggested_amount IS NOT NULL;
-- =====================================================================
-- EXTENSION (v2): adds B6, Omega-3, Selenium, Biotin, new age groups,
-- 13 more conditions, 16 more foods/herbs/supplements, more ethnicity rows.
-- Run AFTER supplements_dataset.sql (or use supplements_dataset_v2.sql,
-- which already contains both).
--
-- Notes:
--  * Omega-3 = EPA+DHA in mg. There is no official RDA; the "rda_amount"
--    column holds the common 250 mg/day guideline (more in pregnancy).
--  * Selenium upper limit is 400 mcg/day. Brazil nuts vary hugely
--    (about 50-90 mcg per nut), so that row is an estimate; 1 oz can
--    exceed the upper limit.
--  * Biotin values are Adequate Intakes (AI), not RDAs.
--  * Educational use only. NOT medical advice.
-- =====================================================================

-- ---------------------------------------------------------------------
-- New nutrients (ids 13-16)
-- ---------------------------------------------------------------------
INSERT INTO dim_nutrient VALUES
(13, 'Vitamin B6',          'vitamin', 'mg'),
(14, 'Omega-3 (EPA+DHA)',   'other',   'mg'),
(15, 'Selenium',            'mineral', 'mcg'),
(16, 'Biotin (B7)',         'vitamin', 'mcg');

-- ---------------------------------------------------------------------
-- New demographics (ids 9-11)
-- ---------------------------------------------------------------------
INSERT INTO dim_demographic VALUES
(9,  'Toddler 1-3',             1,  3,  'Any', 0, 0),
(10, 'Pre-teen 9-13',           9,  13, 'Any', 0, 0),
(11, 'Pregnant teen 14-18',     14, 18, 'F',   1, 0);

-- ---------------------------------------------------------------------
-- Requirements: 4 new nutrients for existing demographics (1-8)
-- and all 16 nutrients for new demographics (9-11).
-- columns: demographic_id, nutrient_id, rda_amount, berg_suggested_amount
-- ---------------------------------------------------------------------
INSERT INTO fact_nutrient_requirement VALUES
-- Vitamin B6 (mg)
(1,13,0.6,NULL),(2,13,1.2,NULL),(3,13,1.3,NULL),(4,13,1.3,NULL),
(5,13,1.9,NULL),(6,13,2.0,NULL),(7,13,1.7,NULL),(8,13,1.5,NULL),
(9,13,0.5,NULL),(10,13,1.0,NULL),(11,13,1.9,NULL),
-- Omega-3 EPA+DHA (mg, guideline)
(1,14,200,NULL),(2,14,250,NULL),(3,14,250,NULL),(4,14,250,NULL),
(5,14,300,NULL),(6,14,300,NULL),(7,14,250,NULL),(8,14,250,NULL),
(9,14,100,NULL),(10,14,250,NULL),(11,14,300,NULL),
-- Selenium (mcg)
(1,15,30,NULL),(2,15,55,NULL),(3,15,55,NULL),(4,15,55,NULL),
(5,15,60,NULL),(6,15,70,NULL),(7,15,55,NULL),(8,15,55,NULL),
(9,15,20,NULL),(10,15,40,NULL),(11,15,60,NULL),
-- Biotin (mcg, AI)
(1,16,12,NULL),(2,16,25,NULL),(3,16,30,NULL),(4,16,30,NULL),
(5,16,30,NULL),(6,16,35,NULL),(7,16,30,NULL),(8,16,30,NULL),
(9,16,8,NULL),(10,16,20,NULL),(11,16,30,NULL),
-- New demographics x original 12 nutrients
-- Toddler 1-3
(9,1,15,NULL),(9,2,30,NULL),(9,3,80,NULL),(9,4,2000,NULL),(9,5,3,NULL),(9,6,0.9,NULL),
(9,7,0.5,NULL),(9,8,90,NULL),(9,9,7,NULL),(9,10,150,NULL),(9,11,700,NULL),(9,12,15,NULL),
-- Pre-teen 9-13
(10,1,15,NULL),(10,2,60,NULL),(10,3,240,NULL),(10,4,2300,NULL),(10,5,8,NULL),(10,6,1.8,NULL),
(10,7,0.9,NULL),(10,8,120,NULL),(10,9,8,NULL),(10,10,300,NULL),(10,11,1300,NULL),(10,12,45,NULL),
-- Pregnant teen 14-18
(11,1,15,NULL),(11,2,75,NULL),(11,3,400,NULL),(11,4,2600,NULL),(11,5,12,NULL),(11,6,2.6,NULL),
(11,7,1.4,NULL),(11,8,220,NULL),(11,9,27,NULL),(11,10,600,NULL),(11,11,1300,NULL),(11,12,80,NULL);

-- ---------------------------------------------------------------------
-- New conditions (ids 19-31)
-- ---------------------------------------------------------------------
INSERT INTO dim_condition VALUES
(19, 'Hashimoto / autoimmune thyroiditis',   'endocrine',     'Fatigue, thyroid antibodies, cold intolerance'),
(20, 'Brittle nails and cracked skin',       'skin_hair',     'Splitting nails, dry skin at mouth corners'),
(21, 'Chronic inflammation / joint pain',    'musculoskeletal','Stiff aching joints, high inflammatory markers'),
(22, 'Morning sickness (pregnancy)',         'pregnancy',     'Nausea and vomiting in early pregnancy'),
(23, 'Premenstrual syndrome (PMS)',          'reproductive',  'Mood swings, cramps, bloating before period'),
(24, 'Carpal tunnel / nerve compression',    'nervous',       'Hand numbness, tingling at night'),
(25, 'Eczema / dry itchy skin',              'skin_hair',     'Dry, inflamed, itchy patches'),
(26, 'Muscle weakness',                      'muscular',      'Difficulty climbing stairs, heavy limbs'),
(27, 'Male infertility / low sperm count',   'reproductive',  'Low sperm count or motility'),
(28, 'Slow wound healing / cold sores',      'immune',        'Wounds heal slowly, recurrent cold sores'),
(29, 'Brain fog / poor memory',              'nervous',       'Poor focus, forgetfulness'),
(30, 'Rickets / osteomalacia',               'skeletal',      'Soft bones, bone pain, bowed legs in children'),
(31, 'High triglycerides',                   'cardiovascular','Elevated blood triglycerides');

-- ---------------------------------------------------------------------
-- New condition <-> deficiency links
-- ---------------------------------------------------------------------
INSERT INTO fact_condition_deficiency VALUES
(19,15,3),(19,1,2),(19,5,1),
(20,16,2),(20,5,2),
(21,14,3),(21,1,2),(21,3,1),
(22,13,3),
(23,3,3),(23,13,2),(23,11,1),
(24,13,2),(24,7,1),
(25,14,2),(25,5,2),
(26,1,3),(26,3,2),(26,4,2),
(27,5,3),(27,15,3),
(28,5,2),(28,12,2),
(29,6,3),(29,14,2),(29,7,2),
(30,1,3),(30,11,3),
(31,14,3),(31,3,1),
-- extra links for earlier conditions
(10,15,2),
(7,16,2),
(8,15,2);

-- ---------------------------------------------------------------------
-- New sources (ids 31-46)
-- ---------------------------------------------------------------------
INSERT INTO dim_source VALUES
(31, 'Cod liver oil',                      'supplement', '1 tbsp (13.6 g)'),
(32, 'Atlantic mackerel, cooked',          'food',       '3 oz (85 g)'),
(33, 'Chicken breast, cooked',             'food',       '3 oz (85 g)'),
(34, 'Chickpeas, cooked',                  'food',       '1 cup (164 g)'),
(35, 'Whole egg, cooked',                  'food',       '1 large (50 g)'),
(36, 'Sunflower seeds',                    'nut_seed',   '1 oz (28 g)'),
(37, 'Tuna, canned light',                 'food',       '3 oz (85 g)'),
(38, 'Baked potato with skin',             'food',       '1 medium (173 g)'),
(39, 'Pistachios',                         'nut_seed',   '1 oz (28 g)'),
(40, 'Moringa leaf powder',                'herb',       '1 tbsp (7 g)'),
(41, 'Fenugreek seeds',                    'herb',       '1 tbsp (11 g)'),
(42, 'Vitamin B6 (P5P) capsule',           'supplement', '1 capsule'),
(43, 'Fish oil capsule',                   'supplement', '1 capsule'),
(44, 'Selenium (selenomethionine) capsule','supplement', '1 capsule'),
(45, 'Biotin capsule',                     'supplement', '1 capsule'),
(46, 'Prenatal multivitamin',              'supplement', '1 tablet');

-- ---------------------------------------------------------------------
-- Nutrient content for new sources, plus new nutrients in old sources
-- nutrient ids: 13 B6(mg) 14 Omega-3(mg) 15 Selenium(mcg) 16 Biotin(mcg)
-- ---------------------------------------------------------------------
INSERT INTO fact_source_nutrient VALUES
-- new nutrients added to existing sources
(3,14,1300,'usda_approx'),(3,15,36,'usda_approx'),(3,13,0.5,'usda_approx'),
(6,14,1200,'usda_approx'),(6,15,45,'usda_approx'),
(4,13,0.7,'usda_approx'),(4,15,28,'usda_approx'),(4,16,30,'usda_approx'),
(10,13,0.4,'usda_approx'),
(16,15,544,'estimate'),
-- new sources
(31,1,34,'label'),(31,14,2660,'label'),
(32,14,1000,'usda_approx'),(32,6,16,'usda_approx'),(32,15,40,'usda_approx'),
(32,1,4,'usda_approx'),(32,3,82,'usda_approx'),
(33,13,0.5,'usda_approx'),(33,15,22,'usda_approx'),(33,5,0.9,'usda_approx'),
(34,13,0.2,'usda_approx'),(34,10,282,'usda_approx'),(34,3,79,'usda_approx'),
(34,9,4.7,'usda_approx'),(34,5,2.5,'usda_approx'),(34,4,477,'usda_approx'),
(35,16,10,'usda_approx'),(35,15,15,'usda_approx'),(35,6,0.5,'usda_approx'),
(35,1,1.1,'usda_approx'),(35,8,26,'usda_approx'),
(36,3,91,'usda_approx'),(36,15,18,'usda_approx'),(36,5,1.5,'usda_approx'),
(36,13,0.2,'usda_approx'),(36,4,241,'usda_approx'),
(37,15,63,'usda_approx'),(37,13,0.3,'usda_approx'),(37,6,2.5,'usda_approx'),
(37,14,200,'usda_approx'),(37,1,1.7,'usda_approx'),
(38,4,952,'usda_approx'),(38,13,0.6,'usda_approx'),(38,12,17,'usda_approx'),(38,3,48,'usda_approx'),
(39,13,0.5,'usda_approx'),(39,4,285,'usda_approx'),(39,3,34,'usda_approx'),
(40,11,140,'estimate'),(40,9,2,'estimate'),(40,3,26,'estimate'),(40,4,140,'estimate'),
(41,9,3.7,'usda_approx'),(41,3,21,'usda_approx'),
(42,13,50,'label'),
(43,14,500,'label'),
(44,15,200,'label'),
(45,16,5000,'label'),
(46,10,800,'estimate'),(46,9,27,'estimate'),(46,8,150,'estimate'),
(46,13,2.6,'estimate'),(46,11,200,'estimate'),(46,5,15,'estimate');

-- ---------------------------------------------------------------------
-- More ethnicity groups and risk rows
-- (population-level tendencies from diet, soil and climate only)
-- ---------------------------------------------------------------------
INSERT INTO dim_ethnicity VALUES
(7, 'Southeast Asian'),
(8, 'Pacific Islander');

INSERT INTO fact_ethnicity_risk VALUES
(1,3,'Moderate','Lower average magnesium intake in US surveys'),
(1,11,'Moderate','Lactose intolerance more common; lower dairy intake'),
(2,5,'Moderate','Phytate-rich plant diets reduce zinc absorption'),
(3,15,'Moderate','Selenium-poor soils in parts of China'),
(5,15,'Moderate','Low-selenium soils across much of Europe'),
(7,8,'Moderate','Iodine-poor inland soils; low iodized salt use in some regions'),
(7,9,'High',    'High rates of iron-deficiency anemia, especially in women'),
(8,4,'Moderate','Shift from traditional root crops to processed foods'),
(8,14,'Moderate','Shift away from traditional fish-based diets');

-- =====================================================================
-- MORE SAMPLE QUERIES (v2)
-- =====================================================================

-- A) Full daily need for a pregnant teen, with units and the foods richest in folate
-- SELECT n.nutrient_name, r.rda_amount, n.unit
-- FROM fact_nutrient_requirement r
-- JOIN dim_nutrient n ON n.nutrient_id = r.nutrient_id
-- WHERE r.demographic_id = 11 ORDER BY n.nutrient_id;

-- B) Conditions linked to selenium, plus the best sources
-- SELECT c.condition_name, s.source_name, fs.amount_per_serving, n.unit
-- FROM fact_condition_deficiency f
-- JOIN dim_condition c ON c.condition_id = f.condition_id
-- JOIN fact_source_nutrient fs ON fs.nutrient_id = f.nutrient_id
-- JOIN dim_source s ON s.source_id = fs.source_id
-- JOIN dim_nutrient n ON n.nutrient_id = f.nutrient_id
-- WHERE f.nutrient_id = 15 ORDER BY fs.amount_per_serving DESC;

-- C) Nutrient coverage: % of adult-female RDA in each food serving
-- SELECT s.source_name, n.nutrient_name,
--        ROUND(100.0 * fs.amount_per_serving / r.rda_amount, 1) AS pct_of_rda
-- FROM fact_source_nutrient fs
-- JOIN fact_nutrient_requirement r ON r.nutrient_id = fs.nutrient_id AND r.demographic_id = 4
-- JOIN dim_source s ON s.source_id = fs.source_id
-- JOIN dim_nutrient n ON n.nutrient_id = fs.nutrient_id
-- WHERE s.source_type IN ('food','nut_seed','herb')
-- ORDER BY pct_of_rda DESC;

-- D) Which nutrient risks apply to each ethnicity group, and which conditions they relate to?
-- SELECT e.ethnicity_group, n.nutrient_name, er.risk_level, c.condition_name
-- FROM fact_ethnicity_risk er
-- JOIN dim_ethnicity e ON e.ethnicity_id = er.ethnicity_id
-- JOIN dim_nutrient n ON n.nutrient_id = er.nutrient_id
-- JOIN fact_condition_deficiency f ON f.nutrient_id = er.nutrient_id
-- JOIN dim_condition c ON c.condition_id = f.condition_id
-- WHERE f.association_strength = 3;

-- E) Is a supplement dose over the daily requirement? (flags possible excess)
-- SELECT s.source_name, n.nutrient_name, fs.amount_per_serving, r.rda_amount,
--        ROUND(fs.amount_per_serving / r.rda_amount, 1) AS times_rda
-- FROM fact_source_nutrient fs
-- JOIN dim_source s ON s.source_id = fs.source_id AND s.source_type = 'supplement'
-- JOIN dim_nutrient n ON n.nutrient_id = fs.nutrient_id
-- JOIN fact_nutrient_requirement r ON r.nutrient_id = fs.nutrient_id AND r.demographic_id = 4
-- ORDER BY times_rda DESC;
-- =====================================================================
-- EXTENSION 2 (v3): gender split for teens, protein + creatine guidelines,
-- fish / meat / protein sources, reference body weights, food groups.
-- Run AFTER supplements_dataset_v2_mysql.sql
-- (or use supplements_dataset_v3_mysql.sql, which contains everything).
--
-- Gender: dim_demographic.sex (M / F / Any) already existed. Here the
-- single 'Teen 14-18' group is split into male and female, because
-- protein, iron, magnesium and others differ by sex at that age.
-- Toddler, child 4-8 and pre-teen 9-13 stay 'Any' (RDAs are the same).
--
-- Protein : official RDA is 0.8 g/kg body weight (higher in childhood and
--           pregnancy). target_amount = commonly cited 1.2 g/kg for active
--           and older adults. upper_amount = 2.0 g/kg (adults).
-- Creatine: there is NO official RDA. The body makes about 1 g/day and an
--           omnivore diet adds about 1 g/day. Studied supplement dose for
--           healthy adults is 3-5 g/day. No recommendation exists for
--           children, teens, or pregnancy / breastfeeding (left NULL).
--           People with kidney disease should ask a doctor first.
-- Food creatine values are estimates (raw meat ~3-7 g/kg, loses some in
-- cooking). Educational use only. NOT medical advice.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1) Split teens by gender
-- ---------------------------------------------------------------------
INSERT INTO dim_demographic VALUES (12, 'Teen female 14-18', 14, 18, 'F', 0, 0);

-- copy the existing teen rows (which held the female values) to the new group
INSERT INTO fact_nutrient_requirement
SELECT 12, nutrient_id, rda_amount, berg_suggested_amount
FROM fact_nutrient_requirement
WHERE demographic_id = 2;

UPDATE dim_demographic
SET group_label = 'Teen male 14-18', sex = 'M'
WHERE demographic_id = 2;

-- male teen values where they differ from female
UPDATE fact_nutrient_requirement
SET rda_amount = CASE nutrient_id
    WHEN 3  THEN 410    -- magnesium
    WHEN 4  THEN 3000   -- potassium
    WHEN 5  THEN 11     -- zinc
    WHEN 7  THEN 1.2    -- B1
    WHEN 9  THEN 11     -- iron
    WHEN 12 THEN 75     -- vitamin C
    WHEN 13 THEN 1.3    -- B6
    ELSE rda_amount END
WHERE demographic_id = 2;

-- ---------------------------------------------------------------------
-- 2) Reference body weight (kg) per demographic, for per-kg calculations
-- ---------------------------------------------------------------------
ALTER TABLE dim_demographic ADD COLUMN ref_weight_kg DECIMAL(5,1);

UPDATE dim_demographic
SET ref_weight_kg = CASE demographic_id
    WHEN 1 THEN 22  WHEN 2 THEN 61  WHEN 3 THEN 70  WHEN 4 THEN 57
    WHEN 5 THEN 57  WHEN 6 THEN 57  WHEN 7 THEN 70  WHEN 8 THEN 57
    WHEN 9 THEN 13  WHEN 10 THEN 36 WHEN 11 THEN 54 WHEN 12 THEN 54
    END
WHERE demographic_id > 0;

-- ---------------------------------------------------------------------
-- 3) New nutrients
-- ---------------------------------------------------------------------
INSERT INTO dim_nutrient VALUES
(17, 'Protein',  'macronutrient', 'g'),
(18, 'Creatine', 'other',         'g');

-- ---------------------------------------------------------------------
-- 4) Intake guideline table (protein + creatine, per demographic)
-- ---------------------------------------------------------------------
CREATE TABLE fact_intake_guideline (
    demographic_id  INTEGER NOT NULL,
    nutrient_id     INTEGER NOT NULL,
    official_amount DECIMAL(10,2),     -- RDA/AI per day (g); NULL if none exists
    target_amount   DECIMAL(10,2),     -- commonly cited target per day (g)
    upper_amount    DECIMAL(10,2),     -- conservative upper guideline per day (g)
    note            VARCHAR(200),
    PRIMARY KEY (demographic_id, nutrient_id),
    FOREIGN KEY (demographic_id) REFERENCES dim_demographic(demographic_id),
    FOREIGN KEY (nutrient_id) REFERENCES dim_nutrient(nutrient_id)
);

-- Protein (nutrient 17), grams per day
INSERT INTO fact_intake_guideline VALUES
(1,  17, 19, NULL, NULL, 'About 0.95 g/kg in childhood'),
(2,  17, 52, NULL, NULL, 'Teen male, about 0.85 g/kg'),
(12, 17, 46, NULL, NULL, 'Teen female, about 0.85 g/kg'),
(3,  17, 56, 84,   140,  'Adult male: RDA 0.8 g/kg, target 1.2 g/kg, upper 2.0 g/kg'),
(4,  17, 46, 68,   114,  'Adult female: RDA 0.8 g/kg, target 1.2 g/kg, upper 2.0 g/kg'),
(5,  17, 71, NULL, NULL, 'Pregnancy RDA 1.1 g/kg; discuss higher intakes with a doctor'),
(6,  17, 71, NULL, NULL, 'Breastfeeding RDA 1.3 g/kg'),
(7,  17, 56, 84,   140,  'Older adults often advised 1.0-1.2 g/kg to limit muscle loss'),
(8,  17, 46, 68,   114,  'Older adults often advised 1.0-1.2 g/kg to limit muscle loss'),
(9,  17, 13, NULL, NULL, 'About 1.05 g/kg for toddlers'),
(10, 17, 34, NULL, NULL, 'About 0.95 g/kg for pre-teens'),
(11, 17, 71, NULL, NULL, 'Pregnancy RDA; discuss with a doctor');

-- Creatine (nutrient 18), grams per day. No RDA exists.
INSERT INTO fact_intake_guideline VALUES
(1,  18, NULL, NULL, NULL, 'No recommendation; research in children is limited'),
(2,  18, NULL, NULL, NULL, 'No recommendation for teens; ask a doctor'),
(12, 18, NULL, NULL, NULL, 'No recommendation for teens; ask a doctor'),
(3,  18, NULL, 5,    10,   'Studied maintenance dose 3-5 g/day; diet gives about 1 g/day, body makes about 1 g/day'),
(4,  18, NULL, 5,    10,   'Studied maintenance dose 3-5 g/day; diet gives about 1 g/day, body makes about 1 g/day'),
(5,  18, NULL, NULL, NULL, 'Not established in pregnancy; ask a doctor'),
(6,  18, NULL, NULL, NULL, 'Not established while breastfeeding; ask a doctor'),
(7,  18, NULL, 5,    10,   'Studied together with resistance training in older adults; check kidney function first'),
(8,  18, NULL, 5,    10,   'Studied together with resistance training in older adults; check kidney function first'),
(9,  18, NULL, NULL, NULL, 'No recommendation for toddlers'),
(10, 18, NULL, NULL, NULL, 'No recommendation for pre-teens'),
(11, 18, NULL, NULL, NULL, 'Not established in pregnancy; ask a doctor');

-- ---------------------------------------------------------------------
-- 5) New sources: meat, fish, dairy, plant protein, whey, creatine
-- ---------------------------------------------------------------------
INSERT INTO dim_source VALUES
(47, 'Whey protein powder',                 'supplement', '1 scoop (30 g)'),
(48, 'Creatine monohydrate powder',         'supplement', '5 g (about 1 tsp)'),
(49, 'Beef sirloin steak, cooked',          'food',       '3 oz (85 g)'),
(50, 'Pork loin, cooked',                   'food',       '3 oz (85 g)'),
(51, 'Chicken thigh, skinless, cooked',     'food',       '3 oz (85 g)'),
(52, 'Lamb leg, cooked',                    'food',       '3 oz (85 g)'),
(53, 'Atlantic herring, cooked',            'food',       '3 oz (85 g)'),
(54, 'Atlantic cod, cooked',                'food',       '3 oz (85 g)'),
(55, 'Shrimp, cooked',                      'food',       '3 oz (85 g)'),
(56, 'Greek yogurt, plain nonfat',          'food',       '1 cup (245 g)'),
(57, 'Tofu, firm, calcium-set',             'food',       '1/2 cup (126 g)');

-- food group (fish / meat / plant protein etc.) for all sources
ALTER TABLE dim_source ADD COLUMN food_group VARCHAR(20);

UPDATE dim_source SET food_group = 'fish_seafood'   WHERE source_id IN (3,6,12,32,37,53,54,55);
UPDATE dim_source SET food_group = 'meat_poultry'   WHERE source_id IN (4,33,49,50,51,52);
UPDATE dim_source SET food_group = 'egg_dairy'      WHERE source_id IN (5,8,35,56);
UPDATE dim_source SET food_group = 'plant_protein'  WHERE source_id IN (7,11,34,57);
UPDATE dim_source SET food_group = 'veg_fruit'      WHERE source_id IN (1,2,9,10,13,38);
UPDATE dim_source SET food_group = 'nut_seed'       WHERE source_id IN (14,15,16,36,39);
UPDATE dim_source SET food_group = 'herb'           WHERE source_id IN (17,18,19,20,40,41);
UPDATE dim_source SET food_group = 'supplement'     WHERE source_id IN (21,22,23,24,25,26,27,28,29,30,31,42,43,44,45,46,47,48);

-- ---------------------------------------------------------------------
-- 6) Protein (17, g) and creatine (18, g) content per serving
-- ---------------------------------------------------------------------
INSERT INTO fact_source_nutrient VALUES
-- protein in existing sources
(1,17,5.3,'usda_approx'),(2,17,4,'usda_approx'),(3,17,22,'usda_approx'),
(4,17,24.5,'usda_approx'),(5,17,2.7,'usda_approx'),(6,17,23,'usda_approx'),
(7,17,14,'usda_approx'),(8,17,7,'usda_approx'),(9,17,2.3,'usda_approx'),
(10,17,1.3,'usda_approx'),(11,17,17.9,'usda_approx'),(12,17,11,'usda_approx'),
(13,17,1.2,'usda_approx'),(14,17,6,'usda_approx'),(15,17,8.5,'usda_approx'),
(16,17,4,'usda_approx'),(17,17,0.4,'usda_approx'),(18,17,1.5,'usda_approx'),
(19,17,0.5,'estimate'),(20,17,0.1,'estimate'),
(32,17,21,'usda_approx'),(33,17,26,'usda_approx'),(34,17,14.5,'usda_approx'),
(35,17,6.3,'usda_approx'),(36,17,5.5,'usda_approx'),(37,17,20,'usda_approx'),
(38,17,4.6,'usda_approx'),(39,17,6,'usda_approx'),(40,17,1.9,'estimate'),
(41,17,2.9,'usda_approx'),
-- creatine in existing sources (estimates)
(3,18,0.3,'estimate'),(33,18,0.3,'estimate'),(37,18,0.3,'estimate'),
-- new sources
(47,17,24,'label'),
(48,18,5,'label'),
(49,17,25,'usda_approx'),(49,18,0.4,'estimate'),(49,5,5,'usda_approx'),
(49,6,2.4,'usda_approx'),(49,9,2.3,'usda_approx'),
(50,17,22,'usda_approx'),(50,18,0.4,'estimate'),(50,7,0.8,'usda_approx'),(50,15,38,'usda_approx'),
(51,17,21,'usda_approx'),(51,18,0.3,'estimate'),(51,5,2.5,'usda_approx'),
(52,17,23,'usda_approx'),(52,18,0.4,'estimate'),(52,5,4,'usda_approx'),(52,6,2.2,'usda_approx'),
(53,17,20,'usda_approx'),(53,18,0.7,'estimate'),(53,14,1700,'usda_approx'),
(53,6,11,'usda_approx'),(53,1,5,'usda_approx'),
(54,17,20,'usda_approx'),(54,18,0.3,'estimate'),(54,15,32,'usda_approx'),(54,6,0.9,'usda_approx'),
(55,17,20,'usda_approx'),(55,15,34,'usda_approx'),(55,8,35,'usda_approx'),(55,6,1.2,'usda_approx'),
(56,17,23,'usda_approx'),(56,11,250,'usda_approx'),
(57,17,21,'usda_approx'),(57,11,253,'usda_approx'),(57,9,3.4,'usda_approx');

-- ---------------------------------------------------------------------
-- 7) New conditions and links
-- ---------------------------------------------------------------------
INSERT INTO dim_condition VALUES
(32, 'Sarcopenia (age-related muscle loss)', 'musculoskeletal', 'Loss of muscle mass and strength with age'),
(33, 'Protein deficiency / low blood protein','general',         'Swelling, thinning hair, slow healing, muscle loss');

INSERT INTO fact_condition_deficiency VALUES
(32,17,3),(32,18,2),(32,1,2),
(33,17,3),
(7,17,2),
(28,17,2);

-- =====================================================================
-- SAMPLE QUERIES (v3)
-- =====================================================================

-- 1) Protein RDA per kg body weight, per demographic and sex
-- SELECT d.group_label, d.sex, d.ref_weight_kg, g.official_amount AS protein_g,
--        ROUND(g.official_amount / d.ref_weight_kg, 2) AS g_per_kg
-- FROM fact_intake_guideline g
-- JOIN dim_demographic d ON d.demographic_id = g.demographic_id
-- WHERE g.nutrient_id = 17;

-- 2) Fish and meat ranked by protein per serving
-- SELECT s.source_name, s.food_group, fs.amount_per_serving AS protein_g
-- FROM fact_source_nutrient fs
-- JOIN dim_source s ON s.source_id = fs.source_id
-- WHERE fs.nutrient_id = 17 AND s.food_group IN ('fish_seafood','meat_poultry')
-- ORDER BY protein_g DESC;

-- 3) How many 3 oz servings of chicken breast does an adult woman need
--    to reach her protein RDA and her protein target?
-- SELECT g.official_amount, g.target_amount,
--        ROUND(g.official_amount / fs.amount_per_serving, 1) AS servings_rda,
--        ROUND(g.target_amount   / fs.amount_per_serving, 1) AS servings_target
-- FROM fact_intake_guideline g
-- JOIN fact_source_nutrient fs ON fs.source_id = 33 AND fs.nutrient_id = 17
-- WHERE g.demographic_id = 4 AND g.nutrient_id = 17;

-- 4) Creatine from food: best sources, and how it compares with the 5 g supplement dose
-- SELECT s.source_name, s.food_group, fs.amount_per_serving AS creatine_g
-- FROM fact_source_nutrient fs
-- JOIN dim_source s ON s.source_id = fs.source_id
-- WHERE fs.nutrient_id = 18
-- ORDER BY creatine_g DESC;

-- 5) Male vs female differences in daily needs (adults 19-50)
-- SELECT n.nutrient_name, n.unit,
--        m.rda_amount AS male, f.rda_amount AS female
-- FROM fact_nutrient_requirement m
-- JOIN fact_nutrient_requirement f ON f.nutrient_id = m.nutrient_id AND f.demographic_id = 4
-- JOIN dim_nutrient n ON n.nutrient_id = m.nutrient_id
-- WHERE m.demographic_id = 3 AND m.rda_amount <> f.rda_amount;

-- 6) Protein per day of a pregnant woman vs a non-pregnant woman
-- SELECT d.group_label, g.official_amount
-- FROM fact_intake_guideline g
-- JOIN dim_demographic d ON d.demographic_id = g.demographic_id
-- WHERE g.nutrient_id = 17 AND d.sex = 'F' AND d.age_min = 19;
-- =====================================================================
-- EXTENSION 3 (v4): vitamin D3 doses in IU (official vs Dr. Berg),
-- fibroids, ADHD, lions mane, ethnicity (Black women), cancer-risk link.
-- Run AFTER supplements_dataset_v3_mysql.sql
-- (or use supplements_dataset_v4_mysql.sql, which contains everything).
--
-- IMPORTANT
--  * 1 mcg vitamin D = 40 IU.  600 IU = 15 mcg, 4,000 IU = 100 mcg.
--  * The old RDA column for D3 (15 mcg = 600 IU) is the OFFICIAL minimum,
--    which is why it is lower than Berg's numbers. Berg's amounts are in
--    the berg_suggested_amount column and in fact_vitamin_d_guideline.
--  * dose_source says where each number comes from:
--      'NIH RDA'                 official recommended amount
--      'NIH upper limit'         official tolerable upper intake level
--      'Berg (as reported)'      Berg's maintenance / children figures,
--                                as quoted by the user and secondary sources
--      'User-reported (Berg)'    dose the user says they follow
--      'Berg (secondary source)' figure found on podcast/summary pages
--    These are NOT verified against the original videos.
--  * Berg doses above the upper limit are recorded as his claims, not as
--    safe or recommended values. Keep an eye on the times_upper_limit
--    query below. Very high doses are normally monitored with blood tests
--    (25-OH vitamin D and calcium) by a doctor.
--  * Lions mane: limited human evidence; no established pediatric dose.
--  * Educational use only. NOT medical advice.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1) Update Berg-suggested D3 in the main requirement table (mcg)
--    250 mcg = 10,000 IU (adults), 50 mcg = 2,000 IU (children)
-- ---------------------------------------------------------------------
UPDATE fact_nutrient_requirement
SET berg_suggested_amount = 250
WHERE nutrient_id = 1 AND demographic_id IN (3,4,7,8);

UPDATE fact_nutrient_requirement
SET berg_suggested_amount = 50
WHERE nutrient_id = 1 AND demographic_id IN (1,9,10);

-- ---------------------------------------------------------------------
-- 2) New nutrient: lions mane
-- ---------------------------------------------------------------------
INSERT INTO dim_nutrient VALUES (19, 'Lions mane extract', 'herb_supplement', 'mg');

-- ---------------------------------------------------------------------
-- 3) New conditions
-- ---------------------------------------------------------------------
INSERT INTO dim_condition VALUES
(34, 'Uterine fibroids',                      'reproductive', 'Heavy periods, pelvic pressure, frequent urination'),
(35, 'ADHD',                                  'nervous',      'Inattention, hyperactivity, impulsivity'),
(36, 'Cancer risk (low vitamin D status)',    'cancer',       'Observational link only; large trials are mixed');

-- Links: (35,19,1) = lions mane is a suggested supportive herb for ADHD
-- (limited evidence), not a deficiency.
INSERT INTO fact_condition_deficiency VALUES
(34,1,2),
(35,14,2),(35,5,2),(35,9,2),(35,3,2),(35,1,1),(35,19,1),
(36,1,1);

-- ---------------------------------------------------------------------
-- 4) Vitamin D guideline table (IU per day)
-- ---------------------------------------------------------------------
CREATE TABLE fact_vitamin_d_guideline (
    guideline_id   INTEGER PRIMARY KEY,
    demographic_id INTEGER NOT NULL,
    ethnicity_id   INTEGER,
    condition_id   INTEGER,
    purpose        VARCHAR(60) NOT NULL,
    dose_iu_min    INTEGER,
    dose_iu_max    INTEGER,
    dose_source    VARCHAR(40) NOT NULL,
    note           VARCHAR(300),
    FOREIGN KEY (demographic_id) REFERENCES dim_demographic(demographic_id),
    FOREIGN KEY (ethnicity_id)   REFERENCES dim_ethnicity(ethnicity_id),
    FOREIGN KEY (condition_id)   REFERENCES dim_condition(condition_id)
);

-- Official RDA (ids 1-12), one per demographic
INSERT INTO fact_vitamin_d_guideline VALUES
(1,  1,  NULL, NULL, 'RDA', 600, 600, 'NIH RDA', 'Child 4-8'),
(2,  2,  NULL, NULL, 'RDA', 600, 600, 'NIH RDA', 'Teen male'),
(3,  3,  NULL, NULL, 'RDA', 600, 600, 'NIH RDA', 'Adult male'),
(4,  4,  NULL, NULL, 'RDA', 600, 600, 'NIH RDA', 'Adult female'),
(5,  5,  NULL, NULL, 'RDA', 600, 600, 'NIH RDA', 'Pregnancy'),
(6,  6,  NULL, NULL, 'RDA', 600, 600, 'NIH RDA', 'Breastfeeding'),
(7,  7,  NULL, NULL, 'RDA', 800, 800, 'NIH RDA', 'Age 71+ value (600 IU at 51-70)'),
(8,  8,  NULL, NULL, 'RDA', 800, 800, 'NIH RDA', 'Age 71+ value (600 IU at 51-70)'),
(9,  9,  NULL, NULL, 'RDA', 600, 600, 'NIH RDA', 'Toddler 1-3'),
(10, 10, NULL, NULL, 'RDA', 600, 600, 'NIH RDA', 'Pre-teen 9-13'),
(11, 11, NULL, NULL, 'RDA', 600, 600, 'NIH RDA', 'Pregnant teen'),
(12, 12, NULL, NULL, 'RDA', 600, 600, 'NIH RDA', 'Teen female');

-- Official tolerable upper limit (ids 13-24)
INSERT INTO fact_vitamin_d_guideline VALUES
(13, 1,  NULL, NULL, 'Upper limit', 3000, 3000, 'NIH upper limit', 'Age 4-8'),
(14, 2,  NULL, NULL, 'Upper limit', 4000, 4000, 'NIH upper limit', NULL),
(15, 3,  NULL, NULL, 'Upper limit', 4000, 4000, 'NIH upper limit', NULL),
(16, 4,  NULL, NULL, 'Upper limit', 4000, 4000, 'NIH upper limit', NULL),
(17, 5,  NULL, NULL, 'Upper limit', 4000, 4000, 'NIH upper limit', NULL),
(18, 6,  NULL, NULL, 'Upper limit', 4000, 4000, 'NIH upper limit', NULL),
(19, 7,  NULL, NULL, 'Upper limit', 4000, 4000, 'NIH upper limit', NULL),
(20, 8,  NULL, NULL, 'Upper limit', 4000, 4000, 'NIH upper limit', NULL),
(21, 9,  NULL, NULL, 'Upper limit', 2500, 2500, 'NIH upper limit', 'Age 1-3'),
(22, 10, NULL, NULL, 'Upper limit', 4000, 4000, 'NIH upper limit', NULL),
(23, 11, NULL, NULL, 'Upper limit', 4000, 4000, 'NIH upper limit', NULL),
(24, 12, NULL, NULL, 'Upper limit', 4000, 4000, 'NIH upper limit', NULL);

-- Dr. Berg (as reported) and user-reported doses (ids 25-34)
INSERT INTO fact_vitamin_d_guideline VALUES
(25, 3, NULL, NULL, 'General maintenance', 8000, 10000, 'Berg (as reported)',
 'Berg says standard 600-800 IU only prevents rickets; advises taking D3 with magnesium, K2 and zinc'),
(26, 4, NULL, NULL, 'General maintenance', 8000, 10000, 'Berg (as reported)',
 'Same maintenance range for adult women'),
(27, 7, NULL, NULL, 'General maintenance', 8000, 10000, 'Berg (as reported)', NULL),
(28, 8, NULL, NULL, 'General maintenance', 8000, 10000, 'Berg (as reported)', NULL),
(29, 9, NULL, NULL, 'Children minimum', 2000, NULL, 'Berg (as reported)',
 'Reported as at least 2,000 IU for children. Toddler upper limit is 2,500 IU'),
(30, 1, NULL, NULL, 'Children minimum', 2000, NULL, 'Berg (as reported)',
 'Reported as at least 2,000 IU for children'),
(31, 10, NULL, NULL, 'Children minimum', 2000, NULL, 'Berg (as reported)',
 'Reported as at least 2,000 IU for children'),
(32, 4, NULL, 34, 'Fibroids', 20000, 20000, 'User-reported (Berg)',
 'Dose the user says they follow; about 5 times the 4,000 IU upper limit. Have blood levels and calcium checked'),
(33, 4, NULL, 34, 'Fibroids', 50000, 50000, 'Berg (secondary source)',
 'Figure on a Berg podcast page, with K2 500 mcg, magnesium 800 mg, zinc 50 mg, B6 and boron. A Science Feedback review called it unsupported and unsafe; trials used weekly doses'),
(34, 4, 1, NULL, 'Dark skin (Black women)', NULL, NULL, 'Berg (as reported)',
 'Reported as needing more than the general dose (low D linked to fibroids and cancer in studies). No exact figure found; add one if you have it');

-- ---------------------------------------------------------------------
-- 5) Ethnicity: stronger reason for Black / dark-skinned women
-- ---------------------------------------------------------------------
UPDATE fact_ethnicity_risk
SET reason = 'Higher melanin lowers sun vitamin D; low levels linked to fibroids and some cancers'
WHERE ethnicity_id = 1 AND nutrient_id = 1;

-- ---------------------------------------------------------------------
-- 6) Lions mane supplement and intake guideline (mg per day)
-- ---------------------------------------------------------------------
INSERT INTO dim_source (source_id, source_name, source_type, serving_desc, food_group) VALUES
(58, 'Lions mane mushroom extract capsule', 'supplement', '1 capsule (500 mg)', 'supplement');

INSERT INTO fact_source_nutrient VALUES (58, 19, 500, 'label');

INSERT INTO fact_intake_guideline VALUES
(3,  19, NULL, 1000, NULL, 'Human studies used roughly 500-3,000 mg/day; evidence is limited'),
(4,  19, NULL, 1000, NULL, 'Human studies used roughly 500-3,000 mg/day; evidence is limited'),
(7,  19, NULL, 1000, NULL, 'Human studies used roughly 500-3,000 mg/day; evidence is limited'),
(8,  19, NULL, 1000, NULL, 'Human studies used roughly 500-3,000 mg/day; evidence is limited'),
(1,  19, NULL, NULL, NULL, 'Berg suggests it for children with ADHD (as reported); no established pediatric dose, ask a pediatrician'),
(9,  19, NULL, NULL, NULL, 'No established pediatric dose, ask a pediatrician'),
(10, 19, NULL, NULL, NULL, 'Berg suggests it for children with ADHD (as reported); no established pediatric dose, ask a pediatrician'),
(2,  19, NULL, NULL, NULL, 'Berg suggests it for kids with ADHD (as reported); no established pediatric dose, ask a pediatrician'),
(12, 19, NULL, NULL, NULL, 'Berg suggests it for kids with ADHD (as reported); no established pediatric dose, ask a pediatrician'),
(5,  19, NULL, NULL, NULL, 'Not enough safety data in pregnancy'),
(6,  19, NULL, NULL, NULL, 'Not enough safety data while breastfeeding'),
(11, 19, NULL, NULL, NULL, 'Not enough safety data in pregnancy');

-- =====================================================================
-- SAMPLE QUERIES (v4)
-- =====================================================================

-- 1) Compare Berg / user doses with the official upper limit
-- SELECT d.group_label, g.purpose, g.dose_iu_min AS dose_iu, g.dose_source,
--        u.dose_iu_min AS upper_limit_iu,
--        ROUND(g.dose_iu_min / u.dose_iu_min, 1) AS times_upper_limit
-- FROM fact_vitamin_d_guideline g
-- JOIN dim_demographic d ON d.demographic_id = g.demographic_id
-- JOIN fact_vitamin_d_guideline u
--   ON u.demographic_id = g.demographic_id AND u.dose_source = 'NIH upper limit'
-- WHERE (g.dose_source LIKE 'Berg%' OR g.dose_source LIKE 'User%')
--   AND g.dose_iu_min IS NOT NULL
-- ORDER BY times_upper_limit DESC;

-- 2) Vitamin D in IU: RDA vs Berg suggestion per demographic
-- SELECT d.group_label, d.sex, r.rda_amount * 40 AS rda_iu,
--        r.berg_suggested_amount * 40 AS berg_iu
-- FROM fact_nutrient_requirement r
-- JOIN dim_demographic d ON d.demographic_id = r.demographic_id
-- WHERE r.nutrient_id = 1;

-- 3) Everything the dataset says about vitamin D in Black women
-- SELECT e.ethnicity_group, er.risk_level, er.reason, g.purpose, g.note
-- FROM fact_ethnicity_risk er
-- JOIN dim_ethnicity e ON e.ethnicity_id = er.ethnicity_id
-- LEFT JOIN fact_vitamin_d_guideline g ON g.ethnicity_id = er.ethnicity_id
-- WHERE er.nutrient_id = 1 AND er.ethnicity_id = 1;

-- 4) What is linked to ADHD, including lions mane
-- SELECT c.condition_name, n.nutrient_name, f.association_strength
-- FROM fact_condition_deficiency f
-- JOIN dim_condition c ON c.condition_id = f.condition_id
-- JOIN dim_nutrient n ON n.nutrient_id = f.nutrient_id
-- WHERE c.condition_id = 35 ORDER BY f.association_strength DESC;

-- 5) Fibroid-related vitamin D records
-- SELECT purpose, dose_iu_min, dose_source, note
-- FROM fact_vitamin_d_guideline WHERE condition_id = 34;
