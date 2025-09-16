-- fact_admin_tags.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "platform",
    tags = ["hourly", "product", "tags"]
) }}

select
    pat.unique_key,
    pat.id,
    pat.tag_id,
    pat.creator_id,
    pat.profile_id,
    pat.contract_id,
    pat.organization_id,

    dor.legal_company_name_clean as organization_name,
    pat.tag_name,
    pat.tag_description,
    'https://admin.deel.network/organizations/' || pat.organization_id as organization_admin_link,

    --identify paygroup organizations
    pat.tag_id in ({{ paygroup_tag_ids() }}) as is_pay_group,

    pat.tag_created_at,
    pat.tag_assigned_at
from {{ ref('product_admin_tags') }} as pat
-- We are joining the dim_organization model as there is a tag for which we want get the company name,
-- but in Looker the dim_organization view is filtered to contain only orgs with at least one contract,
-- and the tag which Dan wants to use in this model contains only orgs with no contracts, so this was not
-- possible to be done in Looker, so we had to do it on dbt level. For reference ticket - DR-9528
    left join {{ ref('dim_organization') }} as dor
        on pat.organization_id = dor.organization_id
