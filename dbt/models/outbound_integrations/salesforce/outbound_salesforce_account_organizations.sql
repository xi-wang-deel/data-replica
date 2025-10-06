-- outbound_salesforce_account_organizations.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'account_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    on_schema_change = 'sync_all_columns',
    tags = ['salesforce']
) }}

with admin_org_accounts as (
    select
        sf_account_id as account_id,
        organization_id::varchar as organization_id
    from {{ ref('stg_deel_public__salesforce_accounts') }}
    where sf_account_id is not null
),

salesforce_org_accounts as (
    select
        account_id,
        organization_id::varchar as organization_id
    from {{ ref('stg_salesforce_deel__accounts') }}
),

final as (
    select
        aoa.account_id,
        aoa.organization_id,
        old_account.account_id as old_account_id,
        current_timestamp as updated_at
    from
        admin_org_accounts as aoa
        left join salesforce_org_accounts as soa
            on aoa.account_id = soa.account_id
        left join salesforce_org_accounts as old_account
            on aoa.organization_id = old_account.organization_id
    where
        soa.organization_id is null
        or aoa.organization_id != soa.organization_id
)

select * from final
