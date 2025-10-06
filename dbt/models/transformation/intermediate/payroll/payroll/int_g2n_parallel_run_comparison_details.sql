-- int_g2n_parallel_run_comparison_details.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with comparison_run as (
    select *
    from {{ ref('int_g2n_parallel_run') }}
),

comparison_variance as (
    select *
    from {{ ref('stg_deel_payroll_g2n__comparison_variance') }}
),

comparison_rule as (
    select *
    from {{ ref('stg_deel_payroll_g2n__comparison_rule') }}
),

final as (
    select

    -- IDs
        {{ dbt_utils.generate_surrogate_key(['cr.comparison_run_id','crl.comparison_rule_id','cv.comparison_variance_id']) }} as unique_key,
        cr.comparison_run_id,
        crl.comparison_rule_id,
        cv.comparison_variance_id,

        -- Strings
        crl.source_field,
        crl.target_field,
        crl.is_matcher,
        cv.variance_status,

        -- Numerics
        cv.source_value,
        cv.target_value,
        cv.difference_absolute,

        -- Booleans

        -- Timestamps
        cv.created_at as variance_created_at

    from comparison_run as cr
        left join comparison_rule as crl
            on cr.comparison_id = crl.comparison_id
        left join comparison_variance as cv
            on crl.comparison_rule_id = cv.comparison_rule_id and cr.comparison_run_id = cv.comparison_run_id

)

select *
from final
