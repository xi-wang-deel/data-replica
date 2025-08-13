-- rpt_client_payment_prefunding_limit_forecast_pivoted

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['daily']
  )
}}

with unpivot_sum as (
    select
        org_id,
        forecasted_month,
        company_name,
        admin_dash_link,
        iff(product ilike '%milestones%', split_part(product, '_', 3), split_part(product, '_', 2)) as product,
        amount_usd
    from {{ ref('rpt_client_payment_prefunding_limit_forecast')}}
    unpivot (
        amount_usd for product in (sum_ic_gross_pay_next_month_predict_usd,
                                    sum_eor_gross_pay_next_month_predict_usd,
                                    sum_gp_gross_pay_next_month_predict_usd,
                                    sum_peo_gross_pay_next_month_predict_usd,
                                    sum_ic_milestones_gross_pay_next_month_predict_usd)
    )
),

unpivot_count as (
    select
        org_id,
        forecasted_month,
        company_name,
        admin_dash_link,
        iff(product ilike '%milestones%', split_part(product, '_', 4), split_part(product, '_', 3)) as product,
        contract_count
    from {{ ref('rpt_client_payment_prefunding_limit_forecast')}}
    unpivot (
        contract_count for product in (count_payable_ic_contracts,
                                    count_payable_eor_contracts,
                                    count_payable_gp_contracts,
                                    count_payable_peo_contracts,
                                    count_payable_ic_milestones_contracts)
        )
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['s.org_id', 's.forecasted_month', 's.product']) }} as unique_key,
        s.org_id,
        s.forecasted_month,
        s.company_name,
        s.admin_dash_link,
        s.product,
        s.amount_usd::numeric(38, 2) as amount_usd,
        c.contract_count::numeric(38, 0) as contract_count
    from unpivot_sum as s
        left join unpivot_count as c using (org_id, forecasted_month, product)
)

select *
from final
