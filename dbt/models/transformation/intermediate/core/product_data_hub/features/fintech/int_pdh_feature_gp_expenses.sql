-- int_pdh_feature_gp_expenses.sql

{{ config(
    materialized = 'incremental',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['core', 'product_data_hub'],
    incremental_strategy='delete+insert',
    on_schema_change = 'fail',
    transient = false,
    cluster_by=['reporting_date'],
) }}

with spine as (
    select *
    from {{ ref('int_pdh_daily_organization_spine') }}
    {% if is_incremental() %} --noqa
        where reporting_date >= (select coalesce(max(reporting_date), '2015-01-01') from {{ this }}) --noqa
    {% endif %} --noqa
),

adjusted_contracts_daily as (
    select
        ar.created_at::date as created_date,
        c.contract_id,
        ar.organization_id
    from {{ ref('int_adjustments') }} as ar
        left join {{ ref('int_contracts') }} as c on ar.contract_oid = c.contract_oid
    where
        ar.contract_type = 'global_payroll'
    group by 1, 2, 3
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        spine.gp_contracts_active,
        count(distinct acd.contract_id) as gp_contracts_w_expenses_90r
    from spine
        left join adjusted_contracts_daily as acd
            on
                spine.organization_id = acd.organization_id
                and acd.created_date between spine.reporting_date - interval '89 days' and spine.reporting_date
    where spine.gp_contracts_active > 0
    group by 1, 2, 3
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'pct_active_gp_contracts_w_expenses' as metric_name,
        round(joined.gp_contracts_w_expenses_90r / nullif(joined.gp_contracts_active, 0), 2)::numeric(38, 6) as metric_value,
        case
            when metric_value != 0 and metric_value < .30 then 'early_adoption'
            when metric_value >= .30 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'gp_expenses'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id',
        'feature_name', 'metric_category']) }} as unique_key,
        *
    from adoption_metric
)

select *
from final
