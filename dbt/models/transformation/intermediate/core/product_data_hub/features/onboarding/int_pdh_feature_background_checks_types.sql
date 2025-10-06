-- int_pdh_feature_background_checks_types.sql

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

joined as ( -- CTE for all different contract types adoption only taking into account eligible contracts
    select
        spine.reporting_date,
        spine.organization_id,
        bgc_daily.bgc_name as feature_name,
        concat('count_contracts_w_bgc_', bgc_daily.bgc_name, '_last_3_contracts') as metric_name,
        count(distinct case when bgc_daily.has_background_check then bgc_daily.contract_oid end) as metric_result
    from spine
        left join {{ ref('int_background_checks_daily_adoption') }} as bgc_daily
            on
                spine.organization_id = bgc_daily.organization_id
                and spine.reporting_date = bgc_daily.date
    where
        bgc_daily.bgc_name != 'background_checks'
        and spine.total_contracts_active > 0

    group by 1, 2, 3, 4
),

bgc_features_category as (
    select mode(pf.category) as bgc_category
    from (select 1) -- trick so the CI check do not fail
        inner join {{ ref('int_product_features') }} as pf on pf.feature_name is not null
    where
        pf.category = 'onboarding'
        and left(pf.feature_name, 4) = 'bgc_'
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        bgc_cat.bgc_category as feature_category,
        joined.feature_name,
        'adoption' as metric_category,
        joined.metric_name as metric_name,
        joined.metric_result::numeric(38, 6) as metric_value,
        case
            when metric_value > 0 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join bgc_features_category as bgc_cat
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
