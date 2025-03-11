-- int_pdh_feature_eor_onboarding_ai_passport_validation.sql

{{ config(
    materialized = 'incremental',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['core', 'product_data_hub_new'],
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
        org.reporting_date::date as reporting_date,
        org.organization_id,
        count(distinct logs.contract_id) as metric_result
    from spine as org
        left join {{ ref('int_eor_contracts') }} as eor
            on org.organization_id = eor.organization_id
        left join {{ ref('stg_deel_public__compliance_docs_validation_logs') }} as logs
            on
                eor.eor_employee_contract_id = logs.contract_id
                and eor.eor_type in ('affiliate', 'deel')
                and eor.is_internal = false
                and eor.is_probable_fake_quote = false
                and logs.validation_created_at::date between org.reporting_date::date - 90 and org.reporting_date::date
    group by 1, 2
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'count_eor_contracts_w_ai_passport_validation' as metric_name,
        round(coalesce(joined.metric_result, 0) / nullif(ec.total_eor_contracts_90d, 0), 2) as metric_value,
        case
            when metric_value >= .7 then 'adopted'
            when metric_value >= .4 then 'early_adoption'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed

    from joined
        inner join
            {{ ref('int_pdh_organization_eor_contracts_daily') }} as ec
            on joined.reporting_date = ec.reporting_date and joined.organization_id = ec.organization_id
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'eor_onboarding_ai_passport_validation'
    where ec.total_eor_contracts_90d > 0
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
