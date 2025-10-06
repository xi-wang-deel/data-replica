-- int_pdh_feature_deel_hr_direct_employee_offboarding.sql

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

employees_offboarded as (
    select
        c.organization_id,
        c.deactivated_at::date as deactivated_at,
        c.contract_id
    from {{ ref('int_contracts') }} as c
    where
        c.contract_type_main = 'hris'
),


joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        count(distinct employees_offboarded.contract_id) as count_direct_employees_offboarded
    from spine
        left join employees_offboarded
            on
                spine.organization_id = employees_offboarded.organization_id
                and employees_offboarded.deactivated_at between spine.reporting_date::date - 30 and spine.reporting_date::date
    where
        spine.total_contracts_active > 0
    group by all
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'pct_orgs_with_offboarded_direct_employees' as metric_name,
        coalesce(joined.count_direct_employees_offboarded, 0) as metric_value,
        case
            when metric_value >= 1 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr_direct_employee_offboarding'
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
