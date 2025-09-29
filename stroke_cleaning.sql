ROLLBACK;
BEGIN;

DROP TABLE IF EXISTS public.mainstrokedata_clean;

-- create new clean table with the correct types
CREATE TABLE public.mainstrokedata_clean (
	id                text,
	gender            text,
	ever_married      text,
	ever_marriedb     smallint,
	work_type         text,
	residence_type    text,
	residence_typeb   smallint,
	smoking_status    text,
	hypertension      smallint,
	heart_disease     smallint,
	stroke            smallint,
	age               integer,
	avg_glucose_level numeric(7,3),
	bmi               numeric(5,2)
);

WITH cleaned AS(
 SELECT
	NULLIF(BTRIM(id::text),'') AS id, --1
-- binary columns: ever_married and residence_type to 0,1
	-- hypertension, heart disease, and stroke already verified only 1,0
	NULLIF(NULLIF(LOWER(BTRIM(gender::text)), 'unknown'), '') AS gender, --2
	LOWER(NULLIF(BTRIM(ever_married::text),''))   AS ever_married, --3
	CASE
		WHEN lower(BTRIM(ever_married::text)) IN ('no') THEN 1
		WHEN lower(BTRIM(ever_married::text)) IN ('yes') THEN 0
		ELSE NULL
	END::smallint AS ever_marriedb, --4
	LOWER(NULLIF(BTRIM(work_type::text),''))      AS work_type, --5
	LOWER(NULLIF(BTRIM(residence_type::text),'')) AS residence_type, --6
	CASE
		WHEN lower(BTRIM(residence_type::text)) IN ('rural') THEN 1
		WHEN lower(BTRIM(residence_type::text)) IN ('urban') THEN 0
		ELSE NULL
	END::smallint AS residence_typeb, --7
	LOWER(NULLIF(BTRIM(smoking_status::text),'')) AS smoking_status, --8
	CASE
		WHEN lower(BTRIM(hypertension::text)) IN ('1') THEN 1
		WHEN lower(BTRIM(hypertension::text)) IN ('0') THEN 0
		ELSE NULL
	END::smallint AS hypertension, --9
	CASE
		WHEN lower(BTRIM(heart_disease::text)) IN ('1') THEN 1
		WHEN lower(BTRIM(heart_disease::text)) IN ('0') THEN 0
		ELSE NULL
	END::smallint AS heart_disease, --10
	CASE
		WHEN lower(BTRIM(stroke::text)) IN ('1') THEN 1
		WHEN lower(BTRIM(stroke::text)) IN ('0') THEN 0
		ELSE NULL
	END::smallint AS stroke, --11
-- age: remove decimals and take out impossible values ( 0 to 116 only)
	CASE
		WHEN NULLIF(regexp_replace(BTRIM(age::text), '[^0-9]', '', 'g'), '') IS NULL THEN NULL
		WHEN (regexp_replace(BTRIM(age::text), '[^0-9]', '', 'g'))::int BETWEEN 0 AND 116
			THEN (regexp_replace(BTRIM(age::text), '[^0-9]', '', 'g'))::int
		ELSE NULL
	END AS age, -- 12
	ROUND(NULLIF(regexp_replace(avg_glucose_level::text,'[^0-9\.]','','g'),'')::numeric, 3) 
		AS avg_glucose_level, --13
	ROUND(NULLIF(regexp_replace(bmi::text,'[^0-9\.]','','g'),'')::numeric, 2)               
		AS bmi --14
 FROM public.mainstrokedata_raw
)
INSERT INTO public.mainstrokedata_clean (
  id, gender, ever_married, ever_marriedb,
  work_type, residence_type, residence_typeb,
  smoking_status, hypertension, heart_disease, stroke,
  age, avg_glucose_level, bmi
)
SELECT
  id, gender, ever_married, ever_marriedb,
  work_type, residence_type, residence_typeb,
  smoking_status, hypertension, heart_disease, stroke,
  age, avg_glucose_level, bmi
FROM cleaned;

ALTER TABLE public.mainstrokedata_clean
	ADD CONSTRAINT chk_em_bin   CHECK (ever_marriedb   IN (0,1) OR ever_marriedb   IS NULL),
	ADD CONSTRAINT chk_res_bin  CHECK (residence_typeb IN (0,1) OR residence_typeb IS NULL),
	ADD CONSTRAINT chk_flags    CHECK (
		(hypertension IN (0,1) OR hypertension IS NULL) AND
    	(heart_disease IN (0,1) OR heart_disease IS NULL) AND
    	(stroke IN (0,1) OR stroke IS NULL)
	),
	ADD CONSTRAINT chk_age_range CHECK (age BETWEEN 0 AND 116 OR age IS NULL),
  	ADD CONSTRAINT chk_nonneg     CHECK (
		(avg_glucose_level >= 0 OR avg_glucose_level IS NULL) AND
    	(bmi >= 0 OR bmi IS NULL)
	);
COMMIT;
