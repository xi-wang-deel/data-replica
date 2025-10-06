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
        
    FROM analytics.dbt_contracts.dim_contracts 
    WHERE 1=1
        AND contract_type_group IN ('fixed', 'payg', 'milestone')
),
load_pay_in AS (
    SELECT
        contract_id,
        profile_id,
        transaction_type,
        previous_payout_financial_account,
        created_at
        
    FROM sand_antoninj_transformation.public.test_table
    WHERE created_at >= '2023-01-01'
),
payment_cycle_with_contracts_and_pay_in AS (
    SELECT
        *,
        ABS(DATEDIFF('m', due_at, load_pay_in.created_at)) AS diff_due_date_and_pay_in,
        ROW_NUMBER() OVER (PARTITION BY contract_id ORDER BY diff_due_date_and_pay_in) AS row_number_closest_pay_in
        
    FROM load_payment_cycle
        LEFT JOIN load_contracts USING(contract_id)
        LEFT JOIN load_pay_in USING(contract_id)
),
payment_cycle_with_contracts_and_closest_pay_in AS (
    SELECT
        *
    FROM payment_cycle_with_contracts_and_pay_in
    WHERE row_number_closest_pay_in = 1
),
final AS (
    SELECT
        generated_date,
        payment_cycle_with_contracts_and_closest_pay_in.payment_cycle_scale,
        payment_cycle_with_contracts_and_closest_pay_in.previous_payout_financial_account,
        payment_cycle_with_contracts_and_closest_pay_in.contract_type_group, -- v1
        COUNT(DISTINCT CASE WHEN due_at >=  generated_date     AND due_at < DATEADD(day, 1, generated_date) THEN contract_id END) AS count_contract_due_in_day,
        COUNT(DISTINCT 3CASE WHEN due_at BETWEEN generated_date AND DATEADD(day, 1, generated_date) THEN contract_id END) AS count_contract_due_in_1_days,
        COUNT(DISTINCT CASE WHEN due_at BETWEEN generated_date AND DATEADD(day, 3, generated_date) THEN contract_id END) AS count_contract_due_in_3_days,
        COUNT(DISTINCT CASE WHEN due_at BETWEEN generated_date AND DATEADD(day, 7, generated_date) THEN contract_id END) AS count_contract_due_in_7_days,
        COUNT(DISTINCT CASE WHEN due_at BETWEEN generated_date AND DATEADD(day, 14, generated_date) THEN contract_id END) AS count_contract_due_in_14_days,
    FROM date_range
        LEFT JOIN payment_cycle_with_contracts_and_closest_pay_in ON payment_cycle_with_contracts_and_closest_pay_in.due_date BETWEEN date_range.generated_date AND DATEADD(day, 14, generated_date)
    GROUP BY generated_date, 
                payment_cycle_with_contracts_and_closest_pay_in.payment_cycle_scale, 
                payment_cycle_with_contracts_and_closest_pay_in.previous_payout_financial_account,
                payment_cycle_with_contracts_and_closest_pay_in.contract_type_group
)
SELECT
    *
FROM final;with date_range AS (
    SELECT 
        DATEADD(day, SEQ4(), '2023-01-01') AS generated_date
    FROM 
        TABLE(GENERATOR(ROWCOUNT => 365  * 2))
),
load_payment_cycle AS (
    SELECT
        due_at,
        DATE_TRUNC('day', due_at) AS due_date,
        contract_id,
        payment_cycle_id
        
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
        
    FROM analytics.dbt_contracts.dim_contracts 
    WHERE 1=1
        AND contract_type_group IN ('fixed', 'payg', 'milestone')
),
load_pay_in AS (
    SELECT
        contract_id,
        profile_id,
        transaction_type,
        previous_payout_financial_account,
        created_at
        
    FROM sand_antoninj_transformation.public.test_table
    WHERE created_at >= '2023-01-01'
),
payment_cycle_with_contracts_and_pay_in AS (
    SELECT
        *,
        ABS(DATEDIFF('m', due_at, load_pay_in.created_at)) AS diff_due_date_and_pay_in,
        ROW_NUMBER() OVER (PARTITION BY contract_id, due_date ORDER BY diff_due_date_and_pay_in) AS row_number_closest_pay_in
        
    FROM load_payment_cycle
        LEFT JOIN load_contracts USING(contract_id)
        LEFT JOIN load_pay_in USING(contract_id)
)
-- SELECT
-- * FROM payment_cycle_with_contracts_and_pay_in
-- WHERE contract_id = 322085
-- AND row_number_closest_pay_in = 1
-- LIMIT 100;

,
payment_cycle_with_contracts_and_closest_pay_in AS (
    SELECT
        *
    FROM payment_cycle_with_contracts_and_pay_in
    WHERE row_number_closest_pay_in = 1
),
final AS (
    SELECT
        generated_date,
        payment_cycle_with_contracts_and_closest_pay_in.payment_cycle_scale,
        payment_cycle_with_contracts_and_closest_pay_in.previous_payout_financial_account,
        payment_cycle_with_contracts_and_closest_pay_in.contract_type_group, -- v1
        
        COUNT(DISTINCT CASE WHEN due_at BETWEEN generated_date AND DATEADD(day, 1, generated_date) THEN contract_id END) AS count_contract_due_in_1_days,
        COUNT(DISTINCT CASE WHEN due_at BETWEEN generated_date AND DATEADD(day, 3, generated_date) THEN contract_id END) AS count_contract_due_in_3_days,
        COUNT(DISTINCT CASE WHEN due_at BETWEEN generated_date AND DATEADD(day, 7, generated_date) THEN contract_id END) AS count_contract_due_in_7_days,
        COUNT(DISTINCT CASE WHEN due_at BETWEEN generated_date AND DATEADD(day, 14, generated_date) THEN contract_id END) AS count_contract_due_in_14_days,
    FROM date_range
        LEFT JOIN payment_cycle_with_contracts_and_closest_pay_in ON payment_cycle_with_contracts_and_closest_pay_in.due_date BETWEEN date_range.generated_date AND DATEADD(day, 14, generated_date)
    GROUP BY generated_date, 
                payment_cycle_with_contracts_and_closest_pay_in.payment_cycle_scale, 
                payment_cycle_with_contracts_and_closest_pay_in.previous_payout_financial_account,
                payment_cycle_with_contracts_and_closest_pay_in.contract_type_group
)
SELECT
    *
FROM final;