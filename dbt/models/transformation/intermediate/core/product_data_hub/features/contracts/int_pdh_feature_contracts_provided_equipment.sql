-- int_pdh_feature_contracts_provided_equipment.sql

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

provided_equipment as ( -- CTE for the count_provided_equipments metric.
    select
        contract_id,
        min(equipment_usage_created_at::date) as start_date,
        max(coalesce(equipment_usage_ended_at::date, current_date)) as end_date
    from {{ ref('int_provided_equipments') }}
    where
        equipment_usage_created_at is not null
    group by 1
),

joined as ( -- initial aggregation for EOR Benefits Feature metrics
    select
        spine.reporting_date,
        spine.organization_id,
        spine.total_contracts_active,
        count(distinct pe.contract_id) as count_contracts_w_provided_equipment
    from spine
        left join {{ ref('int_contract_features_daily') }} as cfd
            on cfd.organization_id = spine.organization_id and cfd.date = spine.reporting_date
        left join provided_equipment as pe
            on
                cfd.contract_id = pe.contract_id
                and cfd.date between pe.start_date and pe.end_date
    where spine.total_contracts_active > 0
    group by 1, 2, 3
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'pct_active_contracts_with_provided_equipment' as metric_name,
        round(joined.count_contracts_w_provided_equipment / nullif(joined.total_contracts_active, 0), 2)::numeric(38, 6) as metric_value,
        case
            when metric_value != 0 and metric_value < .10 then 'early_adoption'
            when metric_value >= .10 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'contracts_provided_equipment'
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
