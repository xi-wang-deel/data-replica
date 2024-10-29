--eor_recurrent_revenue_windows.sql
{{ config(
    materialized = 'view',
    schema = 'revenue',
    tags = ['daily']
)
}}

with eor_contracts as (
    select * from {{ ref('int_eor_contracts') }}
),

contracts as (
    select * from {{ ref('int_contracts') }}
),

terminations as (
    select * from {{ ref('int_eor_termination_flows') }}
),

final as (
/*
select all contracts that would have been considered active
as of the reporting_date
*/
    select
        date_trunc(month, current_date) as reporting_month,
        last_day(reporting_month) as reporting_month_ld,
        eor.contract_id,
        eor.management_fee_usd * eor.eor_management_commission as management_fee_revenue,
        case
            -- no charge for exclusivity
            when eor.exclusivity_end >= reporting_month then 0
            -- when the EOR starts on the last day of the previous month, then two invoices will be issued this month (1st + end of month)
            when reporting_month - interval '1 day' = eor.actual_start_date then 2 * management_fee_revenue
            -- to be conservative, assume we only charge 40% for EORs that end on the 1st of the month (historically we charge 40% of the time)
            when coalesce(eor.end_date::date, '3000-01-01') = reporting_month then 0.4 * management_fee_revenue
            -- charge for all other scenarios
            else management_fee_revenue
        end as estimate_management_fee_revenue
    from eor_contracts as eor
        left join contracts as dc
            on eor.contract_id = dc.contract_id
        left join terminations as ts
            on
                eor.eor_contract_id = ts.eor_contract_id
                and lower(ts.status) != 'cancelled'
    where
        not eor.is_internal
        and eor.is_fully_countersigned
        and coalesce(dc.deactivated_at, '3000-01-01') >= reporting_month  -- some older contracts are missing the contract_anticipated_or_realized_end_date
        -- contracts that are active started on or before this month
        -- and ends on or after this month
        -- if they start on the last day, the management fee invoice falls in the next month based on issued date
        and eor.actual_start_date < last_day(reporting_month)
        and coalesce(eor.end_date, '3000-01-01') >= reporting_month
        -- we can't be certain until the actual countersign date; otherwise it is still in the funnel
        and eor.deel_countersign_ea_at <= current_date
)

select
    *,
    {{ dbt_utils.generate_surrogate_key(['reporting_month', 'contract_id']) }} as unique_key
from final
