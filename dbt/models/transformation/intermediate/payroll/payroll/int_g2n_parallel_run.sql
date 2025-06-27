-- int_g2n_parallel_run.sql

{{
  config(
    materialized = 'table',
    unique_key = 'comparison_run_id',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with comparison_run as (
    select *
    from {{ ref('stg_deel_payroll_g2n__comparison_run') }}
),

comparison_data_source as (
    select *
    from {{ ref('stg_deel_payroll_g2n__comparison_data_source') }}
    where comparison_type = 'ICP_G2N'
),

comparison_variance as (
    select
        comparison_run_id,
        created_at as comparison_run_completed_at
    from {{ ref('stg_deel_payroll_g2n__comparison_variance') }}
    qualify row_number() over (partition by comparison_run_id order by created_at desc) = 1
),


final as (
    select

        -- IDs
        cr.comparison_run_id,
        cr.comparison_id,
        cr.legal_entity_id,
        cds.payroll_event_id,
        cr.created_by_user_id,

        -- Strings  
        cr.errors,

        -- Numerics
        cr.threshold_value,

        -- Booleans
        cr.is_finished as is_comparison_run_finished,
        cr.is_successful as is_comparison_run_successful,

        -- Timestamps
        cds.created_at as icp_g2n_uploaded_at,
        cv.comparison_run_completed_at

    from comparison_run as cr
        left join comparison_data_source as cds
            on cr.comparison_data_source_one_id = cds.comparison_data_source_id
        left join comparison_variance as cv
            on cr.comparison_run_id = cv.comparison_run_id
)

select *
from final
