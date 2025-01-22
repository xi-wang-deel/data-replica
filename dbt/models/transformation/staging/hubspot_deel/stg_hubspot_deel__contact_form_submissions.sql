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
        case
            when form_title like '%download%' then 'download'
            when form_title like '%demo%' then 'demo'
            when form_title like 'partner: direct-referral%' then 'partner direct referral'
            when form_title like '%partner%form%' then 'partner'
            when form_title like '%immigration%' then 'immigration'
            when form_title like 'universal webinar form%' then 'webinar'
        end as form_event_category,
        case
            when form_event_category = 'download' then 'content_downloaded'
            when form_event_category in ('demo', 'partner direct referral', 'partner', 'immigration') then 'form_submitted'
            when form_event_category = 'webinar' then 'event_registered'
        end as form_event_action,

        -- Timestamps
        timestamp as form_submitted_at
    from {{ source('hubspot_deel', 'contact_form_submission') }}
    )

select *
from final
