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
    title as prospect_job_title
from {{ source('outreach', 'prospect') }}
where _fivetran_deleted = false
