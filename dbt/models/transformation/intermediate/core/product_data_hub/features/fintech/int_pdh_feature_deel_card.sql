-- int_pdh_feature_deel_card.sql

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

deel_card_transactions as (
    select
        t.transaction_at::date as date,
        t.contractor_id as profile_id
    from {{ ref('int_deel_card_transactions') }} as t
        inner join {{ ref('int_contracts') }} as c
            on
                t.contractor_id = c.worker_profile_id
                and t.transaction_at between c.start_date and coalesce(c.end_date, c.expected_end_date, current_date)
    where
        t.type = 'pos_tx'
        and t.status = 'approved'
        and c.organization_id is not null
),

joined as (
    -- join the two previous CTEs together with the correct join condition
    -- This CTE should be at the organization_id | reporting_date grain
    select
        spine.reporting_date,
        spine.organization_id,
        spine.ic_contracts_active,
        count(distinct dct.profile_id) as n_profiles
    from spine
        left join {{ ref('int_contract_activity_daily') }} as ca
            on
                spine.reporting_date = ca.date
                and spine.organization_id = ca.organization_id
                and ca.contract_type_main = 'ic'
        left join deel_card_transactions as dct
            on
                spine.reporting_date between dct.date and dct.date + interval '30 days'
                and ca.worker_profile_id = dct.profile_id
    where spine.ic_contracts_active > 0
    group by all
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'pct_ic_profiles_w_approved_pos_tx_transaction' as metric_name,
        round(joined.n_profiles / nullif(joined.ic_contracts_active, 0), 2)::numeric(38, 6) as metric_value,
        case
            when metric_value != 0 and metric_value < .2 then 'early_adoption'
            when metric_value >= .2 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_card'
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
