-- stg_hubspot_deel__form_submissions_to_contacts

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
        contact_objectid as hubspot_id,
        form_submission_objectid as form_submission_id,

    from {{ source('hubspot_deel_data_share', 'associations_form_submissions_to_contacts') }}
)

select * from final
