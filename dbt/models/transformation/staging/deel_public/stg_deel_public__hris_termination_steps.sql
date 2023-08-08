-- stg_deel_public__hris_termination_steps.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as termination_step_id,
        profile_id,
        termination_details_id,

        -- Strings
        action,

        -- Numerics

        -- Booleans
        coalesce(last_value(id) over (partition by termination_details_id order by created_at asc) = id, false) as is_current_step,
        coalesce(action = 'MOVED_TO_CONFIRMED', false) as is_final_step,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,

        -- Semi-structured data
        data

    from {{ source('deel_public', 'hris_termination_steps') }}
    where _fivetran_deleted = false
)

select *
from final
