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
        min(iff(ins.is_paid = true and ins.type in ('EOR_DEPOSIT', 'SHIELD_DEPOSIT', 'GP_DEPOSIT_STATEMENT'), ins.paid_at, null))::date
            as first_deposit_date,
        min(iff(ins.is_paid = true and ins.type = 'PAYMENT', ins.paid_at, null))::date as first_payment_date,
        max(iff(ins.is_paid = true and ins.type = 'PAYMENT', ins.paid_at, null))::date as last_payment_date,
        min(ins.first_due_date) as first_due_date
    from {{ ref('base_invoices') }} as ins
        inner join {{ ref('stg_deel_public__teams') }} as dt
            on ins.team_id = dt.team_id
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
    from {{ ref('stg_deel_public_eor__eor_addons') }} as a
        left join analytics.dbt_postgres_rds.dim_team
            on a.client_team_id = dim_team.team_id
    where
        a.addon_type = 'MSA'
        and a.client_signed_at is not null
        and a.deel_signed_at is not null
    group by 1
),

auto_billing_enabled as (
    select distinct organization_id
    from {{ ref('stg_deel_public__auto_billing_configurations') }}
),

legal_entities_active_contracts as (
    select
        t.legal_entity_id, -- revisit: this is pointing directly at source rather than adding this to base_team
        count(distinct cs.contract_id) as active_contracts
    from {{ ref('stg_deel_public__contract') }} as cs
        inner join {{ ref('stg_deel_public__teams') }} as t
            on cs.team_id = t.team_id
    where
        cs.team_id is not null
        and greatest(cs.client_signed_at, cs.contractor_signed_at) <= current_date
        and t.legal_entity_id is not null
        and (cs.client_signed_at is not null and cs.contractor_signed_at is not null) -- contract started
        and cs.contract_id > 0
        and (
            (
                cs.status in
                ('in_progress', 'processing_payment', 'waiting_for_client_payment') -- finished or still 'in_progress'
                and cs.completed_at is null
            )
            or (
                cs.status in ('completed', 'cancelled', 'user_cancelled')
                and cs.completed_at >= current_date
            )
        )
    group by 1
    order by 2 desc
),

organization_country_from_legal_entity_temp1 as (
    select
        le.organization_id,
        le.country_code,
        le.province,
        le.city,
        count(*) as cnt,
        coalesce(sum(leac.active_contracts), 0) as active_contracts
    from {{ ref('stg_deel_public__legal_entities') }} as le
        left join legal_entities_active_contracts as leac
            on le.legal_entity_id = leac.legal_entity_id
    where le.country_code is not null
    group by 1, 2, 3, 4
),

organization_country_from_legal_entity_temp2 as (
    select *
    from
        organization_country_from_legal_entity_temp1
    qualify rank() over (partition by organization_id order by active_contracts desc, country_code asc) = 1
),

organization_country_from_legal_entity as (
    select
        organization_id,
        country_code,
        province,
        city
    from
        organization_country_from_legal_entity_temp2
    qualify row_number() over (partition by organization_id order by cnt desc, country_code asc) = 1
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
        org.has_insights_enabled,
        abe.organization_id is not null as is_auto_billing_enabled,
        iff(
            falpipo.first_deposit_date is null or falpipo.first_payment_date is null,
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
        mfcsd.msa_client_first_signature_timestamp,
        coalesce(ocfle.country_code, 'Unknown') as legal_entity_country_code,
        coalesce(ocfle.province, 'Unknown') as legal_entity_province,
        coalesce(ocfle.city, 'Unknown') as legal_entity_city
    from
        {{ ref('stg_deel_public__organizations') }} as org
        left join first_and_last_paid_invoice_per_org as falpipo
            on org.organization_id = falpipo.organization_id
        left join ea_redlining_enabled_date as ered
            on org.organization_id = ered.organization_id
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
        left join organization_country_from_legal_entity as ocfle
            on org.organization_id = ocfle.organization_id
)

select *
from final
