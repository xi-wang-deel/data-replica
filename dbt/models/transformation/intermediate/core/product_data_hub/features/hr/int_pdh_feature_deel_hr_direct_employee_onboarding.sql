-- int_pdh_feature_deel_hr_direct_employee_onboarding.sql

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

onboarded as (
    select
        c.organization_id,
        c.activated_at::date as activated_at,
        c.hris_profile_id
    from {{ ref('int_contracts') }} as c
    where
        c.contract_type_main = 'hris'
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        count(distinct onboarded.hris_profile_id) as count_direct_employees_onboarded_30d,
        spine.total_contracts_active
    from spine
        left join onboarded
            on
                spine.organization_id = onboarded.organization_id
                and onboarded.activated_at between spine.reporting_date::date - 30 and spine.reporting_date::date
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
        'count_direct_employees_onboarded_30d' as metric_name,
        coalesce(joined.count_direct_employees_onboarded_30d, 0) as metric_value,
        case
            when metric_value >= 1 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr_direct_employee_onboarding'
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
