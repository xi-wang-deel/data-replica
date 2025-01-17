-- stg_hubspot_deel__contact_list_members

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
        {{ dbt_utils.generate_surrogate_key(['contact_id', 'contact_list_id']) }} as unique_key,
        contact_id as hubspot_id,
        contact_list_id,

        -- Timestamps
        added_at as contact_added_at
    from {{ source('hubspot_deel', 'contact_list_member') }}
    where _fivetran_deleted = false
    )

select *
from final
