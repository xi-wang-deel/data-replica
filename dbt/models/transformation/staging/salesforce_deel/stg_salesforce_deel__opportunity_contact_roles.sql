{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

select
    opportunity_id,
    contact_id,
    role,
    is_primary,
    created_date as created_at,
    last_modified_date as last_modified_at

from -- raw.salesforce.opportunity_contact_role
    {{ source('salesforce', 'opportunity_contact_role') }}

where is_deleted = false
