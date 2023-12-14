-- gross_to_net_payroll_report_items.sql

{{
  config(
    materialized = 'table',
    unique_key = 'g2n_report_item_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with g2n_item as (
    select *
    from {{ ref('stg_deel_public__g2n_report_items') }}
),

agg_metrics as (
    select
        g2n_report_id,
        case
            when count(deleted_at) > 0 then count(g2n_report_item_id) / count(deleted_at)
            else 1
        end as count_g2n_versions
    from g2n_item
    group by 1
),

final as (
    select
        -- IDs
        g2n_item.g2n_report_item_id,
        g2n_item.g2n_report_id,
        g2n_item.contract_id,
        g2n_item.contract_oid,

        -- Strings
        g2n_item.base_salary,
        g2n_item.net_salary,
        g2n_item.employee_name,
        g2n_item.employer_contribution,
        g2n_item.employer_cost,
        g2n_item.gross_pay,
        g2n_item.net_pay,
        g2n_item.paid_through_deel,
        g2n_item.not_paid_through_deel,
        g2n_item.total_severance_pay,
        g2n_item.eor_ops_current_paycycle_base_salary,
        g2n_item.eor_ops_severance_payout,
        g2n_item.eor_ops_net_salary,
        g2n_item.eor_ops_vacation_accrual_payout,

        -- Numerics
        round(agg_metrics.count_g2n_versions, 2) as count_g2n_versions,

        -- Booleans
        g2n_item.deleted_at is null as is_last_version,

        -- Dates
        -- Timestamps
        g2n_item.created_at,
        g2n_item.updated_at,
        g2n_item.deleted_at

    from g2n_item
        left join agg_metrics
            on g2n_item.g2n_report_id = agg_metrics.g2n_report_id
)

select *
from final
