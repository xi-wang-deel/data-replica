-- stg_deel_engage__goals_reports

{{ 
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'goal_report_id',
    tags = ['daily', 'engage'],
    enabled = false
  ) 
}}

with final as (
    select
        -- ids
        id as goal_report_id,
        company_id,

        -- timestamps
        requested_at as report_requested_at,
        generation_started_at as report_generation_started_at,
        generated_at as report_generated_at,
        created_at as report_created_at,
        updated_at as report_updated_at,
        _fivetran_synced

    from {{ source('zavvy_public', 'goals_reports') }}
    where
        _fivetran_deleted = false
)

select *
from final
