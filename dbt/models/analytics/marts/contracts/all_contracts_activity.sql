--all_contracts_activity.sql
{{
  config(
    materialized= 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['bi_daily']
  )
}}


with date_base as (
    select
        date,
        case
            when date = last_day(date) and date_trunc('month', date) != date_trunc('month', current_date()) then 1
            when date = current_date() then 1
            else 0
        end as is_month_last_day_or_now
    from {{ ref('dim_date') }}
    where date between '2018-11-14' and current_date()
),


contract_activation_details as (
    select
        ad.contract_oid,
        ad.contract_id,
        c.client_profile_id,
        c.client_legal_entity_id,
        c.contractor_profile_id,
        bt.organization_id,
        c.contract_type_main,
        ad.contract_type_group,
        scs.contract_id is not null as is_shielded,
        eor.is_internal,
        ad.activated_at,
        ad.deactivated_at
    from {{ ref('int_all_contracts_activation_dates') }} as ad
        left join {{ ref('stg_deel_public__contract') }} as c
            on ad.contract_oid = c.contract_oid
        left join {{ ref('base_team') }} as bt
            on c.team_id = bt.team_id
        left join {{ ref('stg_deel_public__shield_contracts') }} as scs
            on c.contract_id = scs.contract_id
        left join {{ ref('base_eor_contracts') }} as ec
            on c.contract_id = ec.contract_id
        left join {{ ref('stg_deel_public_eor__eors') }} as eor
            on ec.eor_id = eor.eor_id
),

final as (
    select
        {{ dbt_utils.surrogate_key(['c.contract_oid', 'c.contract_id', 'd.date']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        c.contract_oid,
        c.contract_id,
        c.client_profile_id,
        c.client_legal_entity_id,
        c.contractor_profile_id,
        c.organization_id,
        c.is_shielded,
        c.is_internal,
        c.contract_type_main,
        c.contract_type_group,
        c.activated_at,
        c.deactivated_at
    from date_base as d
        left join contract_activation_details as c
            on d.date between date(c.activated_at) and coalesce(date(c.deactivated_at), current_date())
)

select *
from final
