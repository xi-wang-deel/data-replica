-- stg_salesforce_deel__campaigns.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        id as campaign_id,
        name as campaign_name,
        type as campaign_type,
        created_date as campaign_created_at
    from {{ source('salesforce', 'campaign') }}
    where not is_deleted and not _fivetran_deleted
)

select * from final
