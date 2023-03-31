{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

select
    {{ dbt_utils.surrogate_key(['utm_source_c',
                                'utm_medium_c',
                                'utm_content_c',
                                'utm_term_c',
                                'utm_campaign_c']) }} as surrogate_campaign_id,
    {{ dbt_utils.surrogate_key(['contact_id',
                                'lead_id'
                                ]) }} as prospect_id,
    lead_id,
    contact_id,
    campaign_id,
    status,
    utm_source_c as utm_source,
    utm_medium_c as utm_medium,
    utm_content_c as utm_content,
    utm_term_c as utm_term,
    utm_campaign_c as utm_campaign,
    created_date as created_at,
    last_modified_date as last_modified_at
from {{ source('salesforce', 'campaign_member') }}
