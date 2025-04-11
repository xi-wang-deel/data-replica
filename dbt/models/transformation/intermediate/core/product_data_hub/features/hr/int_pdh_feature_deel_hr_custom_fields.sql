-- int_pdh_feature_deel_hr_custom_fields.sql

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

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        count(distinct cf.custom_field_worker_hris_profile_id) as count_workers_using_custom_fields_w_value,
        spine.hris_profiles_with_contract_active
    from spine
        left join {{ ref('int_deel_hr_custom_field_usage') }} as cf
            on
                spine.organization_id = cf.organization_id
                and cf.field_value is not null
                and spine.reporting_date >= cf.value_created_at
    where
        spine.hris_profiles_with_contract_active > 0
    group by all
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'pct_workers_using_custom_fields_w_value' as metric_name,
        round(coalesce(joined.count_workers_using_custom_fields_w_value, 0) / nullif(joined.hris_profiles_with_contract_active, 0), 2)
            as metric_value,
        case
            when metric_value != 0 and metric_value < .10 then 'early_adoption'
            when metric_value >= .10 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr_custom_fields'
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
