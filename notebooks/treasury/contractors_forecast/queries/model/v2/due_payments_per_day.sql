with date_range AS (
    SELECT 
        DATEADD(day, SEQ4(), '2023-01-01') AS generated_date
    FROM 
        TABLE(GENERATOR(ROWCOUNT => 365  * 2))
),
load_payment_cycle AS (
    SELECT
        due_at,
        DATE_TRUNC('day', due_at) AS due_date,
        contract_id
        
    FROM transformation.deel_public.stg_deel_public__payment_cycle
    WHERE start_at >= '2023-01-01'
),
load_contracts AS (
    SELECT
        contract_id,
        contract_type,
        contract_type_group,
        contract_type_main,
        payment_cycle_scale,
        compensation_scale
        
    FROM ANALYTICS.DBT_CONTRACTS.dim_contracts 
    WHERE 1=1
        AND contract_type_group IN ('fixed', 'payg', 'milestone')
),
payment_cycle_with_contracts AS (
    SELECT
        *
    FROM load_payment_cycle
        LEFT JOIN load_contracts USING(contract_id)
    WHERE payment_cycle_scale = 'monthly'
),
due_date AS (
    SELECT
        generated_date,
        COUNT(DISTINCT CASE WHEN due_at >=  generated_date     AND due_at < DATEADD(day, 1, generated_date) THEN contract_id END) AS count_contract_due_in_day,
        COUNT(DISTINCT CASE WHEN due_at BETWEEN generated_date AND DATEADD(day, 1, generated_date) THEN contract_id END) AS count_contract_due_in_1_days,
        COUNT(DISTINCT CASE WHEN due_at BETWEEN generated_date AND DATEADD(day, 3, generated_date) THEN contract_id END) AS count_contract_due_in_3_days,
        COUNT(DISTINCT CASE WHEN due_at BETWEEN generated_date AND DATEADD(day, 7, generated_date) THEN contract_id END) AS count_contract_due_in_7_days,
        COUNT(DISTINCT CASE WHEN due_at BETWEEN generated_date AND DATEADD(day, 14, generated_date) THEN contract_id END) AS count_contract_due_in_14_days,
    FROM date_range
        LEFT JOIN payment_cycle_with_contracts ON payment_cycle_with_contracts.due_date BETWEEN date_range.generated_date AND DATEADD(day, 14, generated_date)
    GROUP BY generated_date
)
SELECT
    *
FROM due_date;