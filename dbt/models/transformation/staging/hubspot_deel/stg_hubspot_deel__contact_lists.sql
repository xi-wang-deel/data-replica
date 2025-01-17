-- stg_hubspot_deel__contact_lists

{{
  config(
    materialized = 'view',
    schema = 'hubspot_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        -- IDs
        id as contact_list_id,

        -- Strings
        lower(name) as contact_list_name,

        -- Timestamps
        created_at as contact_list_created_at
    from {{ source('hubspot_deel', 'contact_list') }}
    where _fivetran_deleted = false
    )

select *
from final
