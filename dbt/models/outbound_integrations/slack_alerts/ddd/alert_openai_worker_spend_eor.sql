-- alert_openai_worker_spend_eor.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with child_invoices as (
    select *
    from {{ source('ddd_invoices', 'dim_work_invoices_source') }}
    where
        organization_id = '47cb961a-e5e3-4f04-a2e7-b7e0792c97e5'
        and issued_date between
        dateadd(month, -1, date_trunc('month', current_date()))
        and dateadd(day, -1, date_trunc('month', current_date()))
        and status in ('paid', 'processing')
),

contracts as (
    select
        contracts.deel_people_id,
        contracts.contract_id,
        workers.preferred_full_name,
        workers.worker_status,
        contracts.group_name,
        contracts.contract_country_code
    from {{ source('ddd_people', 'dim_worker_contracts_source') }} as contracts
        left join {{ source('ddd_people', 'dim_workers_source') }} as workers
            on contracts.deel_people_id = workers.deel_people_id
    where
        contracts.organization_id = '47cb961a-e5e3-4f04-a2e7-b7e0792c97e5'
        and contracts.contract_category = 'eor'
        and workers.start_date is not null
),

final as (
    select
        c.preferred_full_name,
        c.group_name,
        c.worker_status,
        c.contract_country_code,
        sum(iff(li.type in ('EOR_MANAGEMENT_FEE'), li.total_usd, 0)) as deel_mgmt_fees,
        sum(iff(li.type in ('BACKGROUND_CHECK_FEE'), li.total_usd, 0)) as background_check_fees,
        sum(iff(li.type in ('EOR_WORK'), li.total_usd, 0)) as eor_work_usd,
        sum(iff(li.type not in ('EOR_WORK', 'EOR_MANAGEMENT_FEE', 'BACKGROUND_CHECK_FEE'), li.total_usd, 0)) as other_spend_usd,
        sum(li.total_usd) as total_usd
    from {{ source('ddd_invoices', 'fact_invoice_line_items_source') }} as li
        inner join child_invoices as cinv
            on li.invoice_id = cinv.invoice_id
        inner join contracts as c
            on coalesce(li.contract_id, cinv.contract_id) = c.contract_id
    group by all
)

select *
from final
