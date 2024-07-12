-- int_all_contracts_activity

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly'],
) }}


with date_base as (
    select
        date,
        case
            when date = last_day(date) and date_trunc('month', date) != date_trunc('month', current_date()) then 1
            when date = current_date() then 1
            else 0
        end as is_month_last_day_or_now
    from {{ ref('dim_date') }}
    where date <= current_date()
),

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
    where organization_id = 3536
),


contract_activation_details as (
    select
        c.contract_oid,
        c.contract_id,
        c.client_profile_id,
        c.client_legal_entity_id,
        c.worker_profile_id as contractor_profile_id,
        c.organization_id,
        c.business_unit,
        c.primary_product_code,
        c.contract_type_main,
        c.contract_type_group,
        c.is_shielded,
        c.is_termination_addressable,
        c.is_usp_embedded_contract,
        eor.is_internal,
        c.has_mobility_management_fee_subscription,
        c.eor_has_work_visa,
        c.effective_date,
        c.termination_end_date,
        c.created_at,
        ad.activated_at,
        ad.deactivated_at,
        c.start_date,
        c.end_date,
        date(least_ignore_nulls(c.created_at, ad.activated_at)) as custom_start_date,
        date(greatest_ignore_nulls(c.termination_end_date, coalesce(ad.deactivated_at, current_date()))) as custom_end_date
    from {{ ref('int_contracts') }} as c
        left join {{ ref('int_all_contracts_activation_dates') }} as ad
            on c.contract_oid = ad.contract_oid
        left join {{ ref('int_eor_contracts') }} as ec
            on c.contract_id = ec.contract_id
        left join {{ ref('stg_deel_public_eor__eors') }} as eor
            on ec.eor_id = eor.eor_id
    where c.contract_type_main is not null
),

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
    order by 1, 2
),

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

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['c.contract_oid', 'c.contract_id', 'd.date']) }} as unique_key,
        d.date,
        c.start_date,
        d.is_month_last_day_or_now,
        c.contract_oid,
        c.contract_id,
        c.client_profile_id,
        c.client_legal_entity_id,
        c.contractor_profile_id,
        c.organization_id,
        coalesce(ci.count_total_invoices_paid_at, 0) as count_total_invoices_paid_at_per_worker,
        c.is_shielded,
        iff(premium.contract_id is not null, true, false) as ic_is_premium_active,
        c.is_usp_embedded_contract,
        c.has_mobility_management_fee_subscription,
        c.eor_has_work_visa,
        c.is_internal,
        iff(c.effective_date <= d.date, true, false) as is_effective,
        iff(
            advance_eligibility.contract_id is null,
            null,
            iff(c.contract_type_main = 'ic' and advance_eligibility.contract_id is not null, true, false)
        ) as ic_is_eligible_for_advance,
        iff(
            d.date between date(c.activated_at)
            and coalesce(date(c.deactivated_at), current_date()), true, false
        ) as is_active,
        d.date = c.activated_at::date as is_new,
        d.date = c.start_date as is_first_day_of_work,
        d.date = c.end_date as is_last_day_of_work,
        d.date = c.termination_end_date as is_terminated,
        d.date = c.termination_end_date and c.is_termination_addressable = true as is_termination_addressable,
        coalesce(
            c.contract_type_main = 'ic' and d.date > dateadd(month, 4, cp.last_payment_at) and not cp.is_parent_invoice,
            false
        ) as is_abandoned_ic_contract,
        c.business_unit,
        c.primary_product_code,
        c.contract_type_main,
        c.contract_type_group,
        emp_terms.job_title,
        emp_terms.compensation_rate,
        emp_terms.annualized_compensation_estimated,
        emp_terms.compensation_rate_usd,
        emp_terms.annualized_compensation_estimated_usd,
        eor.eor_type,
        ec.exclusivity_end,
        c.activated_at,
        c.deactivated_at
    from date_base as d
        inner join contract_activation_details as c
            on d.date between date(c.custom_start_date) and date(c.custom_end_date)
        left join employment_terms as emp_terms
            on
                c.contract_id = emp_terms.contract_id
                and d.date between date(emp_terms.effective_from) and date(emp_terms.effective_to)
        left join {{ ref('int_contract_payment_aggregates') }} as cp
            on c.contract_id = cp.contract_id
        left join contractor_invoices_paid_at as ci
            on
                c.contractor_profile_id = ci.contractor_profile_id
                and d.date = ci.date
                and coalesce(c.organization_id, 0) = coalesce(ci.organization_id, 0)
        left join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on c.contract_id = ec.contract_id
        left join {{ ref('int_eors') }} as eor
            on ec.eor_id = eor.eor_id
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
    where d.date <= current_date
)

select *
from final
