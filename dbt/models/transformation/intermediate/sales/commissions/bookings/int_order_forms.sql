-- int_order_forms.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = 'salesforce'
) }}

with salesforce_opps as (
    select * from {{ ref('int_salesforce_opportunities') }}
),

aggregated_admin_inv as (
    select
        opportunity_id,
        boolor_agg(is_superseding) as is_superseding, -- One Opp cannot create superseding and non-superseding contracts
        not booland_agg(contract_status in ('CANCELLED', 'TERMINATED')) as has_valid_contract,
        array_agg(distinct prepaid_billing_client_contract_id) as prepaid_billing_client_contract_ids_array,
        listagg(distinct contract_id_with_status, ', ') within group (order by contract_id_with_status) as prepaid_contract_ids,

        array_agg(distinct organization_id) as organization_ids_array,
        listagg(distinct organization_id, ', ') within group (order by organization_id) as organization_ids,
        max_by(
            organization_id,
            case
                when contract_status not in ('CANCELLED', 'TERMINATED') then total_order_cost + 100000000 -- prioritize valid contracts
                else total_order_cost
            end
        ) as organization_id, -- singular organization_id

        max(superseding_sync_reference) as superseded_opportunity_id, -- For now we assume each Opp supersedes over only 1 Opp. TO BE CHANGED

        min(contract_created_at)::date as first_contract_created_date,
        min(iff(invoice_status not in ('failed', 'refunded'), invoice_paid_at, null))::timestamp as first_payment_date,

        min(contract_created_at_local)::date as first_contract_created_date_local,
        min(iff(invoice_status not in ('failed', 'refunded'), invoice_paid_at_local, null))::date as first_payment_date_local
    from {{ ref('int_prepaid_billing_invoices') }}
    group by all
),

superseded_order_forms as (
    select distinct
        opportunity_id,
        superseding_sync_reference as superseded_opportunity_id,
        true as is_superseded
    from {{ ref('int_prepaid_billing_invoices') }}
    where
        is_superseding
        and contract_status != 'CANCELLED'
        and opportunity_id != superseding_sync_reference
),

salesforce_order_forms as (
    select
        o.account_id,
        o.opportunity_id,
        o.stage_name as opportunity_stage,
        o.opportunity_owner_id,
        o.opportunity_type,
        o.global_payroll_account_owner_id,
        o.opportunity_hr_solutions_consultant_id,
        o.global_payroll_solution_engineer_user_id,
        o.peo_solutions_consultant_id,
        a.account_owner_id,
        o.billing_term,
        o.is_upfront_billing_term,
        q.quote_number,
        q.quote_id,
        q.quote_name,
        q.quote_status,
        o.deal_room_status,
        o.quote_agreement_term,
        o.is_sales_led_renewal,
        o.is_renewal,
        case
            when o.is_renewal then o.related_associated_opportunity_id
        end as renewed_opportunity_id,
        o.renewal_opportunity_id,
        ss.is_superseded,
        regexp_replace(o.quote_agreement_term, '[^0-9]') as quote_agreement_term_years,
        o.quote_payment_frequency,
        o.order_form_start_date,
        o.order_form_end_date,
        o.order_form_duration_months,
        q.quote_start_date,
        q.quote_end_date,
        o.closed_won_date,
        o.order_form_signed_date as signed_date,
        o.opportunity_won_date as won_date

    from salesforce_opps as o

        left join {{ ref('stg_salesforce_deel__quotes') }} as q
            on o.quote_number = q.quote_number

        left join superseded_order_forms as ss
            on o.opportunity_id = ss.superseded_opportunity_id

        left join {{ ref('stg_salesforce_deel__accounts') }} as a
            on o.account_id = a.account_id

    where
        o.deal_type = 'Committed'

    qualify (row_number() over (partition by o.opportunity_id order by opportunity_stage) = 1) -- removing opportunities that have 2 superseding opps
),

order_forms as (
    select
        s.*,
        coalesce(a.superseded_opportunity_id, s.renewed_opportunity_id) as original_opportunity_id,
        coalesce(a.is_superseding, false) as is_superseding,
        a.superseded_opportunity_id,
        a.prepaid_billing_client_contract_ids_array,
        a.prepaid_contract_ids,
        a.first_contract_created_date,
        a.first_payment_date,
        a.first_contract_created_date_local,
        a.first_payment_date_local,
        coalesce(a.has_valid_contract, false) as has_valid_contract,
        a.organization_ids_array,
        a.organization_ids,
        a.organization_id,
        a.first_payment_date_local is not null as is_paid,

        current_date between s.order_form_start_date and s.order_form_end_date as is_active_order_form,
        current_date between least_ignore_nulls(s.signed_date::date, s.order_form_start_date) and s.order_form_end_date
            as is_active_or_signed_order_form,

        -- valid includes: unsynced completely, or synced with a valid contract
        a.opportunity_id is null or a.has_valid_contract as is_valid_order_form_today,

        s.deal_room_status = 'WON' or a.first_contract_created_date_local is not null as is_won_or_contract_created

    from salesforce_order_forms as s

        left join aggregated_admin_inv as a
            on s.opportunity_id = a.opportunity_id
),

final as (
    select
        * exclude (is_won_or_contract_created),
        -- is_renewed is if a valid order form references this opportunity_id as its renewed_opportunity_id
        opportunity_id in (
            select renewals.renewed_opportunity_id from order_forms as renewals
            where
                renewals.is_won_or_contract_created
                and renewals.renewed_opportunity_id is not null
        ) as is_renewed
    from order_forms
    where is_won_or_contract_created or is_renewed
)

select * from final
