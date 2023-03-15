{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

select
    id as account_id,
    name as account_name,
    deel_company_id_c as organization_id,
    created_date as account_created_at

from {{ source('salesforce', 'account') }}
