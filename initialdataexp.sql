SELECT *
FROM public.mainstrokedata_raw;

-- rows in the raw data 
SELECT COUNT(*) AS rows_raw FROM public.mainstrokedata_raw;

-- show 20 of the rows
SELECT * FROM public.mainstrokedata_raw LIMIT 20;

-- columns and their data types
SELECT column_name, data_type, is_nullable, ordinal_position
FROM information_schema.columns
WHERE table_schema = 'public' AND table_name   = 'mainstrokedata_raw'
ORDER BY ordinal_position;

-- non-numerical columns and all of their responses 
WITH value_counts AS (
	SELECT 'gender' AS col, NULLIF(BTRIM(gender::text),'') AS val FROM public.mainstrokedata_raw
	UNION ALL SELECT 'ever_married',   NULLIF(BTRIM(ever_married::text),'')    FROM public.mainstrokedata_raw
  	UNION ALL SELECT 'work_type',      NULLIF(BTRIM(work_type::text),'')       FROM public.mainstrokedata_raw
 	UNION ALL SELECT 'residence_type', NULLIF(BTRIM(residence_type::text),'')  FROM public.mainstrokedata_raw
  	UNION ALL SELECT 'smoking_status', NULLIF(BTRIM(smoking_status::text),'')  FROM public.mainstrokedata_raw
 	UNION ALL SELECT 'hypertension',   NULLIF(BTRIM(hypertension::text),'')    FROM public.mainstrokedata_raw
 	UNION ALL SELECT 'heart_disease',  NULLIF(BTRIM(heart_disease::text),'')   FROM public.mainstrokedata_raw
  	UNION ALL SELECT 'stroke',         NULLIF(BTRIM(stroke::text),'')          FROM public.mainstrokedata_raw
)
SELECT
  col AS column_name,
  COALESCE(NULLIF(val,''),'(NULL)') AS value,
  COUNT(*) AS num,
  ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY col), 2) AS perc
FROM value_counts
GROUP BY col, val
ORDER BY col, num DESC, value;

-- numerical calumns min and max
WITH ago_clean AS (
  SELECT (regexp_replace(age::text,'[^0-9\.]','','g'))::numeric AS clean_num
  FROM public.mainstrokedata_raw
  WHERE age ~ '^[0-9]+(\.[0-9]+)?$'
),
bmi_clean AS (
  SELECT (regexp_replace(bmi::text,'[^0-9\.]','','g'))::numeric AS clean_num
  FROM public.mainstrokedata_raw
  WHERE bmi ~ '^[0-9]+(\.[0-9]+)?$'
),
glucose_clean AS (
  SELECT (regexp_replace(avg_glucose_level::text,'[^0-9\.]','','g'))::numeric AS clean_num
  FROM public.mainstrokedata_raw
  WHERE avg_glucose_level ~ '^[0-9]+(\.[0-9]+)?$'
)
SELECT 'age' AS column_name, COUNT(*) AS n_numeric, MIN(clean_num) AS min_val, MAX(clean_num) AS max_val FROM age_clean
UNION ALL
SELECT 'bmi', COUNT(*), MIN(clean_num), MAX(clean_num) FROM bmi_clean
UNION ALL
SELECT 'avg_glucose_level', COUNT(*), MIN(clean_num), MAX(clean_num) FROM glucose_clean;
