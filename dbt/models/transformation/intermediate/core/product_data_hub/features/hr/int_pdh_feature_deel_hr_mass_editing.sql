-- int_pdh_feature_deel_hr_mass_editing.sql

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
        count(distinct mer.mass_edit_request_id) as metric_result
    from spine as org
        left join {{ ref('stg_deel_hr__mass_edit_requests') }} as mer
            on
                org.organization_id = mer.organization_id
                and date_trunc(day, mer.created_at) between org.reporting_date::date - 30 and org.reporting_date::date
    where org.total_contracts_active > 0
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
        'count_mass_edits_30d' as metric_name, -- replace here metric name
        joined.metric_result::numeric(38, 6) as metric_value, -- implement here metric value (coming from feature_specific_logic_cte)
        case
            when metric_value >= 1 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr_mass_editing'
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
