-- int_pdh_feature_ic_shielded_contracts.sql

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
        -- contracts
        sum(iff(ac.primary_product_code = 'shd', ac.contracts_active_daily, 0)) as ic_shielded_contracts_active,
        sum(iff(ac.primary_product_code in ('ic', 'shd'), ac.contracts_active_daily, 0)) as ic_contracts_active
    from spine
        left join {{ ref('int_organization_contracts_daily') }} as ac
            on
                spine.reporting_date = ac.reporting_date
                and spine.organization_id = ac.organization_id::string
    where ac.organization_id::string != 'no_organization_attributed'
    group by all
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'pct_active_ic_shielded_contracts' as metric_name,
        round(joined.ic_shielded_contracts_active / nullif(joined.ic_contracts_active, 0), 4) as metric_value,
        case
            when metric_value > 0 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'ic_shielded_contracts'
    where joined.ic_contracts_active > 0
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
