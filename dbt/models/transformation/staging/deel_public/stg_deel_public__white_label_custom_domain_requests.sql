-- stg_deel_public__white_label_custom_domain_requests

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        -- IDs
        id::varchar as custom_domain_request_id,
        organization_id::varchar as organization_id,
        requested_by_profile_id::varchar as requested_by_profile_id,
        null::varchar as jira_ticket_id,

        -- Strings
        custom_domain as custom_domain_url,
        lower(status) as custom_domain_status,

        -- Booleans

        -- Timestamps
        created_at::timestamp_tz as custom_domain_request_created_at,
        updated_at::timestamp_tz as custom_domain_request_updated_at

    from {{ source('deel_public_stream', 'white_label_custom_domain_requests') }}
    where
        "_meta/op" != 'd'
        and {{ filter_out_test_org_id('organization_id') }}

)

select *
from final
