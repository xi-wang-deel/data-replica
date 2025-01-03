-- stg_salesforce_deel__campaign_members.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        id as campaign_member_id,
        lead_id,
        contact_id,
        campaign_id,
        status,
        lower(utm_source_c) as utm_source,
        lower(utm_medium_c) as utm_medium,
        lower(utm_content_c) as utm_content,
        lower(utm_term_c) as utm_term,
        lower(utm_campaign_c) as utm_campaign,
        lower(utm_place_c) as utm_place,
        created_date as created_at,
        last_modified_date as last_modified_at,
        event_date_c as event_date
    from {{ source('salesforce', 'campaign_member') }}
    where not is_deleted and not _fivetran_deleted
)

select * from final
