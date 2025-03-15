-- int_pdh_feature_eor_expenses.sql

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

contracts_w_expenses as ( -- CTE for the count_expenses metric
    select
        ar.created_at::date as reporting_date,
        iec.contract_id
    from {{ ref('int_eor_adjustment_requests') }} as ar
        left join {{ ref('int_eor_contracts') }} as iec
            on ar.eor_contract_id = iec.eor_contract_id
    where
        ar.payroll_report_column_system_name = 'EXPENSE'
    group by 1, 2
),

joined as ( -- initial aggregation for EOR Expense Feature metrics
    select
        spine.reporting_date,
        spine.organization_id,
        spine.eor_contracts_active,
        count(distinct cwe.contract_id) as eor_contracts_w_expenses_90r
    from spine
        left join {{ ref('int_contract_activity_daily') }} as cad
            on
                spine.organization_id = cad.organization_id
                and spine.reporting_date = cad.date
        left join contracts_w_expenses as cwe
            on
                cad.contract_id = cwe.contract_id
                and spine.reporting_date >= cwe.reporting_date
                and cwe.reporting_date >= spine.reporting_date - interval '90 days'
    where spine.eor_contracts_active > 0
    group by 1, 2, 3
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'pct_active_eor_contracts_w_expenses' as metric_name,
        round(joined.eor_contracts_w_expenses_90r / nullif(joined.eor_contracts_active, 0), 2)::numeric(38, 6) as metric_value,
        case
            when metric_value != 0 and metric_value < .30 then 'early_adoption'
            when metric_value >= .30 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'eor_expenses'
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
