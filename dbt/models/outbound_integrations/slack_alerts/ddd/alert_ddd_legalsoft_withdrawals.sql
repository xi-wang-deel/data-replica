-- alert_ddd_legalsoft_withdrawals.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with ic as (
    select distinct worker_id
    from {{ source('ddd_people', 'dim_worker_contracts_source') }}
    where
        organization_id = '0febade9-fcd0-4aea-995c-1a2398c9fcd4'
        and is_contract_active = true
        and contract_category = 'independent_contractor'

),

withdrawal_fees as (
select
    m.withdrawal_id,
    m.contractor_profile_id,
    m.provider_fixed_revenue_usd as provider_fixed_fee_usd,
    m.provider_variable_revenue_usd as provider_variable_fee_usd,
    m.provider_cross_border_revenue_usd as provider_cross_border_fee_usd,
    m.fx_payout_spread_revenue_usd as fx_spread_usd,
    m.payout_exchange_fixed_revenue_usd as exchange_fixed_fee_usd,
    m.payout_exchange_variable_revenue_usd as exchange_variable_fee_usd,
    m.withdrawal_created_at,
    m.withdrawal_paid_at
from {{ ref('contractor_withdrawals_fintech_margin') }} as m
    inner join {{ ref('withdrawals') }} as w
        on m.withdrawal_id = w.withdrawal_id
where
    m.is_deel_card = false
    and w.last_payin_organization_id = 165292
    and w.paid_at::date between dateadd(day, -8, current_date()) and current_date()
),

withdrawals as (
    select
        w.withdrawer_profile_id,
        extract(month, w.created_at) as month,
        extract(year, w.created_at) as year,
        w.payment_method,
        w.custom_payment_method,
        w.currency,
        count(distinct w.withdrawal_id) as num_withdrawals,
        sum(wf.provider_fixed_fee_usd) as provider_fixed_fees_usd,
        sum(wf.provider_variable_fee_usd) as provider_variable_fees_usd,
        sum(wf.provider_cross_border_fee_usd) as provider_cross_border_fees_usd,
        sum(wf.fx_spread_usd) as total_fx_spread_usd,
        sum(wf.exchange_fixed_fee_usd) as exchange_fixed_fees_usd,
        sum(wf.exchange_variable_fee_usd) as exchange_variable_fees_usd
    from {{ ref('withdrawals') }}  as w
        left join withdrawal_fees as wf
            on w.withdrawal_id = wf.withdrawal_id
    where
        w.last_payin_organization_id = 165292
        and w.paid_at::date between dateadd(day, -8, current_date()) and current_date()
        and w.withdrawer_profile_id is not null
    group by all
),

profiles as (
    select
        hp.hris_profile_oid,
        p.profile_id
    from {{ ref('dim_hris_profiles') }} as hp
        left join {{ ref('dim_profile') }} as p
            on p.user_id = hp.user_id
    where organization_id = 165292
)


select
    concat(dw.preferred_first_name, ' ', dw.preferred_last_name) as full_name,
    dw.personal_email,
    dw.contract_country_code,

    w.payment_method,
    w.custom_payment_method,
    w.currency,

    w.num_withdrawals,
    w.provider_fixed_fees_usd,
    w.provider_variable_fees_usd,
    w.provider_cross_border_fees_usd,
    w.exchange_fixed_fees_usd,
    w.exchange_variable_fees_usd,
    w.total_fx_spread_usd,

    w.provider_fixed_fees_usd + w.provider_variable_fees_usd + w.provider_cross_border_fees_usd as total_provider_fees_usd,
    w.exchange_fixed_fees_usd + w.exchange_variable_fees_usd as total_exchange_fees,
    w.provider_fixed_fees_usd + w.provider_variable_fees_usd + w.provider_cross_border_fees_usd + w.total_fx_spread_usd + w.exchange_fixed_fees_usd + w.exchange_variable_fees_usd
        as total_fees_usd

from {{ source('ddd_people', 'dim_workers_source') }} as dw
    left join profiles as p
        on dw.deel_people_id = p.hris_profile_oid
    left join withdrawals as w
        on p.profile_id = w.withdrawer_profile_id
where
    dw.worker_id in (select * from ic)
    and dw.is_worker_active = true
    and w.withdrawer_profile_id is not null
order by deel_people_id,  w.month desc
