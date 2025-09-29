--overall cohort
SELECT 
	COUNT(*)	AS num_rows, 
	SUM(stroke)	AS strokes,
	ROUND(100.0 * AVG(stroke)::numeric, 2) AS stroke_rate_percent
FROM public.mainstrokedata_clean;
-- 10 rows
SELECT * FROM public.mainstrokedata_clean LIMIT 10;

-- preliminary analysis - summaries
-- counts for gender
SELECT gender,         COUNT(*) AS num, ROUND(100.0*COUNT(*)/(SELECT COUNT(*) FROM public.mainstrokedata_clean),2) AS percnt
FROM public.mainstrokedata_clean GROUP BY gender ORDER BY num DESC;

-- counts for work_type
SELECT work_type,      COUNT(*) AS num, ROUND(100.0*COUNT(*)/(SELECT COUNT(*) FROM public.mainstrokedata_clean),2) AS percnt
FROM public.mainstrokedata_clean GROUP BY work_type ORDER BY num DESC;

-- counts for smoking status
SELECT smoking_status, COUNT(*) AS num, ROUND(100.0*COUNT(*)/(SELECT COUNT(*) FROM public.mainstrokedata_clean),2) AS percnt
FROM public.mainstrokedata_clean GROUP BY smoking_status ORDER BY num DESC;

-- binary counts
SELECT ever_marriedb,	COUNT(*) AS num FROM public.mainstrokedata_clean GROUP BY ever_marriedb	ORDER BY ever_marriedb;
SELECT residence_typeb,	COUNT(*) AS num FROM public.mainstrokedata_clean GROUP BY residence_typeb	ORDER BY residence_typeb;
SELECT hypertension,	COUNT(*) AS num FROM public.mainstrokedata_clean GROUP BY hypertension	ORDER BY hypertension;
SELECT heart_disease,	COUNT(*) AS num FROM public.mainstrokedata_clean GROUP BY heart_disease	ORDER BY heart_disease;
SELECT stroke,	COUNT(*) AS n FROM public.mainstrokedata_clean GROUP BY stroke	ORDER BY stroke;

-- age 
SELECT
	MIN(age) AS min_age,
	MAX(age) AS max_age,
	ROUND(AVG(age)::numeric,2) AS avg_age,
	percentile_cont(0.25) WITHIN GROUP (ORDER BY age) AS p25,
	percentile_cont(0.50) WITHIN GROUP (ORDER BY age) AS median,
	percentile_cont(0.75) WITHIN GROUP (ORDER BY age) AS p75
FROM public.mainstrokedata_clean
WHERE age IS NOT NULL;

-- bmi
SELECT
	MIN(bmi) AS min_bmi,
	MAX(bmi) AS max_bmi,
	ROUND(AVG(bmi)::numeric,2) AS avg_bmi,
	percentile_cont(0.25) WITHIN GROUP (ORDER BY bmi) AS p25,
	percentile_cont(0.50) WITHIN GROUP (ORDER BY bmi) AS median,
	percentile_cont(0.75) WITHIN GROUP (ORDER BY bmi) AS p75
FROM public.mainstrokedata_clean
WHERE bmi IS NOT NULL;

-- glucose
SELECT
	MIN(avg_glucose_level) AS min_avg_glucose_level,
	MAX(avg_glucose_level) AS max_avg_glucose_level,
	ROUND(AVG(avg_glucose_level)::numeric,2) AS avg_avg_glucose_level,
	percentile_cont(0.25) WITHIN GROUP (ORDER BY avg_glucose_level) AS p25,
	percentile_cont(0.50) WITHIN GROUP (ORDER BY avg_glucose_level) AS median,
	percentile_cont(0.75) WITHIN GROUP (ORDER BY avg_glucose_level) AS p75
FROM public.mainstrokedata_clean
WHERE avg_glucose_level IS NOT NULL;

-- stroke rate by feature
-- gender
SELECT gender,
	COUNT(*) AS num,
	SUM(stroke) AS strokes,
	ROUND(100.0 * AVG(stroke)::numeric, 2) AS stroke_rate_percent
FROM public.mainstrokedata_clean
GROUP BY gender
ORDER BY stroke_rate_percent DESC;

-- smoking
SELECT smoking_status,
	COUNT(*) AS num,
	SUM(stroke) AS strokes,
	ROUND(100.0 * AVG(stroke)::numeric, 2) AS stroke_rate_percent
FROM public.mainstrokedata_clean
GROUP BY smoking_status
ORDER BY stroke_rate_percent DESC;

-- work type
SELECT work_type, 
	COUNT(*) AS num,
	SUM(stroke) AS strokes,
	ROUND(100.0 * AVG(stroke)::numeric, 2) AS stroke_rate_percent
FROM public.mainstrokedata_clean
GROUP BY work_type
ORDER BY stroke_rate_percent DESC;

-- residence type 
SELECT residence_type, 
	COUNT(*) AS num,
	ROUND(100.0 * AVG(stroke)::numeric, 2) AS stroke_rate_percent
FROM public.mainstrokedata_clean
GROUP BY residence_type
ORDER BY stroke_rate_percent DESC;

-- hypertension and heart disease (tog because both chronic heart)
SELECT hypertension, heart_disease, 
	COUNT(*) AS num,
	ROUND(100.0 * AVG(stroke)::numeric, 2) AS stroke_rate_percent
FROM public.mainstrokedata_clean
GROUP BY hypertension, heart_disease
ORDER BY hypertension DESC, heart_disease DESC;

-- buckets 
-- age 
WITH a AS (
	SELECT *, 
		CASE
			WHEN age < 30 THEN 'Under 30'
			WHEN age < 40 THEN '30-39'
			WHEN age < 50 THEN '40-49'
			WHEN age < 60 THEN '50-59'
			WHEN age < 70 THEN '60-69'
			WHEN age < 80 THEN '70-79'
			WHEN age < 90 THEN '80-89'
			WHEN age < 100 THEN '90-99'
			ELSE '100+'
		END AS age_band
	FROM public.mainstrokedata_clean
)
SELECT age_band, COUNT(*) AS num,
	ROUND(100.0 * AVG(stroke)::numeric, 2) AS stroke_rate_percent
FROM a
GROUP BY age_band
ORDER BY num DESC;

-- bmi 
WITH b AS (
	SELECT *, 
		CASE
			WHEN bmi IS NULL THEN 'unknown'
			WHEN bmi < 18.5 THEN 'underweight'
			WHEN bmi < 25 THEN 'normal'
			WHEN bmi < 30 THEN 'overweight'
			ELSE 'obese'
		END AS bmi_c
	FROM public.mainstrokedata_clean
)
SELECT bmi_c, COUNT(*) AS num,
	ROUND(100.0 * AVG(stroke)::numeric, 2) AS stroke_rate_percent
FROM b
GROUP BY bmi_c
ORDER BY stroke_rate_percent DESC;

--glucose 
WITH g AS (
	SELECT *, 
		CASE
			WHEN avg_glucose_level IS NULL THEN 'unknown'
			WHEN avg_glucose_level < 100 THEN 'normal'
			WHEN avg_glucose_level < 126 THEN 'pre-diabetic'
			ELSE 'diabetic'
		END AS glucose_c
	FROM public.mainstrokedata_clean
)
SELECT glucose_c, COUNT(*) AS num,
	ROUND(100.0 * AVG(stroke)::numeric, 2) AS stroke_rate_percent
FROM g
GROUP BY glucose_c
ORDER BY stroke_rate_percent DESC;
			
-- ranking smoking status groups by risk 
SELECT smoking_status,
	COUNT(*) AS num,
	ROUND(100.0 * AVG(stroke)::numeric, 2) AS stroke_rate_percent,
	RANK() OVER (ORDER BY AVG(stroke) DESC) AS risk_rank
FROM public.mainstrokedata_clean
GROUP BY smoking_status
ORDER BY risk_rank, smoking_status;

-- odds ratios for chronic heart issues 
-- hypertension
WITH hyp AS (
	SELECT
		SUM(CASE WHEN hypertension=1 AND stroke=1 THEN 1 ELSE 0 END) AS a,
    	SUM(CASE WHEN hypertension=1 AND stroke=0 THEN 1 ELSE 0 END) AS b,
    	SUM(CASE WHEN hypertension=0 AND stroke=1 THEN 1 ELSE 0 END) AS c,
    	SUM(CASE WHEN hypertension=0 AND stroke=0 THEN 1 ELSE 0 END) AS d
	FROM public.mainstrokedata_clean
),
h AS ( SELECT (a+0.5) a1, (b+0.5) b1, (c+0.5) c1, (d+0.5) d1 FROM hyp )
SELECT
	'Hypertension' AS factor,
	ROUND(((a1*d1)/(b1*c1))::numeric, 3) AS odds_ratio,
	ROUND(EXP(LN((a1*d1)/(b1*c1)) - 1.96*SQRT(1/a1 + 1/b1 + 1/c1 + 1/d1))::numeric, 3) AS h_lower,
	ROUND(EXP(LN((a1*d1)/(b1*c1)) + 1.96*SQRT(1/a1 + 1/b1 + 1/c1 + 1/d1))::numeric, 3) AS h_upper
FROM h;

-- heart disease 
WITH hd AS (
	SELECT
		SUM(CASE WHEN heart_disease=1 AND stroke=1 THEN 1 ELSE 0 END) AS a,
    	SUM(CASE WHEN heart_disease=1 AND stroke=0 THEN 1 ELSE 0 END) AS b,
    	SUM(CASE WHEN heart_disease=0 AND stroke=1 THEN 1 ELSE 0 END) AS c,
    	SUM(CASE WHEN heart_disease=0 AND stroke=0 THEN 1 ELSE 0 END) AS d
	FROM public.mainstrokedata_clean
),
h AS ( SELECT (a+0.5) a1, (b+0.5) b1, (c+0.5) c1, (d+0.5) d1 FROM hd )
SELECT
	'Heart Disease' AS factor,
	ROUND(((a1*d1)/(b1*c1))::numeric, 3) AS odds_ratio,
	ROUND(EXP(LN((a1*d1)/(b1*c1)) - 1.96*SQRT(1/a1 + 1/b1 + 1/c1 + 1/d1))::numeric, 3) AS h_lower,
	ROUND(EXP(LN((a1*d1)/(b1*c1)) + 1.96*SQRT(1/a1 + 1/b1 + 1/c1 + 1/d1))::numeric, 3) AS h_upper
FROM h;

-- results
CREATE SCHEMA IF NOT EXISTS report;
CREATE OR REPLACE VIEW report.dashboard AS
WITH base AS (
	SELECT *, 
		CASE
			WHEN age < 30 THEN 'Under 30'
			WHEN age < 40 THEN '30-39'
			WHEN age < 50 THEN '40-49'
			WHEN age < 60 THEN '50-59'
			WHEN age < 70 THEN '60-69'
			WHEN age < 80 THEN '70-79'
			WHEN age < 90 THEN '80-89'
			WHEN age < 100 THEN '90-99'
			ELSE '100+'
		END AS age_band, 
		CASE
			WHEN bmi IS NULL THEN 'unknown'
			WHEN bmi < 18.5 THEN 'underweight'
			WHEN bmi < 25 THEN 'normal'
			WHEN bmi < 30 THEN 'overweight'
			ELSE 'obese'
		END AS bmi_c,
		CASE
			WHEN avg_glucose_level IS NULL THEN 'unknown'
			WHEN avg_glucose_level < 100 THEN 'normal'
			WHEN avg_glucose_level < 126 THEN 'pre-diabetic'
			ELSE 'diabetic'
		END AS glucose_c
	FROM public.mainstrokedata_clean
),
overall AS(
	SELECT 'overall'::text AS category, NULL::text AS g1, NULL::text AS g2,
		COUNT(*) AS n, SUM(stroke) AS strokes,
		ROUND(100.0*AVG(stroke)::numeric,2) AS stroke_rate_percent
	FROM base
),
block1 AS (
	SELECT 'gender'::text, gender::text, NULL::text,
		COUNT(*), SUM(stroke), ROUND(100.0*AVG(stroke)::numeric,2) FROM base GROUP BY gender
	UNION ALL
	SELECT 'smoking_status', smoking_status::text, NULL::text,
		COUNT(*), SUM(stroke), ROUND(100.0*AVG(stroke)::numeric,2) FROM base GROUP BY smoking_status
	UNION ALL
	SELECT 'work_type', work_type::text, NULL::text,
		COUNT(*), SUM(stroke), ROUND(100.0*AVG(stroke)::numeric,2) FROM base GROUP BY work_type
	UNION ALL
	SELECT 'residence_type', residence_type::text, NULL::text,
		COUNT(*), SUM(stroke), ROUND(100.0*AVG(stroke)::numeric,2) FROM base GROUP BY residence_type
	UNION ALL
	SELECT 'age_band', age_band::text, NULL::text,
		COUNT(*), SUM(stroke), ROUND(100.0*AVG(stroke)::numeric,2) FROM base GROUP BY age_band
	UNION ALL
	SELECT 'bmi_cat', bmi_c::text, NULL::text,
		COUNT(*), SUM(stroke), ROUND(100.0*AVG(stroke)::numeric,2) FROM base GROUP BY bmi_c
	UNION ALL
	SELECT 'glucose_cat', glucose_c::text, NULL::text,
		COUNT(*), SUM(stroke), ROUND(100.0*AVG(stroke)::numeric,2) FROM base GROUP BY glucose_c
),
block2 AS(
	SELECT 'hypertension_heart_disease', hypertension::text, heart_disease::text,
		COUNT(*), SUM(stroke), ROUND(100.0*AVG(stroke)::numeric,2)
	FROM base
	GROUP BY hypertension, heart_disease
)

SELECT * FROM overall
UNION ALL SELECT * FROM block1
UNION ALL SELECT * FROM block2;

-- view results by category
SELECT * FROM report.dashboard
ORDER BY category, stroke_rate_percent DESC;

-- view results overall
SELECT *
FROM report.dashboard
ORDER BY stroke_rate_percent DESC NULLS LAST, n DESC;

