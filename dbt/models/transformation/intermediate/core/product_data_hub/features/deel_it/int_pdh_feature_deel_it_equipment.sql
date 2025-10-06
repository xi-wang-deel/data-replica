-- int_pdh_feature_deel_it_equipment.sql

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

rental_contracts_active as (
    /* Organizations with rental contracts (active or ended) to track adoption lifecycle */
    select
        deel_organization_id as organization_id,
        min(rental_contract_active_on) as first_active_rental_contract,
        max(rental_contract_ended_on) as last_active_rental_contract,
        count(distinct rental_contract_id) as active_rental_contracts_count
    from {{ ref('int_deel_it_rental_contracts_products') }}
    where 
        rental_contract_status != 'cancelled'  /* Include active, ended, expired contracts */
        and rental_contract_active_on is not null  /* Ensure contract has valid start date */
        and rental_contract_active_on <= current_date()  /* Only include contracts that have started */
    group by 1
),

joined as (
    /* Join spine with rental contracts using BETWEEN logic to track adoption lifecycle */
    select
        spine.reporting_date,
        spine.organization_id,
        coalesce(rc.active_rental_contracts_count, 0) as active_rental_contracts_count,
        rc.first_active_rental_contract
    from spine
        left join rental_contracts_active as rc
            on spine.organization_id = rc.organization_id
            /* BETWEEN logic: adoption from first contract to last contract end (or current_date if active) */
            and spine.reporting_date between rc.first_active_rental_contract and coalesce(rc.last_active_rental_contract, current_date())
),

rental_adoption_metric as (
    /* Transform joined data into adoption metrics: adoption = true if active_rental_contracts_count >= 1 */
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'rental_adoption' as metric_name,
        case
            when joined.active_rental_contracts_count >= 1 then 1
            else 0
        end as metric_value,
        case
            when joined.active_rental_contracts_count >= 1 then 'rental_adopted'
            else 'no_rental_adoption'
        end as feature_metric_status,
        case
            when joined.active_rental_contracts_count >= 1 then true
            else false
        end as is_observed
    from joined
       inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_it_equipment'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id', 'feature_name', 'metric_category']) }} as unique_key,
        *
    from rental_adoption_metric
)

select *
from final