-- stg_deel_engage__journey_repetitions.sql

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'journey_repetition_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- ids
        id as journey_repetition_id,
        journey_id,
        journey_repetition_schedule_id,

        -- timestamps
        starts_at,
        ends_at,
        created_at,
        updated_at,
        _fivetran_synced

    from {{ source('zavvy_public', 'journey_repetitions') }}
    where
        _fivetran_deleted = false
)

select *
from final
