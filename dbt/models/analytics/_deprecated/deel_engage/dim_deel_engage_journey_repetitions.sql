-- dim_deel_engage_journey_repetitions

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        journey_repetition_id,
        journey_id::varchar as journey_id,
        journey_repetition_schedule_id,
        starts_at,
        ends_at,
        created_at,
        updated_at,
        _fivetran_synced
    from {{ ref('stg_deel_engage__journey_repetitions') }}
)

select * from final
