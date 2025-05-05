-- stg_hubspot_deel__forms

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
        property_hs_form_id as form_id,

        -- Strings
        lower(property_hs_name) as form_name,
        lower(property_hs_status) as form_status,

    from {{ source('hubspot_deel_data_share', 'objects_forms') }}
    where form_status is not null
)

select * from final
