-- int_pts_contracts

{{ config(
    materialized = 'table',
    schema = 'success',
    unique_key = 'pts_contracts_key',
    tags = ['hourly']
) }}

with vitally_accounts as (
    select
        organization_id,
        pts_target_first_payment_date,
        eors_first_pay_cycle,
        ics_first_pay_cycle,
        shield_first_pay_cycle,
        hris_first_pay_cycle,
        pts_target_active_contracts
    from {{ ref('stg_vitally_deel__accounts') }}
    where
        pts_target_first_payment_date is not null
        and organization_id is not null

),

contracts_active as ( -- gather all contracts active on an organizations given target date
    select distinct
        ch.organization_id,
        ch.contract_id,
        ch.contract_type,
        ch.contract_type_group,
        ch.is_shielded,
        ch.is_active as is_active_on_target_date
    from {{ ref('fact_contract_history') }} ch -- using fact_contract_history as this is currently used in MRR calc
        join vitally_accounts o
            on o.organization_id = ch.organization_id
    where
        ch.is_active = true
        and ch.date = o.pts_target_first_payment_date
        and ch.contract_id is not null
),

invoices_paid_by_target_date as ( -- gather all invoices type payment, and paid by target date per org
    select i.*
    from
        {{ ref('base_invoices') }} i
        left join vitally_accounts o
            on o.organization_id = i.organization_id
    where
        i.is_paid = true
        and i.type = 'PAYMENT'
        and i.paid_at::date <= o.pts_target_first_payment_date
),

final as ( -- join org, opp, and contract data into final table - at contract level
    select
        -- IDs
        {{ dbt_utils.surrogate_key(['o.organization_id', 'o.pts_target_first_payment_date', 'c.contract_id']) }} as pts_contracts_id,
        o.organization_id,
        c.contract_id,

        -- Strings
        c.contract_type,
        c.contract_type_group,

        -- Numerics
        o.eors_first_pay_cycle,
        o.ics_first_pay_cycle,
        o.shield_first_pay_cycle,
        o.hris_first_pay_cycle,
        o.pts_target_active_contracts,

        -- Booleans
        c.is_shielded,
        c.is_active_on_target_date,
        c.is_active_on_target_date = true and exists (select 1 from invoices_paid_by_target_date i where i.contract_id = c.contract_id) as is_pts_complete,

        -- Dates
        o.pts_target_first_payment_date

        -- Timestamps
        -- Semi-structured data
    from
        vitally_accounts o
        left join contracts_active c
            on c.organization_id = o.organization_id
)

select *
from final
