-- int_pdh_feature_deel_hr_de_contract_edits.sql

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

de_contracts_amendments_base as (
    select
        c.organization_id,
        c.contract_id,
        c.updated_at as contract_updated_at,
        a.amendment_id,
        a.created_at as amendment_created_at
    from {{ ref('int_contracts') }} as c
        left join {{ ref('stg_deel_amendments__amendments') }} as a
            on c.contract_oid = a.contract_oid
    where
        c.contract_type_group in ('hris', 'gp')
        and a.deleted_at is null
),

de_contract_edits_and_amendments as (

    -- contract edits
    select
        organization_id,
        trunc(contract_updated_at, 'day') as reporting_date,
        count(distinct contract_id) as metric_count
    from de_contracts_amendments_base
    group by all

    union all

    -- contract amendments
    select
        organization_id,
        trunc(amendment_created_at, 'day') as reporting_date,
        count(distinct amendment_id) as metric_count
    from de_contracts_amendments_base
    group by all
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        spine.hris_profiles_with_contract_active,
        sum(de_contract_edits_and_amendments.metric_count) as count_de_contract_edits_and_amendments
    from spine
        left join de_contract_edits_and_amendments
            on
                spine.organization_id = de_contract_edits_and_amendments.organization_id
                and de_contract_edits_and_amendments.reporting_date between spine.reporting_date::date - 30 and spine.reporting_date::date
    where
        spine.hris_profiles_with_contract_active > 0
    group by all
),

enablement_metric as (

    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'enablement' as metric_category,
        'count_de_contract_edits_and_amendments_30d' as metric_name,
        joined.count_de_contract_edits_and_amendments::numeric(38, 6) as metric_value,
        case
            when metric_value >= 1 then 'enabled'
            else 'not_enabled'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'enabled', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr_de_contract_edits'

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id',
        'feature_name', 'metric_category']) }} as unique_key,
        *
    from enablement_metric
)

select *
from final
