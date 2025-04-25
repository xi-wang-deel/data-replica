-- stg_hubspot_deel__lists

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
        listid as list_id,

        -- Strings
        lower(name) as list_name,

        -- Timestamps
        createdat as list_created_at
    from {{ source('hubspot_deel_data_share', 'lists') }}
    )

select * from final
