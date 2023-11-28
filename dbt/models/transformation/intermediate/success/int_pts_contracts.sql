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

contracts_active as ( -- gather all contracts active on an organizations given target date (Todo: refactor to align with active logic)
    select distinct
        t.organization_id,
        c.contract_id,
        c.contract_type,
        true as is_active_on_target_date
    from
        {{ ref('contract_snapshot') }} as c
        left join {{ ref('base_team') }} as t
            on t.team_id = c.team_id
        inner join vitally_accounts as va
            on va.organization_id = t.organization_id
    where true
        -- logic pulled from fact_contract_history for is_active
        and iff(c.contract_type = 'shield_msa', c.created_at, ifnull(greatest(c.client_signed_at, c.contractor_signed_at), current_date + interval '1 day'))::date <= current_date
            and ((c.status in ('in_progress', 'processing_payment', 'waiting_for_client_payment') and c.completed_at is null)
                or (c.status in ('completed', 'cancelled', 'user_cancelled') and c.completed_at::date > current_date)) = true
        -- Check if all criteria was met during the period that the target date occurred
        and c.dbt_valid_from::date <= va.pts_target_first_payment_date
        and (c.dbt_valid_to::date >= va.pts_target_first_payment_date
            or c.dbt_valid_to is null)
        and c.contract_id is not null
        -- only include where pts target date is today or prior
        and va.pts_target_first_payment_date <= current_date
        -- snapshot filtering
        and c._fivetran_deleted = false
        and c.deleted_at is null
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
        {{ dbt_utils.generate_surrogate_key(['o.organization_id', 'o.pts_target_first_payment_date', 'c.contract_id']) }} as pts_contracts_id,
        o.organization_id,
        c.contract_id,

        -- Strings
        c.contract_type,

        -- Numerics
        o.eors_first_pay_cycle,
        o.ics_first_pay_cycle,
        o.shield_first_pay_cycle,
        o.hris_first_pay_cycle,
        o.pts_target_active_contracts,

        -- Booleans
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
