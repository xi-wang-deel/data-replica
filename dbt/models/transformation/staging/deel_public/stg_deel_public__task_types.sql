-- stg_deel_public__task_types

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
        id as task_type_id,

        -- IDs

        -- Strings
        context as task_type_context,
        category as task_type_category,
        display_name as task_type_display_name,
        name as task_type_name,

        -- Numerics

        -- Booleans
        is_organization_admin,
        resolvable as is_resolvable,
        use_internal_notifications,
        dismissible as is_dismissable

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'task_types') }}
    where _fivetran_deleted = false
)

select *
from final
