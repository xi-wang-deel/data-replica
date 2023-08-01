-- fact_background_checks.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly', 'product']
) }}

with final as (
    select
        bc.background_check_id,
        fc.contract_id,
        fc.created_at as contract_created_at,
        case when round(datediff(sec,fc.created_at,bc.created_at) / 60,2) < 43200 then 'below 30 days' else 'above 30 days' end as time_since_contract_creation,
        bc.contract_oid,
        bc.applicant_id,
        bc.background_check_account_id,
        bc.organization_id,
        bc.status,
        bc.application_url,
        bc.created_at,
        bc.updated_at
    from
        {{ ref('stg_deel_public__background_checks') }} as bc
        left join {{ ref('fact_contracts') }} as fc
            on fc.contract_oid = bc.contract_oid
)

select *
from final
