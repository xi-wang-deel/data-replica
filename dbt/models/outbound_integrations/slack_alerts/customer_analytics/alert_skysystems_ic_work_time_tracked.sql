-- alert_skysystems_ic_work_time_tracked.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with contracts as ( -- Get Sky Systems PAYG contract ID's
    select contract_id
    from {{ ref('dim_worker_contracts_source') }}
    where
        organization_id = '8d4c177a-29f8-40da-ad3a-bbb5d9cce978'
        and contract_category = 'independent_contractor'
        and contract_type in ('pay_as_you_go_time_based')
),

work_line_items as ( -- Get IC_WORK invoice line items
    select *
    from {{ ref('fact_invoice_line_items_source') }}
    where
        contract_id in (select * from contracts)
        and type in ('IC_WORK')
),

ic_work_sum as ( -- Sum IC_WORK line items per invoice_id
    select
        invoice_id,
        contract_id,
        sum(total_usd) as total_usd_paid_for_ic_work
    from work_line_items
    group by all
),

hours_worked as ( -- sum hours worked per day, contract_oid
    select
        date_trunc(day, tt.shift_start_at) as recorded_at,
        wli.invoice_id,
        tt.contract_oid as contract_id,
        sum(tt.shift_worked_hours) as hours_worked
    from {{ ref('int_deel_time_tracking_new') }} as tt
        left join {{ ref('stg_deel_time_tracking__shifts') }} as s
            on tt.shift_id = s.shift_id
        left join work_line_items as wli
            on s.hourly_report_id = wli.report_id
    where
        tt.contract_oid in (select * from contracts)
        and date_trunc(day, tt.shift_start_at) is not null
    group by all
),

final as (
    -- Join all together to get Hours Worked and IC_Work Amount invoiced for Child invoices with IC_WORK line items
    select
        i.invoice_id,
        i.contract_id,
        dwc.deel_people_id,
        ws.preferred_first_name || ' ' || ws.preferred_last_name as full_name,
        ws.personal_email,
        ws.worker_status,
        ws.group_name,
        le.legal_entity_name,
        i.type as invoice_type,
        i.status as invoice_status,
        i.issued_date,
        i.paid_date,
        h.recorded_at,
        h.hours_worked,
        dwc.compensation_rate,
        dwc.compensation_currency,
        iws.total_usd_paid_for_ic_work
    from customer_analytics_reporting.ddd_invoices.dim_work_invoices_source as i
        inner join hours_worked as h
            on i.invoice_id = h.invoice_id
        left join ic_work_sum as iws
            on i.invoice_id = iws.invoice_id
        left join customer_analytics_reporting.ddd_people.dim_worker_contracts_source as dwc
            on i.contract_id = dwc.contract_id
        left join customer_analytics_reporting.ddd_people.dim_workers_source as ws
            on dwc.deel_people_id = ws.deel_people_id
        left join customer_analytics_reporting.ddd_people.dim_customer_legal_entities_source as le
            on ws.client_legal_entity_id = le.legal_entity_id
    where i.status = 'paid'
)

select *
from final
