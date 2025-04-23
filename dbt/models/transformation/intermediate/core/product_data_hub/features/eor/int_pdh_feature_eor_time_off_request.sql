-- int_pdh_feature_eor_time_off_request.sql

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
        spine.eor_contracts_active,
        count(distinct case when tor.requestor_profile_id is not null then eor.eor_contract_id end) as eor_hourly_contracts_active
    from spine
        left join {{ ref('int_eor_contracts') }} as eor
            on spine.organization_id = eor.organization_id
                and eor.has_termination_details = false
                and eor.eor_type in ('affiliate', 'deel')
                and eor.is_internal = false
                and eor.is_probable_fake_quote = false
        left join {{ ref('time_off_requests') }} as tor
            on
                eor.worker_profile_id = tor.requestor_profile_id
            and tor.created_at::date between spine.reporting_date::date - 90 and spine.reporting_date::date
    group by all
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'pct_eor_contracts_with_time_off_requested' as metric_name,
        round(joined.eor_hourly_contracts_active / nullif(joined.eor_contracts_active, 0), 4) as metric_value,
        case
            when metric_value >= .7 then 'adopted'
            when metric_value >= .4 then 'early_adoption'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'eor_time_off_request'
    where joined.eor_contracts_active > 0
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
