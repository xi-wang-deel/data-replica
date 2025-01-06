-- insights_global_monthly_worker_spend_report.sql
with spend_by_contract_line_item as ( -- Aggregating line item spend to contract / month / line item grain
    select
        date_trunc(month, inv.issued_date) as invoice_issued_month,
        rep.contract_id,
        rep.type as line_item_type,
        sum(rep.total_usd) as total_usd
    from customer_analytics_reporting.ddd_invoices.fact_invoice_line_items_source as rep
        left join customer_analytics_reporting.ddd_invoices.dim_work_invoices_source as inv
            on rep.invoice_id = inv.invoice_id
    where
        rep.invoice_id in (select invoice_id from customer_analytics_reporting.ddd_invoices.dim_work_invoices_source where organization_id = '1a2b43ce-44a1-40fc-9de0-f2620ad52e4c')
        and rep.invoice_status in ('paid', 'processing')
    group by all
),

base_gp_data AS (
    SELECT
        contract_id,
        date_trunc(month, cycle_start_date) as reporting_month,

        sum(net_pay_usd) as net_pay_usd,
        sum(employer_contribution_usd) as employer_contribution_usd,
        sum(employer_other_liabilities_usd) as employer_other_liabilities_usd
    FROM customer_analytics_reporting.ddd_payroll.fact_worker_payslips_source
    WHERE organization_id = '1a2b43ce-44a1-40fc-9de0-f2620ad52e4c'
    group by all
),

gp_line_item_totals AS (
    SELECT
        contract_id,
        reporting_month,
        'GP_NET_PAY' as line_item_type,
        net_pay_usd as total_usd
    FROM base_gp_data

    UNION ALL

    SELECT
        contract_id,
        reporting_month,
        'GP_EMPLOYER_CONTRIBUTION' as line_item_type,
        employer_contribution_usd as total_usd
    FROM base_gp_data

    UNION ALL

    SELECT
        contract_id,
        reporting_month,
        'GP_EMPLOYER_OTHER_LIABILITIES' as line_item_type,
        employer_other_liabilities_usd as total_usd
    FROM base_gp_data
),

final as (
    select
        monthly.month::date as reporting_month,
        monthly.contract_id,
        coalesce(line_item_spend.line_item_type, gplit.line_item_type) as line_item_type,
        workers.full_name,
        dc.name as contract_country,
        workers.group_name,
        workers.contract_category,
        workers.worker_status,
        workers.start_date,
        workers.end_date::date as end_date,
        workers.job_title,
        workers.compensation_rate,
        workers.compensation_currency,


        coalesce(line_item_spend.total_usd, gplit.total_usd) as total_usd

    from customer_analytics_reporting.ddd_people.fact_worker_contracts_monthly_source as monthly
        left join customer_analytics_reporting.ddd_people.dim_workers_source as workers
            on monthly.contract_id = workers.contract_id
        left join spend_by_contract_line_item as line_item_spend
            on
                monthly.contract_id = line_item_spend.contract_id
                and monthly.month = line_item_spend.invoice_issued_month
        left join gp_line_item_totals as gplit
            on
                monthly.contract_id = gplit.contract_id
                and monthly.month::date = gplit.reporting_month::date
        left join analytics.utils.dim_country as dc
            on workers.contract_country_code = dc.alpha_2
    where
        monthly.organization_id = '1a2b43ce-44a1-40fc-9de0-f2620ad52e4c' -- Org UUID for Insight Global
        and workers.contract_id is not null
)

select *
from final
where
    line_item_type is not null
    and reporting_month = date_trunc(month, current_date) - interval '1 month'
order by contract_id, reporting_month desc
;
