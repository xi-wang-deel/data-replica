-- stg_deel_public__task_resources

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as task_resource_id,

        -- IDs
        resource_id,
        task_id,

        -- Strings
        resource_type

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'task_resources') }}
    where _fivetran_deleted = false
)

select *
from final
