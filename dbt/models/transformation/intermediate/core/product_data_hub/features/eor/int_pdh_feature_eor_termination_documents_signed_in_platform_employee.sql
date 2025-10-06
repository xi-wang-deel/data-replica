-- int_pdh_feature_eor_termination_documents_signed_in_platform_employee.sql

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
        org.reporting_date::date as reporting_date,
        org.organization_id,
        count(distinct t.eor_contract_id) as total_terminated_eor_contracts_90d,
        count(distinct case when t.employee_documents_sent_offline = true then t.eor_contract_id end) as metric_result
    from spine as org
        left join {{ ref('int_eor_contracts') }} as eor
            on org.organization_id = eor.organization_id
        left join {{ ref('int_eor_termination_flows') }} as t
            on
                eor.eor_contract_id = t.eor_contract_id
                and t.status = 'COMPLETED'
                and t.documents_step__confirmed_at::date between org.reporting_date::date - 90 and org.reporting_date::date
    group by 1, 2
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'pct_terminations_sign_off_in_platform_client_90d' as metric_name,
        round(joined.metric_result / nullif(joined.total_terminated_eor_contracts_90d, 0), 2) as metric_value,
        case
            when metric_value >= .7 then 'adopted'
            when metric_value >= .4 then 'early_adoption'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed

    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'eor_termination_documents_signed_in_platform_employee'
    where joined.total_terminated_eor_contracts_90d > 0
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
