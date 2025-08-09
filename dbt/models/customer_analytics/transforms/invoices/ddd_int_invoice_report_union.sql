-- ddd_int_invoice_report_union.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'int_ddd_invoices',
    tags = ['ddd', 'ddd_source'],
    enabled = False
    )
}}

with hourly_reports as (
    select
        'hourly_report' as item_source,
        hourly_report_id as report_id,
        hourly_report_uuid as report_public_id,
        contract_id::int::text as contract_id,
        shield_source_contract_id as shield_worker_contract_id,
        invoice_id,
        type,
        description,
        amount,
        {{ dbt_utils.generate_surrogate_key(['item_source', 'hourly_report_id']) }} as unique_key

    from {{ ref('stg_deel_public_stream__hourly_report') }}
),

service_reports as (
    select
        'service_report' as item_source,
        service_report_id as report_id,
        public_id as report_public_id,
        contract_id::int::text as contract_id,
        null as shield_worker_contract_id,
        invoice_id,
        type,
        description,
        amount,
        {{ dbt_utils.generate_surrogate_key(['item_source', 'service_report_id']) }} as unique_key

    from {{ ref('stg_deel_public_stream__servicereports') }}
),

combined as (
    select *
    from hourly_reports

    union all

    select *
    from service_reports
),

final as (
    select
        combined.unique_key,
        combined.report_id,
        combined.report_public_id,
        contracts.contract_oid as contract_id,
        contracts_shd.contract_oid as shield_worker_contract_id,
        coalesce(contracts_shd.hris_profile_id, contracts.hris_profile_id) as hris_profile_id,
        combined.invoice_id,
        combined.type,
        combined.description,
        combined.amount
    from combined
        left join {{ ref('stg_deel_public_stream__contract') }} as contracts
            on combined.contract_id = contracts.contract_id
        left join {{ ref('stg_deel_public_stream__contract') }} as contracts_shd
            on combined.shield_worker_contract_id = contracts_shd.contract_id
)

select *
from final
