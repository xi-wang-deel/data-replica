-- stg_hubspot_deel__contact_form_submissions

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
        {{ dbt_utils.generate_surrogate_key(['contact_id', 'form_id', 'timestamp']) }} as unique_key,
        contact_id as hubspot_id,
        form_id,

        -- Strings
        lower(title) as form_title,

        -- Timestamps
        timestamp as form_submitted_at
    from {{ source('hubspot_deel', 'contact_form_submission') }}
    )

select *
from final
