-- int_pdh_feature_deel_advocate.sql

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
        min(iff(has_active_reference and active_reference_date::date is null, '2025-04-24', active_reference_date::date)) as start_date,
        max(coalesce(inactive_reference_date::date, current_date)) as end_date,
        organization_id
    from {{ ref('stg_salesforce_deel__accounts') }}
    group by all
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        iff(feature_specific_logic_cte.organization_id is not null, 1, 0) as is_org_deel_advocate
    from spine
        left join feature_specific_logic_cte
            on
                spine.organization_id = feature_specific_logic_cte.organization_id
                and spine.reporting_date between feature_specific_logic_cte.start_date and feature_specific_logic_cte.end_date
    group by all
),

adoption_metric as (
    -- define adoption metric here
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'is_org_deel_advocate' as metric_name,
        joined.is_org_deel_advocate as metric_value,
        case
            when metric_value = 1 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_advocate'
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
