-- payment_notes

{{
  config(
    materialized = 'view',
    unique_key = 'note_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        note_id,

        -- IDs
        entity_id,
        user_id,

        -- Strings
        context,
        text,
        entity_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        _fivetran_synced,
        created_at

        -- Semi-structured data

        -- Other

    from {{ ref('stg_deel_admin__notes') }}
)

select *
from final
