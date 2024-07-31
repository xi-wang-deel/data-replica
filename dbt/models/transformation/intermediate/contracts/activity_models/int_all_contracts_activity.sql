-- int_all_contracts_activity

{{ config(
    materialized = 'table',
    schema = 'contracts',
    snowflake_warehouse = 'TRANSFORMING_S',
    tags = ['daily']
) }}

-- todo: change this model to incremental
-- Creating Date Spine
with date_base as (
    select
        date,
        is_month_last_day_or_now,
        is_quarter_last_day_or_now as is_end_of_quarter_or_now
    from {{ ref('dim_date') }}
    where date <= current_date()
),

-- Getting contract activation details
contract_activation_details as (
    select
        c.contract_oid,
        c.contract_id,
        ad.activated_at,
        ad.deactivated_at,
        date(least_ignore_nulls(c.created_at, ad.activated_at)) as custom_start_date,
        date(greatest_ignore_nulls(c.termination_end_date, coalesce(ad.deactivated_at, current_date()))) as custom_end_date
    from {{ ref('int_contracts') }} as c
        left join {{ ref('int_all_contracts_activation_dates') }} as ad
            on c.contract_oid = ad.contract_oid
    where c.contract_type_main is not null
),

-- Getting employment terms
employment_terms as (
    select
        contract_id,
        job_title,
        compensation_rate,
        annualized_compensation_estimated,
        compensation_rate_usd,
        annualized_compensation_estimated_usd,
        effective_from,
        effective_to
    from {{ ref('int_employment_terms_scd') }}
    --where organization_id = 3536  -- todo: ask Marlon to change this to !=
),

-- Invoices belonging to ic contractors
contractor_invoices_paid_at as (
    select
        date_trunc('day', paid_at) as date,
        contractor_profile_id,
        organization_id,
        count(*) as count_total_invoices_paid_at
    from {{ ref('base_invoices') }}
    where
        is_paid = true
        and contractor_profile_id is not null
        and type not in ('REFUND_STATEMENT', 'CREDIT_NOTE')
    group by 1, 2, 3
),

-- Advance eligibility over time
advance_eligibility as (
    select distinct
        contract_id::string as contract_id,
        validity_start_at::date as validity_start_date,
        validity_end_at::date as validity_end_date
    from {{ ref('stg_deel_public__advance_eligibility_intervals') }}
    where
        validity_start_at != validity_end_at
        or validity_end_at is null
),

-- Active eor payrolls
active_eor_payrolls as (
    select distinct
        d.date,
        p.eor_contract_id
    from {{ ref('stg_deel_public__payrolls') }} as p
        inner join {{ ref('dim_date') }} as d
            on d.date between p.start_at and p.ends_at
    where
        p.status in ('completed', 'locked', 'active')
        and p.deleted_at is null
        and p.eor_contract_id is not null
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['c.contract_oid', 'c.contract_id', 'd.date']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        d.is_end_of_quarter_or_now,

        -- IDs
        c.contract_oid,
        c.contract_id,
        contracts.client_profile_id,
        contracts.client_legal_entity_id,
        contracts.worker_profile_id as contractor_profile_id, --todo: keep worker_profile_id naming
        contracts.organization_id,
        contracts.team_id,
        contracts.hris_profile_id,
        cli.last_organization_id, -- todo: pull this from int_contracts table
        eor.eor_id,

        -- Contract Core Info
        contracts.contract_type,
        contracts.contract_type_main,
        contracts.contract_type_group,
        contracts.status,
        contracts.admin_dash_link,
        contracts.job_title_name,
        coalesce(contracts.job_title_name, eor_contracts.job_title) as contract_job_title, -- todo: deprecate this as this is redundant with job_title from employment_terms
        {{ generate_job_title_group('contracts.job_title_name', 'eor_contracts.job_title') }} as job_title_group,
        contracts.country,
        contracts.state,
        contracts.compensation_currency, -- todo: deprecate this as this is redundant with currency from employment_terms
        contracts.business_unit,
        contracts.primary_product_code,
        iff(d.date between date(c.activated_at) and coalesce(date(c.deactivated_at), current_date()), true, false) as is_active,
        iff(contracts.effective_date <= d.date, true, false) as is_effective,
        contracts.is_usp_embedded_contract,

        -- Contract Main Milestones
        coalesce(eor_contracts.late_start_date, eor_contracts.start_date, contracts.effective_date) as start_date,
        d.date = c.activated_at::date as is_new,
        d.date = contracts.start_date as is_first_day_of_work,
        d.date = contracts.end_date as is_last_day_of_work,
        contracts.actual_end_date,
        c.activated_at,
        c.deactivated_at,

        -- Contract IC specific info
        iff(cpm.contract_id is not null, true, false) as is_contract_payable_current_month, -- todo: add ic prefix
        coalesce(
            contracts.contract_type_main = 'ic' and d.date > dateadd(month, 4, cp.last_payment_at) and not cp.is_parent_invoice,
            false
        ) as is_abandoned_ic_contract,
        contracts.ic_has_misclassification_signal,
        contracts.ic_is_paid_outside_of_deel,
        coalesce(ci.count_total_invoices_paid_at, 0) as count_total_invoices_paid_at_per_worker,

        -- Contract EOR specific info
        eor.eor_name,
        eor.eor_legal_name,
        contracts.eor_has_work_visa,
        eor.eor_type,
        et.type as eor_termination_type,
        eor_contracts.employment_country,
        eor_contracts.employment_state,
        iff(p.eor_contract_id is null, false, true) as is_payroll_active,
        eor.is_internal,
        ec.exclusivity_end,

        -- Contract Addons/Features
        contracts.is_shielded,
        iff(premium.contract_id is not null, true, false) as ic_is_premium_active,
        contracts.has_mobility_management_fee_subscription,
        contracts.has_background_check,
        case
            when
                d.date < '2023-10-01'
                and org.legal_entity_country_code not in ('US', 'CA')
                and contracts.contract_type_main not in ('eor', 'ic')
                and contracts.country not in {{ list_bgc_eligible_countries() }}
                then false
            else true
        end as is_background_check_eligible,
        iff(
            advance_eligibility.contract_id is null,
            null,
            iff(contracts.contract_type_main = 'ic' and advance_eligibility.contract_id is not null, true, false)
        ) as ic_is_eligible_for_advance,

        -- Employment Terms
        emp_terms.job_title,
        contracts.is_hourly_compensation, --todo: pull from emp_terms_scd as well
        contracts.compensation_scale, --todo: pull from emp_terms_scd as well
        emp_terms.compensation_rate,
        emp_terms.compensation_rate_usd,
        emp_terms.annualized_compensation_estimated,
        emp_terms.annualized_compensation_estimated_usd,

        -- Payments and Invoices
        contracts.payment_cycle_scale, --todo: pull from payment sources as these are only showing the current scale for all dates
        contracts.payment_cycle_status,
        contracts.latest_hourly_report_reported_at,
        contracts.first_payment_at,
        contracts.last_payment_at,
        contracts.next_payment_due_at,

        -- Worker Fields
        contracts.worker_name,
        contracts.worker_email,
        contracts.worker_country,

        -- Client fields
        contracts.client_name,
        contracts.client_email,
        contracts.client_country,

        -- Organizations -- todo: pull org details from int_contracts
        contracts.company_name,
        coalesce(
            iff(org.billing_country_code = 'Unknown', null, org.billing_country_code),
            iff(org.legal_entity_country_code = 'Unknown', null, org.legal_entity_country_code),
            contracts.country
        ) as hiring_country,
        contracts.company_size_segment,
        contracts.company_segment,
        contracts.industry,
        contracts.org_first_payment_date,
        contracts.deel_hr_access_status_changed_at,

        -- Salesforce Fields
        contracts.account_owner_id,
        contracts.account_id,
        contracts.account_name,
        contracts.account_owner_name,
        contracts.account_csm_segment,
        contracts.csm_name,
        contracts.csm_email,
        contracts.cs_customer_tier,
        contracts.account_owner_manager_name,

        -- Terminations
        d.date = contracts.termination_end_date as is_terminated,
        d.date = contracts.termination_end_date and contracts.is_termination_addressable = true as is_termination_addressable
    from date_base as d
        inner join contract_activation_details as c
            on d.date between date(c.custom_start_date) and date(c.custom_end_date)
        inner join {{ ref('int_contracts') }} as contracts
            on c.contract_oid = contracts.contract_oid
        left join employment_terms as emp_terms
            on
                c.contract_id = emp_terms.contract_id
                and d.date between date(emp_terms.effective_from) and date(emp_terms.effective_to)
        left join {{ ref('int_contract_payment_aggregates') }} as cp
            on c.contract_id = cp.contract_id
        left join contractor_invoices_paid_at as ci
            on
                contracts.worker_profile_id = ci.contractor_profile_id
                and d.date = ci.date
                and coalesce(contracts.organization_id, 0) = coalesce(ci.organization_id, 0)
        left join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on c.contract_id = ec.contract_id
        left join {{ ref('int_eors') }} as eor
            on ec.eor_id = eor.eor_id
        left join {{ ref('int_eor_contracts') }} as eor_contracts
            on c.contract_id = eor_contracts.contract_id
        left join {{ ref('int_eor_termination_flows') }} as et
            on
                eor_contracts.eor_contract_id = et.eor_contract_id
                and et.status != 'CANCELLED'
        left join active_eor_payrolls as p
            on
                eor_contracts.eor_contract_id = p.eor_contract_id
                and d.date = p.date
        left join {{ ref('int_premium_activity') }} as premium
            on
                c.contract_id = premium.contract_id
                and d.date = premium.date
        left join advance_eligibility as advance_eligibility
            on
                c.contract_id::string = advance_eligibility.contract_id
                and (
                    (advance_eligibility.validity_end_date is null and d.date >= advance_eligibility.validity_start_date)
                    or (
                        advance_eligibility.validity_end_date is not null
                        and d.date between advance_eligibility.validity_start_date and advance_eligibility.validity_end_date
                    )
                )
        left join {{ ref('int_contract_payable_monthly') }} as cpm
            on
                c.contract_id = cpm.contract_id
                and date_trunc('month', d.date) = cpm.issued_month
        left join {{ ref('stg_deel_public__background_checks') }} as bc
            on
                c.contract_oid = bc.contract_oid
                and d.date >= bc.created_at
                and contracts.status not in ('completed', 'user_cancelled', 'cancelled')
        left join {{ ref('stg_deel_public__profile') }} as cli -- todo: remove this join
            on contracts.client_profile_id = cli.profile_id
        left join {{ ref('base_organization') }} as org
            on contracts.organization_id = org.organization_id -- todo: remove this join
    where d.date <= current_date
)

select *
from final
