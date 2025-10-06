-- int_pdh_feature_engagement_stakeholder_seniority_finance.sql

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

organizations_with_finance_seniority as (
    select
        organization_id,
        max(stakeholder_seniority_level_finance) as stakeholder_seniority_level_finance
    from {{ ref('stg_gainsight_deel__company') }}
    group by 1
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        coalesce(iff(ows.stakeholder_seniority_level_finance in (4, 5), 1, 0), 0) as cnt_organization_w_high_finance_seniority_level
    from spine
        left join organizations_with_finance_seniority as ows on spine.organization_id = ows.organization_id
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'cnt_organization_w_high_finance_seniority_level' as metric_name,
        joined.cnt_organization_w_high_finance_seniority_level::numeric(38, 6) as metric_value,
        case
            when metric_value > 0 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'engagement_stakeholder_seniority_finance'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id', 'feature_name',
        'metric_category']) }} as unique_key,
        *
    from adoption_metric
)

select *
from final
