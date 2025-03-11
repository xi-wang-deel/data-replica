-- int_pdh_organization_eor_contracts_daily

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


with daily_organization_spine as ( -- import date / organization_id values for date spine
    select
        reporting_date,
        organization_id
    from {{ ref('int_organization_spine_daily') }}
    where
        organization_id != 'no_organization_attributed'
    {% if is_incremental() %} --noqa
        and reporting_date >= (select coalesce(max(reporting_date), '2015-01-01') from {{ this }}) --noqa
    {% endif %} --noqa
),

contract_counts as ( -- Generic CTE for any daily count of contracts (not necessarily active) fitting certain criteria per org

    select
        org.reporting_date,
        org.organization_id,
        count_if(
            c.contract_type_main = 'eor' and c.created_at::date between org.reporting_date - 90 and org.reporting_date
        )
            as total_eor_contracts_90d,
        count_if(
            et.status = 'COMPLETED'
            and et.documents_step__confirmed_at::date between org.reporting_date - 90 and org.reporting_date
        )
            as total_terminated_eor_contracts_90d
    from daily_organization_spine as org
        left join {{ ref('int_contracts') }} as c
            on org.organization_id = c.organization_id
        left join {{ ref('int_eor_termination_flows') }} as et
            on c.contract_id = et.contract_id
    group by 1, 2

)

select
    {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id']) }} as unique_key,
    *
from contract_counts
