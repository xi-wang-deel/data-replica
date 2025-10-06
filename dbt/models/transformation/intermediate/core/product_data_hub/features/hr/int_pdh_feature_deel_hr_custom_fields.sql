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

custom_fields_usage_source as (
    select
        organization_id,
        created_at,
        updated_at,
        custom_field_id
    from {{ ref('stg_deel_public__custom_fields') }}
    where field_placement in ('CONTRACT', 'HRIS_PROFILE')
),

custom_fields_worker_hris_profile_id_source as (
    select * from {{ ref('int_deel_hr_custom_field_usage') }}
    where field_placement in ('CONTRACT', 'HRIS_PROFILE')
        and field_value is not null
),

custom_fields_org_events as (
    select
        cf.organization_id,
        cf.created_at::date as event_date,
        concat('created_', cf.custom_field_id) as event_id
    from custom_fields_usage_source as cf

    union all

    select
        cf.organization_id,
        cf.updated_at::date as event_date,
        concat('updated_', cf.custom_field_id) as event_id
    from custom_fields_usage_source as cf
    where cf.created_at != cf.updated_at

),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        spine.hris_profiles_with_contract_active,
        count(distinct cfu.event_id) as count_orgs_using_custom_fields_w_value,
        count(distinct cf.custom_field_worker_hris_profile_id) as count_workers_using_custom_fields_w_value
    from spine
        left join custom_fields_org_events as cfu
            on
                spine.organization_id = cfu.organization_id
                and cfu.event_date between spine.reporting_date::date - 30 and spine.reporting_date::date
        left join custom_fields_worker_hris_profile_id_source as cf
            on
                spine.organization_id = cf.organization_id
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

activation_metric as (

    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'activation' as metric_category,
        'count_orgs_with_custom_fields_usage' as metric_name,
        coalesce(joined.count_orgs_using_custom_fields_w_value, 0) as metric_value,
        iff(metric_value > 0, 'activated', 'no_activation') as feature_metric_status,
        iff(metric_value > 0, true, false) as is_observed

    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr_custom_fields'
),

unioned_metrics as (

    select * from adoption_metric

    union all

    select * from activation_metric

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id',
        'feature_name', 'metric_category']) }} as unique_key,
        *
    from unioned_metrics
)

select *
from final
