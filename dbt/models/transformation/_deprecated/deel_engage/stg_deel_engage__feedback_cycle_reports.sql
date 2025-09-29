-- stg_deel_engage__feedback_cycle_reports

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'feedback_cycle_report_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- ids
        id as feedback_cycle_report_id,
        feedback_cycle_id,

        -- timestamps
        requested_at,
        generated_at,
        created_at,
        updated_at,
        generation_started_at,
        _fivetran_synced

    from {{ source('zavvy_public', 'feedback_cycle_reports') }}
    where
        _fivetran_deleted = false
)

select *
from final
