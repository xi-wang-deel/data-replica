-- int_pdh_feature_background_checks.sql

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
        count(distinct case when bgc_spine.has_background_check then bgc_spine.contract_oid end) as metric_result
    from spine
        left join {{ ref('int_background_checks_daily_adoption') }} as bgc_spine
            on
                spine.organization_id = bgc_spine.organization_id
                and spine.reporting_date = bgc_spine.date
    where
        bgc_spine.bgc_name = 'background_checks'
        and spine.total_contracts_active > 0
    group by 1, 2
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'count_contracts_w_bgc_last_3_contracts' as metric_name,
        joined.metric_result::numeric(38, 6) as metric_value,
        case
            when metric_value > 0 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'background_checks'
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
