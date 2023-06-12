{{ config(
    materialized = "incremental",
    schema = "base",
    tags = ["hourly", "transform"],
    unique_key = "invoice_id",
    on_schema_change = "append_new_columns",
    post_hook = "delete from {{ this }} where deleted_at is not null"
) }}

{%- if is_incremental() -%}
    {%- set date_query -%}
        select max(valid_from) from {{ this }}
    {% endset %}

    {%- if execute -%}
        {%- set date_result = run_query(date_query) -%}
        {%- set processing_date = date_result.columns[0].values()[0] -%}

        {{ log("Invoice processing date: " ~ processing_date, True) }}
    {% endif %}
{% endif %}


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
    where true
        and netx_status = 'ACTIVE'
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
        invoiceid,
        periodid
    from {{ source('deel_public', 'servicereports') }}
    where type = 'saas_per_contract'
    qualify row_number() over (partition by invoiceid order by periodid desc) = 1
),

-- Parent invoices
invoice_root_ids as (
    -- child invoices
    select
        i.root_invoice_id as parent_invoice_id,
        i.invoice_id
    from {{ active_snapshot('invoices_snapshot') }} i
    where
        i.root_invoice_id is not null
        {% if is_incremental() %}
        and i.dbt_valid_from > '{{ processing_date }}'
        {% endif %}

    union all
    -- get parent id as root_invoice_id incase it has an associated payment_cycle
    select
        i.invoice_id as parent_invoice_id,
        i.invoice_id
    from {{ active_snapshot('invoices_snapshot') }} i
    where
        i.root_invoice_id is null
        {% if is_incremental() %}
        and i.dbt_valid_from > '{{ processing_date }}'
        {% endif %}
),

parent_invoice_due_dates as (
    select
        i.parent_invoice_id,
        min(coalesce(pc.due_at, oc.due)) as first_due_date,
        max(pc.due_at) as last_due_date
    from
        invoice_root_ids i
        left join {{ active_snapshot('invoices_payment_cycles_snapshot') }} ipc
            on ipc.invoice_id = i.invoice_id
        left join {{ active_snapshot('payment_cycle_snapshot') }} pc
            on pc.payment_cycle_id = ipc.payment_cycle_id
        left join {{ active_snapshot('eor_off_cycles_snapshot') }} oc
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
        {{ active_snapshot('invoices_snapshot') }} i
        left join {{ active_snapshot('invoices_payment_cycles_snapshot') }} ipc
            on ipc.invoice_id = i.invoice_id
        left join {{ active_snapshot('payment_cycle_snapshot') }} pc
            on pc.payment_cycle_id = ipc.payment_cycle_id
        left join {{ active_snapshot('eor_off_cycles_snapshot') }} oc
            on oc.invoice_id = i.invoice_id
    where
        i.root_invoice_id is not null
        {% if is_incremental() %}
        and i.dbt_valid_from > '{{ processing_date }}'
        {% endif %}
    group by 1
),

earliest_processing_status as (
    -- this CTE checks the snapshot for invoices to show the first record for an invoice in the processing status
    select
        profile_id,
        invoice_id,
        status,
        updated_at
    from {{ ref('invoices_snapshot') }}
    where status = 'processing'
        and deleted_at is null
        and _fivetran_deleted = false
    qualify ifnull(lag(status) over (partition by invoice_id order by dbt_valid_from), '') != status
    order by 2,1
),

earliest_profile_compliance_review_approved as (
    -- this CTE checks the snapshot for invoices to show the first record for an invoice in the processing status
    select
        id as profile_id,
        compliance_review_confirmed as is_compliance_review_confirmed,
        updated_at
    from {{ ref('deel_public__profile_snapshot') }}
    where is_compliance_review_confirmed = true
        and deleted_at is null
        and _fivetran_deleted = false
    qualify row_number() over (partition by id order by dbt_valid_from) = 1
    order by 2,1
),

-- Flags indicating currency change or amount change higher than 50%

sum_work_invoices as (
        select
        i.invoice_id,
        i.contract_id,
        i.currency as invoice_currency,
        i.status as invoice_status,
        i.issued_at,
        i.paid_at,
        sum(hr.total) as invoice_work_amount
    from
         {{ active_snapshot('invoices_snapshot') }} i
        join {{ active_snapshot('hourly_report_snapshot') }} hr
            on i.invoice_id = hr.invoice_id and hr.type = 'work' and hr.total > 0
    where i.invoice_id > 0
    {% if is_incremental() %}
    and i.dbt_valid_from > '{{ processing_date }}'
    {% endif %}
    group by 1, 2, 3, 4, 5, 6

),

previous_invoices as (
    select
        i.invoice_id,
        i.contract_id,
        i.invoice_work_amount,
        i.invoice_currency,
        i.invoice_status,
        i.issued_at,
        i.paid_at,
        lag(i.invoice_work_amount) over(partition by i.contract_id order by i.issued_at) as previous_invoice_work_amount,
        lag(i.invoice_currency) over(partition by i.contract_id order by i.issued_at) as previous_invoice_currency,
        lag(i.invoice_status) over(partition by i.contract_id order by i.issued_at) as previous_invoice_status,
        lag(i.issued_at) over(partition by i.contract_id order by i.issued_at) as previous_issued_at
    from sum_work_invoices i
    qualify lag(i.invoice_status) over(partition by i.contract_id order by i.issued_at) = 'paid'
),

flags as (
    select
        invoice_id,
        invoice_currency != previous_invoice_currency as flag_currency_changed,
        invoice_work_amount >= previous_invoice_work_amount * 1.5 and invoice_currency = previous_invoice_currency as flag_salary_changed_over_50_pct
    from previous_invoices
),

filtering_invoice_amount_in_updates_after_issued as (           --CTE for Ops Payroll KPI Stakeholder: Maria.Guidoli
    select
        invoice_id,
        amount
    from {{ ref('invoices_snapshot') }}
    where updated_at >= issued_at
    group by 1, 2
),

invoice_amount_was_updated_after_issued as (                    --CTE for Ops Payroll KPI Stakeholder: Maria.Guidoli
    select
        fi.invoice_id,
        (count(fi.amount) - 1) as invoice_amount_modifications_after_issued,
        iff(invoice_amount_modifications_after_issued > 0, true, false) as is_invoice_amount_adjusted_after_issued
    from filtering_invoice_amount_in_updates_after_issued as fi
    group by 1
)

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
    i.payments_transaction_id,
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
    f.flag_currency_changed,
    f.flag_salary_changed_over_50_pct,
    iau.is_invoice_amount_adjusted_after_issued,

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
    ecra.updated_at as first_client_compliance_review_approved_at,
    to_date(sfsr.periodid, 'yyyy-mm') as saas_fee_service_report_period,
    iff(i._fivetran_deleted = true, i._fivetran_synced, i.deleted_at) as deleted_at,
    i.dbt_valid_from as valid_from
from
    {{ ref('invoices_snapshot') }} i
    left join {{ active_snapshot('invoices_snapshot') }} root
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
    left join flags f
        on f.invoice_id = i.invoice_id
    left join earliest_processing_status eps
        on i.invoice_id = eps.invoice_id
    left join earliest_profile_compliance_review_approved ecra
        on i.profile_id = ecra.profile_id
    left join saas_fee_service_report sfsr
        on sfsr.invoiceid = i.invoice_id
    left join {{ active_snapshot('invoices_snapshot') }} refund
        on i.refund_for = refund.invoice_id
    left join invoice_amount_was_updated_after_issued as iau
        on iau.invoice_id = i.invoice_id

    -- NetX terms
    left join active_organization_payment_terms as aopt
        on aopt.organization_payment_terms_id = i.organization_payment_terms_id
where
    i.dbt_valid_to is null
    {% if is_incremental() %}
    and i.dbt_valid_from > '{{ processing_date }}'
    {% endif %}
