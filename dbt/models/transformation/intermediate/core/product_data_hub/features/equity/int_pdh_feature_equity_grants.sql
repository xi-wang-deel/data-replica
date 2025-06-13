-- int_pdh_feature_equity_grants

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
        eg.created_at::date as start_date,
        coalesce(eg.archived_at::date, '9999-01-01') as end_date,
        egp.hris_profile_id
    from {{ ref('stg_deel_public__equity_grants') }} as eg
        left join {{ ref('stg_deel_public__equity_grant_profiles') }} as egp
            on eg.equity_grant_profile_id = egp.equity_grant_profile_id
    group by all
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        count(distinct feature_specific_logic_cte.hris_profile_id) as count_hris_profiles_w_equity_grant,
        spine.hris_profiles_with_contract_active
    from spine
        left join {{ ref('int_contract_activity_daily') }} as ca
            on
                spine.reporting_date = ca.date
                and spine.organization_id = ca.organization_id
        left join feature_specific_logic_cte
            on
                ca.hris_profile_id = feature_specific_logic_cte.hris_profile_id
                and spine.reporting_date between feature_specific_logic_cte.start_date and feature_specific_logic_cte.end_date
    where
        spine.hris_profiles_with_contract_active > 0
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
        'pct_active_hris_profiles_w_equity' as metric_name, -- replace here metric name
        round(joined.count_hris_profiles_w_equity_grant / nullif(joined.hris_profiles_with_contract_active, 0), 2) as metric_value, -- implement here metric value (coming from feature_specific_logic_cte)
        case
            when metric_value != 0 and metric_value < .05 then 'early_adoption'
            when metric_value >= .05 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'equity_grants'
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
