-- stg_hubspot_deel__list_memberships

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
        {{ dbt_utils.generate_surrogate_key(['objectid', 'listid']) }} as unique_key,
        objectid as hubspot_id,
        listid as list_id,

        -- Timestamps
        updatedat as added_at
    from {{ source('hubspot_deel_data_share', 'list_memberships') }}
    )

select *
from final
