-- int_pdh_feature_contracts_travel_insurance.sql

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
        activated_at::date as start_date,
        coalesce(cancelled_at::date, current_date) as end_date,
        contract_id
    from {{ ref('stg_deel_public__travel_insurances') }}
    where
        pricing_plan != 'FREE'
        and activated_at is not null
    group by all
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        count(distinct feature_specific_logic_cte.contract_id) as count_contracts_w_travel_insuarnce,
        spine.ic_shielded_contracts_active,
        spine.eor_contracts_active
    from spine
        left join {{ ref('int_contract_activity_daily') }} as ca
            on
                spine.reporting_date = ca.date
                and spine.organization_id = ca.organization_id
        left join feature_specific_logic_cte
            on
                ca.contract_id = feature_specific_logic_cte.contract_id
                and spine.reporting_date between feature_specific_logic_cte.start_date and feature_specific_logic_cte.end_date
    where
        spine.ic_shielded_contracts_active > 0
        or spine.eor_contracts_active > 0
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
        'pct_active_contracts_with_travel_insurance' as metric_name, -- replace here metric name
        round(joined.count_contracts_w_travel_insuarnce / nullif(joined.ic_shielded_contracts_active + joined.eor_contracts_active, 0), 2) as metric_value, -- implement here metric value (coming from feature_specific_logic_cte)
        case
            when metric_value != 0 and metric_value < .05 then 'early_adoption'
            when metric_value >= .05 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'contracts_travel_insurance'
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
