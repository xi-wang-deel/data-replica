-- stg_outreach_templates.sql

{{ config(
    materialized = 'table',
    schema = 'dbt_emails',
    tags = ['daily', 'emails']
) }}

select
    tl.id as template_id,
    tl.type,
    tl.created_at,
    tl.name

from {{ source('outreach', 'template') }} as tl
