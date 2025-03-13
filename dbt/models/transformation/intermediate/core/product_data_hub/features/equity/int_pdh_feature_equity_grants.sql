-- int_pdh_feature_equity_grants.sql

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

equity_profiles_daily as (
    select
        organization_id,
        created_at::date as created_date,
        hris_profile_id
    from {{ ref('stg_deel_public__equities') }}
    group by 1, 2, 3
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        spine.hris_profiles_with_contract_active,
        coalesce(count(epd.hris_profile_id), 0) as count_hris_profiles_w_equity_grant
    from spine
        left join equity_profiles_daily as epd
            on spine.organization_id = epd.organization_id and spine.reporting_date >= epd.created_date
    where spine.hris_profiles_with_contract_active > 0
    group by 1, 2, 3
),


adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'pct_active_hris_profiles_w_equity' as metric_name,
        round(
            joined.count_hris_profiles_w_equity_grant
            / nullif(joined.hris_profiles_with_contract_active, 0), 2
        )::numeric(38, 6
        ) as metric_value,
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
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id',
        'feature_name', 'metric_category']) }} as unique_key,
        *
    from adoption_metric
)

select *
from final
