-- int_organization_product_usage_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core', 'product_features']
  )
}}

with daily_organization_spine as ( -- import date / organization_id values for date spine
    select
        date::date as date,
        organization_id
    from {{ ref('int_organization_spine_daily') }}
    where organization_id != 'no_organization_attributed'
    group by all
),

contracts_active as ( -- Retrieve active contracts by type by day by org
    select
        ac.date,
        ac.organization_id::string as organization_id,
        count_if(ac.contract_type_main = 'gp') as gp_contracts_active,
        count_if(ac.contract_type_main = 'eor') as eor_contracts_active,
        count_if(ac.contract_type_main = 'ic') as ic_contracts_active,
        count_if(ac.contract_type_main = 'peo') as peo_contracts_active,
        count_if(ac.contract_type_main = 'hris') as hris_contracts_active,
        count_if(ac.contract_type_main = 'cmod') as cmod_contracts_active,
        gp_contracts_active
        + eor_contracts_active
        + ic_contracts_active
        + peo_contracts_active
        + hris_contracts_active
        + cmod_contracts_active as total_active
    from {{ ref('int_all_contracts_activity') }} as ac
    group by all
),

eor__eor_expenses_cte_1 as ( -- initial aggregation for EOR Expense Feature metrics
    select
        icfd.date,
        icfd.organization_id::string as organization_id,
        'eor' as feature_category,
        'eor_expenses' as feature_name,
        count_if(feature_name = 'eor_expenses') as count_eor_contracts_w_expenses
    from {{ ref('int_contract_features_daily') }} as icfd
    group by all
),

eor__eor_expenses_cte_2 as ( -- final calculation for EOR Expense Feature metrics
    select
        cte1.* exclude count_eor_contracts_w_expenses,
        'eor_contracts_w_expenses_last_90_days' as input_metric_1_name,
        'eor_contracts_active' as input_metric_2_name,
        'pct_active_eor_contracts_w_expenses' as output_metric_name,
        sum(cte1.count_eor_contracts_w_expenses)
            over (partition by cte1.organization_id order by cte1.date asc rows between 89 preceding and current row)
            as input_metric_1,
        ca.eor_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .30 then 'early_adoption'
            when output_metric >= .30 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from eor__eor_expenses_cte_1 as cte1
        left join contracts_active as ca
            on
                cte1.date = ca.date
                and ca.organization_id::string = cte1.organization_id::string
),

eor__eor_benefits_cte1 as ( -- initial aggregation for EOR Benefits Feature metrics
    select
        icfd.date,
        icfd.organization_id::string as organization_id,
        'eor' as feature_category,
        'eor_benefits' as feature_name,
        count_if(feature_name = 'eor_benefits') as count_eor_contracts_w_benefits
    from {{ ref('int_contract_features_daily') }} as icfd
    group by all
),

eor__eor_benefits_cte2 as ( -- final calculation for EOR Benefits Feature metrics
    select
        cte1.date,
        cte1.organization_id,
        cte1.feature_category,
        cte1.feature_name,
        'eor_contracts_w_benefits' as input_metric_1_name,
        'eor_contracts_active' as input_metric_2_name,
        'pct_active_eor_contracts_w_benefits' as output_metric_name,
        cte1.count_eor_contracts_w_benefits as input_metric_1,
        ca.eor_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .30 then 'early_adoption'
            when output_metric >= .30 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from eor__eor_benefits_cte1 as cte1
        left join contracts_active as ca
            on
                cte1.date = ca.date
                and ca.organization_id::string = cte1.organization_id::string
),

deel_ai__conversations__cte1 as (
    select
        date,
        organization_id::string as organization_id,
        feature_category,
        feature_name,
        null as input_metric_1_name,
        null as input_metric_2_name,
        'deel_ai_conversations_last_90_days' as output_metric_name_1,
        null as input_metric_1,
        null as input_metric_2,
        sum(metric_result)
            over (partition by organization_id order by date asc rows between 89 preceding and current row)
            as output_metric,
        case
            when output_metric >= 1 and output_metric > 15 then 'early_adoption'
            when output_metric >= 15 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from {{ ref('int_organization_features_daily') }}
),

feature_metric_union as (
    select *
    from eor__eor_expenses_cte_2

    union all

    select *
    from eor__eor_benefits_cte2

    union all

    select *
    from deel_ai__conversations__cte1
),

final as ( -- Join daily_contract_spine to the contract features union cte
    select
        {{ dbt_utils.generate_surrogate_key(
            ['spine.date', 'spine.organization_id', 'metrics.feature_category', 'metrics.feature_name']
        ) }} as unique_key,

        spine.date,
        spine.organization_id,

        metrics.feature_category,
        metrics.feature_name,
        metrics.input_metric_1_name,
        metrics.input_metric_2_name,
        metrics.output_metric_name,
        metrics.input_metric_1,
        metrics.input_metric_2,
        metrics.output_metric,
        metrics.adoption_status,
        metrics.is_adopted

    from daily_organization_spine as spine
        left join feature_metric_union as metrics
            on
                spine.date::date = metrics.date::date
                and spine.organization_id = metrics.organization_id
)

select *
from final
