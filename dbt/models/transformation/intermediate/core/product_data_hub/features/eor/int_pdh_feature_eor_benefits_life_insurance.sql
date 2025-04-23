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

contracts_benefits as (

    select
        b.contract_id,
        greatest_ignore_nulls(min(b.start_at::date), min(snap_grouped.start_at::date)) as start_date,
        -- b.ended_at refers to opt-out date. Naming to be re-factored
        max(coalesce(b.end_at::date, b.ended_at, current_date)) as end_date
    from {{ ref('int_ba_benefits') }} as b
        inner join (
            select
                snap.contract_id,
                min(greatest_ignore_nulls(snap.effective_from, snap.dbt_valid_from)) as start_at
            from {{ ref('deel_public__ba_contract_benefits_snapshot') }} as snap
            where
                snap._fivetran_deleted = false
                and (snap.asserted_to > current_timestamp or snap.asserted_to is null)
                and snap.status = 'ENROLLED'
                and snap.benefit_id = 35 -- Life Insurance. This field was only available starting May 2024
            group by 1
        ) as snap_grouped
            on b.contract_id = snap_grouped.contract_id
    where
        b.contract_type = 'EOR' -- this metric is only for EOR benefits
        and b.benefit_type = 'LIFE_INSURANCE'
    group by all

),

aggregated_on_orga as ( -- initial aggregation for EOR Benefits Feature metrics
    select
        cfd.date as reporting_date,
        cfd.organization_id,
        count(icfd.contract_id) as count_eor_contracts_w_benefits
    from {{ ref('int_contract_activity_daily') }} as cfd
        left join contracts_benefits as icfd
            on
                cfd.contract_id = icfd.contract_id
                and cfd.date between icfd.start_date and icfd.end_date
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
