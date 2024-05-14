--int_all_contracts_activity.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
) }}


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
        c.worker_profile_id as contractor_profile_id,
        c.organization_id,
        ad.contract_type_main,
        ad.contract_type_group,
        c.is_shielded,
        eor.is_internal,
        c.effective_date,
        ad.activated_at,
        ad.deactivated_at
    from {{ ref('int_all_contracts_activation_dates') }} as ad
        left join {{ ref('int_contracts') }} as c
            on ad.contract_oid = c.contract_oid
        left join {{ ref('base_eor_contracts') }} as ec
            on c.contract_id = ec.contract_id
        left join {{ ref('stg_deel_public_eor__eors') }} as eor
            on ec.eor_id = eor.eor_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['c.contract_oid', 'c.contract_id', 'd.date']) }} as unique_key,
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
        iff(c.effective_date <= d.date, true, false) as is_effective,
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
