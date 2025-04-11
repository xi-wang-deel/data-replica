-- int_pdh_feature_deel_hr_setup.sql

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

setup_date as (
    select
        s.organization_id,
        min(s.reporting_date) as start_date
    from {{ ref('int_deel_hr_activation_setup') }} as s
    where
        s.has_setup_moment_on_date
        and s.reporting_date is not null
    group by all
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        count(distinct setup_date.organization_id) as count_orgs_w_deel_hr_setup_date
    from spine
        left join setup_date
            on
                spine.organization_id = setup_date.organization_id
                and spine.reporting_date between setup_date.start_date and current_date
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
        'pct_orgs_w_deel_hr_setup_date' as metric_name,
        coalesce(joined.count_orgs_w_deel_hr_setup_date, 0) as metric_value,
        case
            when metric_value = 1 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr_setup'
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
