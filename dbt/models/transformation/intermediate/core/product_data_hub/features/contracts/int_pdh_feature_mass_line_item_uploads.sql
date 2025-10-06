-- int_pdh_feature_mass_line_item_uploads.sql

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
        boolor_agg(at.async_task_id is not null) as has_mass_line_item_uploads_30_days
    from spine
        left join {{ ref('int_profile') }} as p
            on spine.organization_id = p.last_organization_id
        left join {{ ref('stg_deel_public__async_tasks') }} as at
            on
                p.profile_id = at.profile_id
                and date_trunc(day, at.created_at) between spine.reporting_date::date - 30 and spine.reporting_date::date
                and at.task_type = 'IC_CSV_UPLOADS'
    where spine.ic_contracts_active > 0
    group by all
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'pct_ic_orgs_with_mass_line_item_uploads_30_days' as metric_name,
        iff(joined.has_mass_line_item_uploads_30_days, 1, 0) as metric_value,
        case
            when metric_value > 0 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'mass_line_item_uploads'
    qualify
        row_number()
            over (partition by joined.reporting_date, joined.organization_id order by joined.has_mass_line_item_uploads_30_days desc nulls last)
        = 1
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
