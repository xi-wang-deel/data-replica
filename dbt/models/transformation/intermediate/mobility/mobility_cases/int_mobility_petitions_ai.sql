-- int_mobility_petitions_ai

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    tags = ['hourly']
  )
}}

with petition_ai as (
    select
        petition_ai_id,
        case_id,
        status as petition_status,
        name as petition_name,
        created_at as petition_created_at,
        updated_at as petition_updated_at
    from {{ ref('stg_deel_mobility__petition_ai') }}
    where
        status = 'COMPLETED'
        and deleted_at is null
),

final as (

    select
        petition_ai_id,
        case_id,
        petition_status,
        petition_name,
        petition_created_at,
        petition_updated_at
    from petition_ai
)

select * from final
