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
        iff(contact_list_name = 'lead buy list uploaded', 'leadbuy', null) as contact_list_event_category,
        -- These two lists are newly created and have not been backfilled yet; currently, they contain no data.
        case
            when contact_list_name = 'lead buy list uploaded' then 'list_uploaded'
            when contact_list_name = 'content syndication engaged' then 'content_syndication_engaged'
        end as contact_list_event_action,

        -- Timestamps
        created_at as contact_list_created_at
    from {{ source('hubspot_deel', 'contact_list') }}
    where _fivetran_deleted = false
    )

select *
from final
