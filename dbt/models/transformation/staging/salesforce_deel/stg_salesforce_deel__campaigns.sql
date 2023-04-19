{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

select
    id as campaign_id,
    name as campaign_name,
    type as campaign_type,
    created_date as campaign_created_at
from {{ source('salesforce', 'campaign') }}
where not _fivetran_deleted
