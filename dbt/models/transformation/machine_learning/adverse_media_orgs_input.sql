-- adverse_media_orgs_input.sql

{{ config(
    materialized = 'table',
    schema = 'machine_learning',
    tags = ['weekly']
) }}

select
    organization_id,
    coalesce(account_name, name) as name,
    sum_mrr
from
    {{ ref('dim_organization') }}
where
    sum_mrr > 0
order by organization_id asc
