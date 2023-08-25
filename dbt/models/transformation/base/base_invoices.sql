-- base_invoices.sql

{{ config(
    materialized = 'table',
    schema = 'base',
    tags = ['hourly', 'invoices'],
) }}

with base_team as (
    select
        team_id,
        organization_id
    from {{ ref('base_team') }}
),

base_team_without_team_id as (
    select *
    from base_team
    where team_id is null
),

-- These are the so-called NetX terms
-- We need the full history of these terms to know which payment terms were active ever
active_organization_payment_terms as (
    select
        organization_payment_terms_id,
        organization_id,
        netx_description,
        netx_type,
        netx_days_until_payment_due
    from {{ ref('stg_deel_public__organization_payment_terms') }}
    where
        netx_status = 'ACTIVE'
        and netx_type != 'NA'
),

conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

saas_fee_service_report as (
    select
        invoice_id,
        period_id
    from {{ ref('stg_deel_public__service_reports') }}
    where type = 'saas_per_contract'
    qualify row_number() over (partition by invoice_id order by period_id desc) = 1
),

-- Parent invoices
invoice_root_ids as (
    -- child invoices
    select
        i.root_invoice_id as parent_invoice_id,
        i.invoice_id
    from {{ ref('stg_deel_public__invoice') }} i
    where
        i.root_invoice_id is not null

    union all
    -- get parent id as root_invoice_id incase it has an associated payment_cycle
    select
        i.invoice_id as parent_invoice_id,
        i.invoice_id
    from {{ ref('stg_deel_public__invoice') }} i
    where
        i.root_invoice_id is null
),

parent_invoice_due_dates as (
    select
        i.parent_invoice_id,
        min(coalesce(pc.due_at, oc.due)) as first_due_date,
        max(pc.due_at) as last_due_date
    from
        invoice_root_ids i
        left join {{ ref('stg_deel_public__invoices_payment_cycles') }} ipc
            on ipc.invoice_id = i.invoice_id
        left join {{ ref('stg_deel_public__payment_cycle') }} pc
            on pc.payment_cycle_id = ipc.payment_cycle_id
        left join {{ ref('stg_deel_public__off_cycles') }} oc
            on oc.invoice_id = i.invoice_id
    group by 1
),

-- Child invoices
child_invoice_due_dates as (
    select
        i.invoice_id,
        min(coalesce(pc.due_at, oc.due)) as first_due_date,
        max(pc.due_at) as last_due_date
    from
        {{ ref('stg_deel_public__invoice') }} i
        left join {{ ref('stg_deel_public__invoices_payment_cycles') }} ipc
            on ipc.invoice_id = i.invoice_id
        left join {{ ref('stg_deel_public__payment_cycle') }} pc
            on pc.payment_cycle_id = ipc.payment_cycle_id
        left join {{ ref('stg_deel_public__off_cycles') }} oc
            on oc.invoice_id = i.invoice_id
    where
        i.root_invoice_id is not null
    group by 1
),

final as (
    select
        i.invoice_id,
        'https://admin.deel.network/invoices/single/' || i.invoice_id as admin_dash_link,
        i.contract_id,
        i.root_invoice_id as parent_invoice_id,
        iff(i.root_invoice_id is null, true, false) as is_parent_invoice,
        i.contractor_profile_id,
        i.profile_id as client_profile_id,
        i.transaction_id,
        i.contractor_tx_id,
        coalesce(i.team_id, root.team_id) as team_id, -- use the team id from the root invoice when null
        coalesce(i.organization_id, root.organization_id, t1.organization_id, t2.organization_id) as organization_id, -- use the root invoice team to get org when null, use org id field when team when null
        i.eor_team_id,
        i.payment_method_id,
        i.organization_payment_terms_id,
        i.reactivated_invoice_id,
        i.automation_rule_id,
        i.autopay_rule_id,
        i.invoice_oid,
        i.autopilot_root_invoice_id,
        i.recipient_legal_entity_id,
        i.moved_to_processing_by_user_id,
        i.sender_legal_entity_id,
        i.proof_of_payment_file_id,
        i.shield_msa_invoice_id,

        i.user_rates,
        i.preserve,
        i.source_of_revenue,
        i.is_auto,
        i.skip_releasing_balance,
        i.is_sealed,
        i.shield_is_prepared,
        i.sharing_enabled,
        i.shield_exchange_fee,
        i.can_release_funds,
        i.skipped_reason,
        i.is_organization_payment,
        i.sub_total,
        i.total_tax,
        i.type,
        i.status,
        i.shield_shielded_status,
        i.amount,
        iff(i.currency in ('USD', 'USDC'), 1, ifnull(i.currency_rates['rates'][i.currency], c.fx_rate))::numeric(38, 8) as conversion_rate,
        iff(i.payment_currency in ('USD', 'USDC'), 1, ifnull(i.currency_rates['rates'][i.payment_currency], c2.fx_rate))::numeric(38, 8) as payment_conversion_rate,
        i.amount / conversion_rate as amount_usd,
        i.payment_amount / payment_conversion_rate as payment_amount_usd,
        i.payment_amount,
        i.actual_amount_paid,
        i.currency,
        i.payment_currency,
        i.exchange_fee,
        i.fee,
        i.deel_fee,
        i.payment_method_fees,
        i.payment_method,
        i.external_transaction_id,
        i.approval_required_reason,
        i.issued_at,
        i.paid_at,
        i.is_paid,
        i.released_by_date,
        i.beneficiary_details,
        i.processed_at,
        i.money_received_at,
        i.payment_processed_at,
        i.period_end,
        i.period_start,
        i.is_early_paid,
        i.is_paid_to_contractor,
        i.adjustment,
        i.filename,
        i.ref,
        i.charge_back,
        i.terminate_contract_after_payment,
        i.description,
        i.cancellation_reason,
        i.cancelled_at,
        i.payment_fees,
        i.exchange_fees,
        i.currency_rates,
        i.fx_fees_params,
        i.created_at,
        i.updated_at,
        i.refund_for,
        case
            when i.amount = abs(refund.amount) then true
        end as is_full_refund,

        -- Fields related to NetX payment terms
        aopt.netx_description,
        aopt.netx_type,
        aopt.netx_days_until_payment_due,
        case when i.organization_payment_terms_id is not null then i.due_date end as netx_due_date,

        -- invoice can have multiple payment cycles
        -- when payment cycle goes overdue we get the same invoice, and generate a new payment cycle
        coalesce(pidd.first_due_date, cidd.first_due_date) as first_due_date,
        coalesce(pidd.last_due_date, cidd.last_due_date) as last_due_date,
        i.due_date,
        eps.updated_at as first_processing_at_status,
        to_date(sfsr.period_id, 'yyyy-mm') as saas_fee_service_report_period,
        iff(i._fivetran_deleted = true, i._fivetran_synced, i.deleted_at) as deleted_at
    from
        {{ ref('stg_deel_public__invoice') }} i
        left join {{ ref('stg_deel_public__invoice') }} root
            on i.root_invoice_id = root.invoice_id
        left join base_team as t1
            on i.team_id = t1.team_id
        left join base_team_without_team_id as t2
            on i.team_id = root.team_id
        left join conversion as c
            on i.currency = c.to_currency
            and coalesce(i.paid_at, i.updated_at)::date = c.conversion_date
        left join conversion as c2
            on i.payment_currency = c2.to_currency
            and coalesce(i.paid_at, i.updated_at)::date = c2.conversion_date

        -- Due dates
        left join parent_invoice_due_dates pidd
            on pidd.parent_invoice_id = i.invoice_id
        left join child_invoice_due_dates cidd
            on cidd.invoice_id = i.invoice_id
        left join {{ ref('int_invoice_earliest_processing_status') }} as eps
            on i.invoice_id = eps.invoice_id
        left join saas_fee_service_report sfsr
            on sfsr.invoice_id = i.invoice_id
        left join {{ ref('stg_deel_public__invoice') }} refund
            on i.refund_for = refund.invoice_id

        -- NetX terms
        left join active_organization_payment_terms as aopt
            on aopt.organization_payment_terms_id = i.organization_payment_terms_id
)

select *
from final
