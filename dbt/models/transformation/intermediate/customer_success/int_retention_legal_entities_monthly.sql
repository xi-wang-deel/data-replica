-- int_retention_legal_entities_monthly

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily']
  )
}}

with payroll_cycles as ( -- Gets start and end date for each GP, USP and PEO cycle
    select
        payroll_event_id,
        iff(has_embedded_payroll_enabled, 'usp', lower(experience_type)) as primary_product_code,
        payroll_legal_entity_id,
        payroll_organization_id as organization_id,
        cycle_start_date,
        cycle_end_date
    from {{ ref('int_payroll_events') }} as pe
    where
        payroll_event_type = 'REGULAR'
        and experience_type in ('GP', 'PEO')
),

entity_monthly as ( 
    -- Apllies cycles to daily spine to account for inter-months cycles and
    -- aggregates to monthly level with first and last date of an active cycle in the month
    select  
        id.first_day_of_month as reporting_month,
        pc.payroll_legal_entity_id,
        pc.organization_id,
        pc.primary_product_code,
        min(reporting_month) as first_active_cycle_date_in_month,
        max(reporting_month) as last_active_cycle_date_in_month
    from payroll_cycles as pc
        left join {{ ref('int_date') }} as id
            on id.date between pc.cycle_start_date and pc.cycle_end_date
    group by 1, 2, 3, 4
),

spine_enriched as (
    select
        reporting_month,
        organization_id,
        payroll_legal_entity_id,
        primary_product_code,
        first_active_cycle_date_in_month,
        last_active_cycle_date_in_month,
        lag(reporting_month) over (partition by payroll_legal_entity_id, organization_id, primary_product_code order by reporting_month) as previous_cycle_month,
        lead(reporting_month) over (partition by payroll_legal_entity_id, organization_id, primary_product_code order by reporting_month) as next_cycle_month
    from entity_monthly
    where reporting_month <= date_trunc('month', current_date)
),

legal_entities_classified as (
    select
        *,
        datediff('month', previous_cycle_month, reporting_month) as months_since_last_cycle,
        datediff('month', reporting_month, next_cycle_month) as months_to_next_cycle,
         case
            when first_active_cycle_date_in_month is not null and previous_cycle_month is null
                then 'new'
            when last_active_cycle_date_in_month is null and months_since_last_cycle < 3 and months_to_next_cycle < 3
                then 'retained'
            when last_active_cycle_date_in_month is null
                then 'churned'
            when (months_to_next_cycle is null or months_to_next_cycle >= 3) and reporting_month <= date_trunc('month', current_date)
                then 'churn'
            when first_active_cycle_date_in_month is not null and months_since_last_cycle >= 3
                then 'return'
            when first_active_cycle_date_in_month is not null
                then 'retained'
        end as entity_retention_status
    from spine_enriched
),

legal_entities_business_unit_enriched as (
    select
        lec.*,
        ssbu.business_unit
    from legal_entities_classified as lec
        left join {{ ref('stg_seeds_business_units') }} as ssbu
            on ssbu.primary_product_code = lec.primary_product_code
),

final as (
    select
        -- pk
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'payroll_legal_entity_id', 'primary_product_code']) }} as unique_key,
        -- date
        reporting_month,
        first_active_cycle_date_in_month,
        last_active_cycle_date_in_month,
        iff(entity_retention_status = 'new', first_active_cycle_date_in_month, null) as new_date,
        iff(entity_retention_status = 'churn', last_active_cycle_date_in_month, null) as churn_date,
        iff(entity_retention_status = 'return', first_active_cycle_date_in_month, null) as return_date,
        -- ids
        payroll_legal_entity_id,
        organization_id,
        -- string
        primary_product_code,
        business_unit,
        entity_retention_status,
        -- booleans
        entity_retention_status in ('retained', 'churn') as is_retained_start_of_month,
        entity_retention_status in ('new', 'retained', 'return') as is_retained_end_of_month
    from legal_entities_business_unit_enriched
)

select *
from final