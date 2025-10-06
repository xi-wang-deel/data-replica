-- int_pdh_feature_deel_ats_adoption.sql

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
    select
        org.organization_id,
        j.created_at::date as job_posting_date,
        count(distinct j.job_postings_id) as job_postings_count
    from {{ ref('dim_deel_engage_ats_job_postings') }} as j
        left join {{ ref('base_organization') }} as org
            on j.organization_id = org.organization_uuid
    where j.job_posting_current_state like 'published%'
    group by all
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        sum(coalesce(fs.job_postings_count, 0)) as metric_result
    from spine
        left join feature_specific_logic_cte as fs
            on
                spine.organization_id = fs.organization_id
                and spine.reporting_date >= fs.job_posting_date
        -- Inner Join to filter the org/date combinations where ats_base is enabled.
        -- Will be simplified once has_ats_enabled is refactored.
        inner join (
            select
                org.organization_id,
                f.created_at::date as enabled_date,
                coalesce(f.deleted_at::date, '9999-12-31'::date) as disabled_date
            from {{ ref('stg_deel_ats__organization_features') }} as f
                left join {{ ref('base_organization') }} as org
                    on f.organization_id = org.organization_uuid
                left join {{ ref('stg_deel_ats__features') }} as d
                    on f.feature_id = d.features_id
            where d.slug = 'ats_base'
        ) as ats_enabled
            on
                spine.organization_id = ats_enabled.organization_id
                and spine.reporting_date >= ats_enabled.enabled_date
                and spine.reporting_date < ats_enabled.disabled_date
    where spine.total_contracts_active > 0
    group by all
),

adoption_metric as (
    -- define adoption metric here
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category, -- replace here metric category
        'count_published_job_postings' as metric_name, -- replace here metric name
        coalesce(joined.metric_result, 0) as metric_value, -- implement here metric value (coming from feature_specific_logic_cte)
        case
            when metric_value > 0 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_ats_adoption'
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
