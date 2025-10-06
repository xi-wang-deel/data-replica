-- int_pdh_feature_eor_benefits_life_insurance.sql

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

aggregated_on_orga as ( -- initial aggregation for EOR Benefits Feature metrics
    select
        date as reporting_date,
        organization_id,
        count(contract_id) as count_eor_contracts_w_benefits
    from {{ ref('int_ba_benefit_enrollment_history_daily') }}
    where
        status = 'ENROLLED'
        and contract_type = 'eor'
        and benefit_id = 35 -- Life Insurance
    group by 1, 2
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id::string as organization_id,
        spine.eor_contracts_active,
        aoo.count_eor_contracts_w_benefits
    from spine
        left join aggregated_on_orga as aoo
            on
                spine.reporting_date = aoo.reporting_date
                and spine.organization_id = aoo.organization_id
    where spine.eor_contracts_active > 0
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'pct_active_eor_contracts_w_benefits' as metric_name,
        round(joined.count_eor_contracts_w_benefits / nullif(joined.eor_contracts_active, 0), 2) as metric_value,
        case
            when metric_value != 0 and metric_value < .30 then 'early_adoption'
            when metric_value >= .30 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'eor_benefits_life_insurance'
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
