-- stg_outreach_templates.sql

{{ config(
    materialized = 'table',
    schema = 'outreach_deel',
    tags = ['daily']
) }}

select
    tl.id as template_id,
    tl.type,
    tl.created_at,
    tl.name

from {{ source('outreach', 'template') }} as tl
