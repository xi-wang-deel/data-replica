-- outbound_salesforce_account_invoice.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    on_schema_change = 'sync_all_columns',
    tags = ['salesforce'],
) }}

-- Grab orgs with prepaid payment dates since the last DAG run. If full refresh, include all orgs with those values set
with invoice_attributes as (
    select *
    from {{ ref('int_invoice_attributes') }}
),

child_invoices as (
    select *
    from {{ ref('int_child_invoices') }}
    {% if is_incremental() %} --noqa
        where updated_at >= (select max(updated_at::date) from {{ this }}) --noqa
    {% endif %} --noqa
),

org_accounts as (
    select
        sf_account_id as account_id,
        organization_id::varchar as organization_id
    from {{ ref('stg_deel_public__salesforce_accounts') }}
    where sf_account_id is not null
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['ci.organization_id', 'ci.invoice_id']) }} as unique_key,
        ci.invoice_id,
        ci.organization_id,
        ia.prepaid_billing_client_contract_id,
        oa.account_id,

        -- Strings
        ia.installment_period,
        ci.description,
        ci.status,
        ci.payment_method_type,
        ia.billing_frequency,
        ia.contract_length_years,

        -- Numerics
        ia.installment_year,
        ci.amount_usd,

        -- Dates
        ci.due_date,
        ia.installment_start_date as contract_start_date,
        ia.installment_end_date as contract_end_date,

        -- Timestamps
        to_varchar(ci.paid_at, 'yyyy-MM-ddTHH:mi:ss.000000Z') as paid_at_str,
        to_varchar(ci.money_received_at, 'yyyy-MM-ddTHH:mi:ss.000000Z') as money_received_at_str,
        ci.updated_at
    from
        child_invoices as ci
        left join org_accounts as oa
            on ci.organization_id = oa.organization_id
        left join invoice_attributes as ia
            on ci.invoice_id = ia.invoice_id
    where ci.contract_type = 'prepaid_billing'
)

select * from final
