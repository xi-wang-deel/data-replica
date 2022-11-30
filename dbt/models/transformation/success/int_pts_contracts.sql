{{ config(
    materialized = 'table',
    schema = 'success',
    unique_key = 'pts_contracts_key',
    tags = ['hourly']
) }}

with latest_new_salesforce_opportunity as ( -- pull in the latest new business opp per account
    select
        account_id,
        eors_first_pay_cycle,
        ics_first_pay_cycle,
        shield_first_pay_cycle,
        (coalesce(eors_first_pay_cycle, 0) + coalesce(ics_first_pay_cycle, 0) + coalesce(shield_first_pay_cycle, 0)) as pts_target_active_contracts
    from
        {{ ref('active_salesforce_opportunities') }}
    where type = 'New Business'
    qualify row_number() over (partition by account_id order by created_date desc) = 1
),

organization_with_sf_account as ( -- pull in merged data from organization and salesforce accounts
    select
        psa.sf_account_id,
        o.organization_id,
        sa.target_first_payment_date
    from {{ ref('base_organization') }} o
        left join {{ ref('stg_salesforce__accounts') }} psa
            on psa.organization_id = o.organization_id
        left join {{ ref('active_salesforce_accounts') }} sa
            on sa.account_id = psa.sf_account_id
    where sa.target_first_payment_date is not null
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
        join organization_with_sf_account o
            on o.organization_id = ch.organization_id
    where
        ch.is_active = true
        and ch.date = o.target_first_payment_date::date
        and ch.contract_id is not null
),

invoices_paid_by_target_date as ( -- gather all invoices type payment, and paid by target date per org
    select i.*
    from
        {{ ref('base_invoices') }} i
        left join organization_with_sf_account o
            on o.organization_id = i.organization_id
    where
        i.is_paid = true
        and i.type = 'PAYMENT'
        and i.paid_at::date <= o.target_first_payment_date::date
),

final as ( -- join org, opp, and contract data into final table - at contract level
    select
        -- IDs
        {{ dbt_utils.surrogate_key(['o.organization_id', 'o.target_first_payment_date', 'c.contract_id']) }} as pts_contracts_id,
        o.organization_id,
        c.contract_id,

        -- Strings
        c.contract_type,
        c.contract_type_group,

        -- Numerics
        opp.eors_first_pay_cycle,
        opp.ics_first_pay_cycle,
        opp.shield_first_pay_cycle,
        opp.pts_target_active_contracts,

        -- Booleans
        c.is_shielded,
        c.is_active_on_target_date,
        c.is_active_on_target_date = true and exists (select 1 from invoices_paid_by_target_date i where i.contract_id = c.contract_id ) as is_pts_complete,

        -- Dates
        o.target_first_payment_date as pts_target_first_payment_date

        -- Timestamps
        -- Semi-structured data
    from
        organization_with_sf_account o
        left join latest_new_salesforce_opportunity opp
            on opp.account_id = o.sf_account_id
        left join contracts_active c
            on c.organization_id = o.organization_id
)

select *
from final
