--  dim_contract_transitions

{{
  config(
    materialized = 'table',
    unique_key = 'contract_transition_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['hourly'],
  )
}}

with contract_revenue as (
    select
        contract_id::string as contract_id,
        count(distinct reporting_month) as unique_months_generating_revenue,
        sum(revenue_usd) as total_revenue,
        total_revenue / unique_months_generating_revenue as avg_monthly_revenue_usd
    from {{ ref('int_contract_revenue_monthly') }}
    group by all
),

final as (
    select

        -- Ids
        t.contract_transition_id,
        t.mass_contract_transition_id,
        t.old_contract_oid,
        t.old_organization_id,
        t.old_hris_profile_id,
        t.new_contract_oid,
        t.new_organization_id,
        t.new_hris_profile_id,

        -- Strings
        t.old_contract_type,
        t.old_contract_type_main,
        t.new_contract_type,
        t.new_contract_type_main,
        t.transition_status,

        -- Numbers
        old_rev.avg_monthly_revenue_usd as old_avg_monthly_revenue_usd,
        new_rev.avg_monthly_revenue_usd as new_avg_monthly_revenue_usd,

        -- Booelans,
        t.is_old_contract_shielded,
        t.is_new_contract_shielded,

        -- Timestamps
        t.created_at,
        t.updated_at,
        t.old_activated_at,
        t.old_deactivated_at,
        t.new_activated_at,
        t.new_deactivated_at

    from {{ ref('int_contract_transitions') }} as t
        left join contract_revenue as old_rev
            on t.old_contract_id::string = old_rev.contract_id
        left join contract_revenue as new_rev
            on t.new_contract_id::string = new_rev.contract_id

)

select *
from final
