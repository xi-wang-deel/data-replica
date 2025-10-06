-- alert_new_contracts_through_deel_talent.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with final as (
    select
        contract_oid,
        contract_type_group,
        organization_id,
        company_name,
        status,
        created_at::date as created_at_date,
        activated_at::date as activated_at_date,
        start_date::date as start_date
    from {{ ref('dim_contracts') }}
    where
        organization_id != '34305'
        and contract_type_group != 'hris'
        and (not is_likely_fake_contract or is_likely_fake_contract is null)
        and activated_at::date = current_date - 1
        and is_contract_created_via_deel_talent
        and (is_deel_internal_worker is null or not is_deel_internal_worker)
        and company_name is not null
)

select *
from final
