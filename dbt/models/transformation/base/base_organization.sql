-- base_organization.sql

{{ config(
    materialized = 'table',
    schema = 'base',
    tags = ['hourly'],
) }}

-- Description:
-- Base table for pulling fields from the organization snapshot.

with first_and_last_paid_invoice_per_org as (
    select
        dt.organization_id,
        min(iff(ins.is_paid = true and ins.type in ('EOR_DEPOSIT', 'SHIELD_DEPOSIT', 'GP_DEPOSIT_STATEMENT'), ins.paid_at, null))::date as first_deposit_date,
        min(iff(ins.is_paid = true and ins.type = 'PAYMENT', ins.paid_at, null))::date as first_payment_date,
        max(iff(ins.is_paid = true and ins.type = 'PAYMENT', ins.paid_at, null))::date as last_payment_date,
        min(ins.first_due_date) as first_due_date
    from {{ ref('base_invoices') }} ins
        join {{ ref('stg_deel_public__teams') }} dt
            on dt.team_id = ins.team_id
    group by 1
),

ea_redlining_enabled_date as (
    select
        organization_id,
        min(updated_at) as ea_redlining_enabled_date
    from
        {{ ref('organizations_snapshot') }}
    where is_ea_redlining_allowed = true
    group by 1
),

org_admins as (
    select
        organization_id,
        listagg(distinct email, ', ') as organization_admin_emails
    from {{ ref('dim_organization_profiles') }}
    where role = 'ORGANIZATION_ADMIN'
    group by 1
),

org_team_managers as (
    select
        organization_id,
        listagg(distinct email, ', ') as team_manager_emails
    from {{ ref('dim_team_profiles') }}
    group by 1
),

active_organization_payment_terms as (
    select
        organization_id,
        organization_payment_terms_id,
        netx_description,
        netx_type,
        netx_status,
        netx_days_until_payment_due
    from {{ ref('stg_deel_public__organization_payment_terms') }}
    where true
        -- Only filter for the currently active payment terms,
        -- it must only return a unique record for each organization
        and netx_status = 'ACTIVE'
        and dbt_valid_to is null
),

msa_first_client_signature_date as (
    select
        dim_team.organization_id,
        min(a.client_signed_at) as msa_client_first_signature_timestamp
    from {{ ref('stg_deel_public_eor__eor_addons') }} a
    left join analytics.dbt_postgres_rds.dim_team
        on dim_team.team_id = a.client_team_id
    where a.addon_type = 'MSA'
        and a.client_signed_at is not null
        and a.deel_signed_at is not null
    group by 1
),

auto_billing_enabled as (
    select distinct organization_id
    from {{ ref('stg_deel_public__auto_billing_configurations') }}
),

final as (
    select
        org.organization_id,
        aopt.organization_payment_terms_id,
        org.created_at,
        org.creator_profile_id,
        org.name,
        org.extracted_legal_company_name as legal_company_name,
        replace(replace(coalesce(org.extracted_legal_company_name, org.name), ',', ''), '.', '') as legal_company_name_clean,
        org.extracted_domain as domain,
        org.type,
        org.financial_poc_full_name,
        org.financial_poc_email,
        aopt.netx_description,
        aopt.netx_type,
        aopt.netx_status,
        aopt.netx_days_until_payment_due,
        org.has_early_invoice_processing,
        org.is_ea_redlining_allowed,
        org.is_ea_review_allowed,
        org.ea_review_default_value,
        org.deel_hr_enabled,
        org.deel_hr_access_status_changed_at,
        org.is_offboarding_fee_waived,
        abe.organization_id is not null as is_auto_billing_enabled,
        iff(falpipo.first_deposit_date is null or falpipo.first_payment_date is null,
            coalesce(falpipo.first_deposit_date, falpipo.first_payment_date),
            least(falpipo.first_deposit_date, falpipo.first_payment_date)
            ) as first_payment_date_including_deposits,
        falpipo.first_due_date,
        falpipo.first_deposit_date,
        falpipo.first_payment_date,
        falpipo.last_payment_date,
        ered.ea_redlining_enabled_date,
        org_admins.organization_admin_emails,
        org_team_managers.team_manager_emails,
        mfcsd.msa_client_first_signature_timestamp
    from
        {{ ref('stg_deel_public__organizations') }} org
        left join first_and_last_paid_invoice_per_org falpipo
            on falpipo.organization_id = org.organization_id
        left join ea_redlining_enabled_date ered
            on ered.organization_id = org.organization_id
        left join org_admins
            on org.organization_id = org_admins.organization_id
        left join org_team_managers
            on org.organization_id = org_team_managers.organization_id
        left join active_organization_payment_terms as aopt
            on org.organization_id = aopt.organization_id
        left join msa_first_client_signature_date as mfcsd
            on org.organization_id = mfcsd.organization_id
        left join auto_billing_enabled as abe
            on org.organization_id = abe.organization_id
)

select *
from final
