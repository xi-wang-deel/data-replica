-- int_pdh_feature_deel_engage_modules_enablement.sql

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

feature_specific_logic_cte as (
    with source_data as (
        select
            reporting_date,
            organization_id,
            engage_performance_status,
            engage_career_status,
            engage_learning_status,
            engage_survey_status
        from {{ ref('int_organization_engage_daily') }}
    ),

    unpivoted as (
        select
            reporting_date,
            organization_id,
            'engage_performance' as feature_name,
            engage_performance_status as feature_status
        from source_data

        union all

        select
            reporting_date,
            organization_id,
            'engage_career' as feature_name,
            engage_career_status as feature_status
        from source_data

        union all

        select
            reporting_date,
            organization_id,
            'engage_learning' as feature_name,
            engage_learning_status as feature_status
        from source_data

        union all

        select
            reporting_date,
            organization_id,
            'engage_survey' as feature_name,
            engage_survey_status as feature_status
        from source_data
    )

    select
        reporting_date,
        organization_id,
        feature_name,
        iff(feature_status = 'activated', 1, 0) as feature_status
    from unpivoted
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        concat('deel_', fs.feature_name, '_enablement') as feature_name,
        concat('is_', fs.feature_name, '_enabled') as metric_name,
        fs.feature_status as metric_result
    from spine
        left join feature_specific_logic_cte as fs
            on
                spine.organization_id = fs.organization_id
                and spine.reporting_date = fs.reporting_date
        left join {{ ref('int_organization_engage_daily') }} as engage_daily
            on
                spine.organization_id = engage_daily.organization_id
                and spine.reporting_date = engage_daily.reporting_date
    where
        engage_daily.is_deel_engage_enabled
        and spine.total_contracts_active > 0
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        joined.feature_name,
        'enablement' as metric_category,
        joined.metric_name as metric_name,
        joined.metric_result::numeric(38, 6) as metric_value,
        case
            when metric_value = 1 then 'enabled'
            else 'no_enablement'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'enabled', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = joined.feature_name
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
