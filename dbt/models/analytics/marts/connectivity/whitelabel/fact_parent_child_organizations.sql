-- fact_parent_child_organizations

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily']
) }}

with final as (

    select
        unique_key,
        parent_organization_id,
        child_organization_id,
        hierarchy_status,
        created_at,
        updated_at
    from {{ ref('stg_deel_public__parent_child_organizations') }}

)

select *
from final
