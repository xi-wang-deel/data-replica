-- cih_organizations_products_infos

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'client_intelligence_hub',
    tags = ['client_intelligence_hub']
) }}


with organization_product_committed_infos as (
    select
        organization_id,
        primary_product_code,
        coalesce(sum(committed_primary_recurring_quantity), 0) as committed_quantity,
        coalesce(sum(committed_recurring_revenue_usd), 0) as committed_recurring_revenue,
        coalesce(sum(recurring_revenue_usd), 0) as actual_recurring_revenue,
        coalesce(sum(activatable_recurring_revenue_usd), 0) as activatable_recurring_revenue
    from {{ ref('int_order_form_product_realization_monthly') }}
    where
        reporting_month = date_trunc(month, current_date) - interval '1 month'
        and organization_id != 'no_organization_attributed'
        and primary_product_code != 'no_primary_product_attributed'
    group by organization_id, primary_product_code
),

base_mrr as (
    select
        organization_id,
        primary_product_code,
        'mrr' as value_type,
        committed_recurring_revenue as committed_value,
        actual_recurring_revenue as actual_value,
        activatable_recurring_revenue as activatable_value,
        iff(committed_recurring_revenue = 0 and actual_recurring_revenue > 0, actual_recurring_revenue, 0) as whitespace_value
    from organization_product_committed_infos
),

organization_product_contracts_infos as (
    select
        primary_product_code as primary_product_code,
        organization_id::int as organization_id,
        count(distinct contract_id) as actual_quantity
    from {{ ref('int_contract_revenue_monthly') }}
    where
        primary_product_code not in ('no_primary_product_attributed', 'eng')
        and reporting_month = date_trunc(month, current_date) - interval '1 month '
        and organization_id not in ('no_organization_attributed')
    group by primary_product_code, organization_id

    union all

    -- engage
    select
        primary_product_code,
        organization_id::int as organization_id,
        total_active_worker_users_count as actual_quantity
    from {{ ref('metrics_engage__bu_product_org_daily') }}
    where
        reporting_date = last_day(current_date - interval '1 month')
        and total_active_worker_users_count > 0
),

base_contracts as (
    select
        coalesce(c.organization_id, a.organization_id) as organization_id,
        coalesce(c.primary_product_code, a.primary_product_code) as primary_product_code,
        'quantity' as value_type,
        coalesce(c.committed_quantity, 0) as committed_value,
        coalesce(a.actual_quantity, 0) as actual_value,
        iff(committed_value > 0 and committed_value > actual_value, committed_value - actual_value, 0) as activatable_value,
        iff(committed_value = 0 and actual_value > 0, actual_value, 0) as whitespace_value
    from organization_product_committed_infos as c
        full join organization_product_contracts_infos as a
            on
                c.organization_id = a.organization_id
                and c.primary_product_code = a.primary_product_code
),



joined as (
    select * from base_contracts
    union all
    select * from base_mrr
)

select
    {{ dbt_utils.generate_surrogate_key(['organization_id', 'primary_product_code', 'value_type']) }} as unique_key,
    *,
    case
        when (committed_value > actual_value * 1.25) and (activatable_value > 0) then 'Activatable'
        when (actual_value > committed_value * 1.25) and (committed_value > 0) then 'Expand'
        when whitespace_value > 0 then 'Lock-in'
        when committed_value = 0 and actual_value = 0 then 'Cross-Sell'
        else 'No Action'
    end as product_action
from joined
-- backend engineers want to make sure that we don't have more than 50 products per organization because of
-- pagination considerations
qualify row_number() over (partition by organization_id, value_type order by primary_product_code) < 50
order by organization_id
