-- stg_outreach_prospects

{{ config(
    materialized = 'table',
    schema = 'outreach_deel',
    tags = ['daily']
) }}

select
    id as outreach_prospect_id,
    relationship_account_id,
    company as prospect_company,
    name as prospect_name,
    title as prospect_job_title,
    opted_out as has_prospect_opted_out,
    opted_out_at as prospect_opted_out_at
from {{ source('outreach', 'prospect') }}
where _fivetran_deleted = false
