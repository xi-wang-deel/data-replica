-- int_pdh_feature_deel_engage_adoption.sql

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
        org.reporting_date,
        org.organization_id,
        count(distinct assignments.unique_key) as metric_result
    from spine as org
        inner join {{ ref('stg_deel_engage__companies') }} as companies
            on org.organization_id = companies.deel_organization_id
        left join {{ ref('int_deel_engage_assignments') }} as assignments
            on
                companies.deel_organization_id = assignments.organization_id
                and assignments.created_at::date between org.reporting_date::date - interval '90 days' and org.reporting_date::date
        left join {{ ref('int_organization_engage_daily') }} as engage_daily
            on
                org.organization_id = engage_daily.organization_id
                and org.reporting_date = engage_daily.reporting_date
    where engage_daily.organization_id is not null
    group by all
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'count_deel_engage_assignments_last_90_days' as metric_name,
        joined.metric_result::numeric(38, 6) as metric_value,
        case
            when metric_value between 0 and 2 then 'no adoption'
            when metric_value between 3 and 9 then 'early adoption'
            when metric_value >= 10 then 'adopted'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_engage_adoption'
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
