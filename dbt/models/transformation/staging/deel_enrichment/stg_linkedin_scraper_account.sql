-- stg_linkedin_scraper_account.sql

{{ config(
   materialized = 'table',
   schema = 'api',
   tags = ['hourly']
) }}

with final as (
    select
        id as profile_id,
        type as salesforce_object_type,
        name as account_name,
        organization_id,
        external_id as salesforce_object_id,
        status,
        linkedin_url,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at
    from {{ source('deel_enrichment_stream','enrichment_profiles') }}
    where "_meta/op" != 'd'
    qualify 1 = row_number() over (partition by salesforce_object_id order by created_at desc)
)

select *
from final
