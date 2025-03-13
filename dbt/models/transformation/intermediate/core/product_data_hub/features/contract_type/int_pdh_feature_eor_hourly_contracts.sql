-- int_pdh_feature_eor_hourly_contracts.sql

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

adoption_metric as (
    select
        spine.reporting_date,
        spine.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        '' as metric_name,
        round(spine.eor_hourly_contracts_active / nullif(spine.eor_contracts_active, 0), 2)::numeric(38, 6) as metric_value,
        case
            when metric_value > 0 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from spine
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'eor_hourly_contracts'
    where spine.eor_contracts_active > 0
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
