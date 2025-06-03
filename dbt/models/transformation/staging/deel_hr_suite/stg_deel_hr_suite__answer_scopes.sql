-- stg_deel_hr_suite__answer_scopes

{{
  config(
    materialized = 'view',
    schema = 'deel_hr_suite',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as answer_scope_id,

        -- IDs
        answer_id,
        scopeable_id,


        -- Strings
        scopeable_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'answer_scopes') }}
    where _fivetran_deleted = false
)

select *
from final
