{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"]
) }}

-- TODO: Use fact_contract_history as the base for these queries

with active_client_contracts as (
    select 
        d.date,
        c.client_profile_id as client_id,
        c.organization_id,
        sum(case when c.contract_type != 'employee' then 1 else 0 end) as count_total_contracts_active,  -- eor and employee are duplicated
        sum(case when c.contract_type not in ('employee', 'eor', 'shield_msa', 'global_payroll', 'hris_direct_employee') then 1 else 0 end) as count_contractor_contracts_active,
        count(distinct c.contractor_profile_id) as count_unique_contracts_active,
        sum(case when c.contract_type = 'eor' then 1 else 0 end) as count_eor_contracts_active,
        sum(case when c.contract_type = 'global_payroll' then 1 else 0 end) as count_gp_contracts_active,
        sum(case when c.contract_type = 'hris_direct_employee' then 1 else 0 end) as count_direct_employee_contracts_active,
        sum(case when c.contract_type = 'eor' and ec.exclusivity_end > current_date() then 1 else 0 end) as count_exclusive_eor_contracts_active,
        sum(case when c.contract_type = 'eor'
            and (ec.exclusivity_end < current_date() or ec.exclusivity_end is null)
            then 1 else 0 end) as count_nonexclusive_eor_contracts_active,

        sum(case when c.contract_type = 'eor' and eor.eor_type = 'deel' then 1 else 0 end) as count_deel_eor_contracts_active,
        sum(case when c.contract_type = 'eor' and eor.eor_type = 'partner' then 1 else 0 end) as count_partner_eor_contracts_active,
        sum(case when c.contract_type = 'eor' and eor.eor_type = 'affiliate' then 1 else 0 end) as count_affiliate_eor_contracts_active,
        sum(case when c.contract_type = 'eor' and ec.exclusivity_end > d.date then 1 else 0 end) as count_free_eor_contracts_active,

        sum(case when c.contract_type = 'payg_milestones' then 1 else 0 end) as count_milestone_contracts_active,
        sum(case when c.contract_type = 'ongoing_time_based' then 1 else 0 end) as count_fixed_contracts_active,
        sum(case when c.contract_type in ('pay_as_you_go_time_based', 'payg_tasks') then 1 else 0 end) as count_payg_contracts_active,
        sum(case when c.contract_type = 'shield_msa' then 1 else 0 end) as count_shield_msas_active,
        sum(case when c.is_shielded = true then 1 else 0 end) as count_active_shielded_contracts,
        sum(case when c.is_premium = true then 1 else 0 end) as count_active_premium_contracts,
        sum(case when c.has_benefits = true then 1 else 0 end) as count_active_contracts_with_benefits,
        sum(case when c.contract_type != 'employee' and c.has_work_visa = true then 1 else 0 end) as count_total_contracts_active_w_work_visa,
        sum(case when c.contract_type != 'employee' and c.has_mobility_management_fee_subscription then 1 else 0 end) as count_total_contracts_active_w_mob_mgmt_fee_subscription,
        sum(case when c.contract_type = 'eor' and c.has_work_visa then 1 else 0 end) as count_eor_contracts_active_w_work_visa,
        sum(case when c.contract_type = 'eor' and c.has_mobility_management_fee_subscription then 1 else 0 end) as count_eor_contracts_active_w_mob_mgmt_fee_subscription,
        sum(case when date_trunc('month', d.date) = date_trunc('month', greatest(c.client_signed_at, c.contractor_signed_at))
            and c.contract_type = 'eor' then 1 else 0 end) as count_eor_contracts_active_new,
        sum(case when date_trunc('month', d.date) = date_trunc('month', greatest(c.client_signed_at, c.contractor_signed_at))
            and c.contract_type not in ('employee', 'eor', 'shield_msa', 'global_payroll', 'hris_direct_employee') then 1 else 0 end) as count_contractor_contracts_active_new,
        sum(case when date_trunc('month', d.date) = date_trunc('month', greatest(c.client_signed_at, c.contractor_signed_at))
            and c.is_shielded = true then 1 else 0 end) as count_active_shielded_contracts_new,
        sum(case when date_trunc('month', d.date) = date_trunc('month', greatest(c.client_signed_at, c.contractor_signed_at))
            and c.is_premium = true then 1 else 0 end) as count_active_premium_contracts_new


    from 
        {{ ref('dim_date') }} d
        left join {{ ref('fact_contracts') }} c
            on
            case
                when c.contract_type in ('shield_msa', 'global_payroll', 'hris_direct_employee') then
                    c.created_at <= d.date
                    and (c.created_at is not null)
                else
                    greatest(c.client_signed_at, c.contractor_signed_at) <= d.date  -- 'in_progress' from here onwards
                    and (c.client_signed_at is not null and c.contractor_signed_at is not null) -- contract started
            end
            and c.contract_id > 0
            and (
                (c.status in ('in_progress', 'processing_payment', 'waiting_for_client_payment')  -- finished or still 'in_progress'
                    and c.completed_at is null)
                or (c.status in ('completed', 'cancelled', 'user_cancelled')
                    and c.completed_at >= d.date)
                )
        left join {{ active_snapshot('eor_contract_snapshot') }} ec 
            on c.contract_id = ec.contract_id
        left join {{ ref('dim_eors') }} eor
            on eor.eor_id = ec.eor_id
    where 
        d.date <= current_date()
    group by 1,2,3
    order by 1,2
),

active_client_contracts_effective as (
    select 
        d.date,
        c.client_profile_id as client_id,
        c.organization_id,
        sum(case when c.contract_type = 'eor' then 1 else 0 end) as count_eor_contracts_effective,
        sum(case when c.contract_type = 'eor' and ec.exclusivity_end > current_date() then 1 else 0 end) as count_exclusive_eor_contracts_effective,
        sum(case when c.contract_type = 'eor'
            and (ec.exclusivity_end < current_date() or ec.exclusivity_end is null)
            then 1 else 0 end) as count_nonexclusive_eor_contracts_effective
    from 
        {{ ref('dim_date') }} d
        left join {{ ref('fact_contracts') }} c
            on c.effective_date <= d.date  -- effective from
            and (c.client_signed_at is not null and c.contractor_signed_at is not null)  -- contract started
            and c.contract_id > 0
            and (
                (c.status in ('in_progress', 'processing_payment', 'waiting_for_client_payment')  -- finished or still 'in_progress'
                    and c.completed_at is null)
                or (c.status in ('completed', 'cancelled', 'user_cancelled')
                    and c.completed_at >= d.date)
                )
        left join {{ active_snapshot('eor_contract_snapshot') }} ec 
            on c.contract_id = ec.contract_id
    -- no date filter, want everything in future also
    where 
        d.date <= current_date() + interval '3 month'
    group by 1,2,3
    order by 1,2
),

client_invoices_issued_at as (
    select
        date_trunc('day', issued_at) as date,
        client_profile_id as client_id,
        organization_id,
        count(*) as count_total_invoices_issued_at,
        sum(case when status in ('processing', 'paid') then 1 else 0 end) as count_total_invoices_issued_at_paid_processing,
        sum(case when status in ('processing', 'paid') then amount_usd else 0 end) as sum_total_invoices_issued_at_usd_paid_processing
    from {{ ref('base_invoices') }}
    where type not in ('REFUND_STATEMENT', 'CREDIT_NOTE')
    group by 1,2,3
    order by 1,2
),

client_invoices_paid_at as (
    select
        date_trunc('day', paid_at) as date,
        client_profile_id as client_id,
        organization_id,
        count(*) as count_total_invoices_paid_at,
        sum(case 
                when contract_id > 0 and is_parent_invoice = false then 1 
                else 0 
            end) as count_contractor_invoices_paid_at,
        sum(case 
                when contract_id > 0 and is_parent_invoice = false then amount_usd
                else 0 
            end) as sum_contractor_invoices_paid_at_usd,
        sum(case 
                when contract_id > 0 and is_parent_invoice = false and currency != payment_currency then 1
                else 0 
            end) as count_contractor_fx_invoices_paid_at,
        sum(case 
                when contract_id > 0 and is_parent_invoice = false and currency != payment_currency then amount_usd
                else 0 
            end) as sum_contractor_fx_invoices_paid_at_usd,
        sum(case 
                when contract_id < 0 and is_parent_invoice = false then 1 
                else 0 
            end) as count_deel_invoices_paid_at,
        sum(case 
                when contract_id < 0 and is_parent_invoice = false then amount_usd
                else 0 
            end) as sum_deel_invoices_paid_at_usd,
        sum(case 
                when contract_id < 0 and is_parent_invoice = false and currency != payment_currency then 1
                else 0 
            end) as count_deel_fx_invoices_paid_at,
        sum(case 
                when contract_id < 0 and is_parent_invoice = false and currency != payment_currency then amount_usd
                else 0 
            end) as sum_deel_fx_invoices_paid_at_usd,
        sum(case 
                when is_parent_invoice = true then 1 
                else 0 
            end) as count_mass_pay_invoices_paid_at,
        sum(case 
                when is_parent_invoice = true then amount_usd
                else 0 
            end) as sum_mass_pay_invoices_paid_at_usd,
        sum(case 
                when is_parent_invoice = true and currency != payment_currency then 1
                else 0 
            end) as count_mass_pay_fx_invoices_paid_at,
        sum(case 
                when is_parent_invoice = true and currency != payment_currency then amount_usd
                else 0 
            end) as sum_mass_pay_fx_invoices_paid_at_usd
    from {{ ref('base_invoices') }}
    where 
        is_paid = true
        and type not in ('REFUND_STATEMENT', 'CREDIT_NOTE')
    group by 1,2,3
    order by 1,2
),

first_full_outer as (
    select
        -- Groupings, should only duplicate columns here
        coalesce(acc.date, acce.date) as day,
        coalesce(acc.client_id, acce.client_id) as client_id,
        coalesce(acc.organization_id, acce.organization_id) as organization_id,
        case
            when day = last_day(day) and date_trunc('month', day) != date_trunc('month', current_date()) then 1
            when day = current_date() then 1
            else 0
        end as is_month_last_day_or_now,
        -- Contracts
        case
             when coalesce(acc.count_total_contracts_active, 0) = 0 then '0' -- classify 0 and null as 0
             when acc.count_total_contracts_active = 1 then '1'
             when acc.count_total_contracts_active between 2 and 5 then '2-5'
             when acc.count_total_contracts_active between 6 and 10 then '6-10'
             when acc.count_total_contracts_active between 11 and 50 then '11-50'
             when acc.count_total_contracts_active between 51 and 100 then '51-100'
             when acc.count_total_contracts_active between 101 and 200 then '101-200'
             when acc.count_total_contracts_active between 201 and 500 then '201-500'
             else '500+' end as client_buckets,
        coalesce(acc.count_total_contracts_active, 0) as count_total_contracts_active,
        coalesce(acc.count_contractor_contracts_active, 0) as count_contractor_contracts_active,
        coalesce(acc.count_unique_contracts_active, 0) as count_unique_contracts_active,

        coalesce(acc.count_eor_contracts_active, 0) as count_eor_contracts_active,
        coalesce(acc.count_gp_contracts_active, 0) as count_gp_contracts_active,
        coalesce(acc.count_direct_employee_contracts_active, 0) as count_direct_employee_contracts_active,
        coalesce(acc.count_deel_eor_contracts_active, 0) as count_deel_eor_contracts_active,
        coalesce(acc.count_partner_eor_contracts_active, 0) as count_partner_eor_contracts_active,
        coalesce(acc.count_affiliate_eor_contracts_active, 0) as count_affiliate_eor_contracts_active,
        coalesce(acc.count_free_eor_contracts_active, 0) as count_free_eor_contracts_active,

        coalesce(acc.count_exclusive_eor_contracts_active, 0) as count_exclusive_eor_contracts_active,
        coalesce(acc.count_nonexclusive_eor_contracts_active, 0) as count_nonexclusive_eor_contracts_active,

        coalesce(acc.count_milestone_contracts_active, 0) as count_milestone_contracts_active,
        coalesce(acc.count_fixed_contracts_active, 0) as count_fixed_contracts_active,
        coalesce(acc.count_payg_contracts_active, 0) as count_payg_contracts_active,
        coalesce(acc.count_shield_msas_active, 0) as count_shield_msas_active,
        coalesce(acc.count_active_shielded_contracts, 0) as count_active_shielded_contracts,
        coalesce(acc.count_active_premium_contracts, 0) as count_active_premium_contracts,
        coalesce(acc.count_total_contracts_active_w_work_visa, 0) as count_total_contracts_active_w_work_visa,
        coalesce(acc.count_total_contracts_active_w_mob_mgmt_fee_subscription, 0) as count_total_contracts_active_w_mob_mgmt_fee_subscription,
        coalesce(acc.count_eor_contracts_active_w_work_visa, 0) as count_eor_contracts_active_w_work_visa,
        coalesce(acc.count_eor_contracts_active_w_mob_mgmt_fee_subscription, 0) as count_eor_contracts_active_w_mob_mgmt_fee_subscription,
        coalesce(acc.count_active_contracts_with_benefits, 0) as count_active_contracts_with_benefits,

        -- Contracts effective
        coalesce(acce.count_eor_contracts_effective, 0) as count_eor_contracts_effective,
        coalesce(acce.count_exclusive_eor_contracts_effective, 0) as count_exclusive_eor_contracts_effective,
        coalesce(acce.count_nonexclusive_eor_contracts_effective, 0) as count_nonexclusive_eor_contracts_effective,

        -- New contracts
        coalesce(acc.count_eor_contracts_active_new, 0) as count_eor_contracts_active_new,
        coalesce(acc.count_contractor_contracts_active_new, 0) as count_contractor_contracts_active_new,
        coalesce(acc.count_active_shielded_contracts_new, 0) as count_active_shielded_contracts_new,
        coalesce(acc.count_active_premium_contracts_new, 0) as count_active_premium_contracts_new

    from
        active_client_contracts acc
        full outer join active_client_contracts_effective acce
            on acc.date = acce.date
            and acc.client_id = acce.client_id
            and ifnull(acc.organization_id, 0) = ifnull(acce.organization_id, 0)
    order by 1 desc, 2
)

select
    -- Primary key
    {{ dbt_utils.surrogate_key(['coalesce(ffo.day, cip.date)', 'coalesce(ffo.client_id, cip.client_id)', 'coalesce(ffo.organization_id, cip.organization_id)']) }} as key,
    -- Groupings, should only duplicate columns here
    coalesce(ffo.day, cip.date) as day,
    coalesce(ffo.client_id, cip.client_id) as client_id,
    coalesce(ffo.organization_id, cip.organization_id) as organization_id,
    ffo.is_month_last_day_or_now,
    -- Contracts
    ffo.client_buckets,
    ffo.count_total_contracts_active,
    ffo.count_eor_contracts_active,
    ffo.count_deel_eor_contracts_active,
    ffo.count_partner_eor_contracts_active,
    ffo.count_affiliate_eor_contracts_active,
    ffo.count_free_eor_contracts_active,
    ffo.count_contractor_contracts_active,
    ffo.count_direct_employee_contracts_active,
    ffo.count_gp_contracts_active,
    ffo.count_unique_contracts_active,
    ffo.count_exclusive_eor_contracts_active,
    ffo.count_nonexclusive_eor_contracts_active,
    ffo.count_milestone_contracts_active,
    ffo.count_fixed_contracts_active,
    ffo.count_payg_contracts_active,
    ffo.count_shield_msas_active,
    ffo.count_active_shielded_contracts,
    ffo.count_active_premium_contracts,
    ffo.count_total_contracts_active_w_work_visa,
    ffo.count_total_contracts_active_w_mob_mgmt_fee_subscription,
    ffo.count_eor_contracts_active_w_work_visa,
    ffo.count_eor_contracts_active_w_mob_mgmt_fee_subscription,
    ffo.count_active_contracts_with_benefits,
    -- Contracts effective
    ffo.count_eor_contracts_effective,
    ffo.count_exclusive_eor_contracts_effective,
    ffo.count_nonexclusive_eor_contracts_effective,
    -- New Contracts
    ffo.count_eor_contracts_active_new,
    ffo.count_contractor_contracts_active_new,
    ffo.count_active_shielded_contracts_new,
    ffo.count_active_premium_contracts_new,
    -- Invoices
    coalesce(cip.count_total_invoices_paid_at, 0) as count_total_invoices_paid_at,
    coalesce(cip.count_contractor_invoices_paid_at, 0) as count_contractor_invoices_paid_at,
    coalesce(cip.sum_contractor_invoices_paid_at_usd, 0) as sum_contractor_invoices_paid_at_usd,
    coalesce(cip.count_contractor_fx_invoices_paid_at, 0) as count_contractor_fx_invoices_paid_at,
    coalesce(cip.sum_contractor_fx_invoices_paid_at_usd, 0) as sum_contractor_fx_invoices_paid_at_usd,
    coalesce(cip.count_deel_invoices_paid_at, 0) as count_deel_invoices_paid_at,
    coalesce(cip.sum_deel_invoices_paid_at_usd, 0) as sum_deel_invoices_paid_at_usd,
    coalesce(cip.count_deel_fx_invoices_paid_at, 0) as count_deel_fx_invoices_paid_at,
    coalesce(cip.sum_deel_fx_invoices_paid_at_usd, 0) as sum_deel_fx_invoices_paid_at_usd,
    coalesce(cip.count_mass_pay_invoices_paid_at, 0) as count_mass_pay_invoices_paid_at,
    coalesce(cip.sum_mass_pay_invoices_paid_at_usd, 0) as sum_mass_pay_invoices_paid_at_usd,
    coalesce(cip.count_mass_pay_fx_invoices_paid_at, 0) as count_mass_pay_fx_invoices_paid_at,
    coalesce(cip.sum_mass_pay_fx_invoices_paid_at_usd, 0) as sum_mass_pay_fx_invoices_paid_at_usd,
    -- Issued Invoices
    coalesce(cii.count_total_invoices_issued_at, 0) as count_total_invoices_issued_at,
    coalesce(cii.count_total_invoices_issued_at_paid_processing, 0) as count_total_invoices_issued_at_paid_processing,
    coalesce(cii.sum_total_invoices_issued_at_usd_paid_processing, 0) as sum_total_invoices_issued_at_usd_paid_processing  
from first_full_outer ffo
    full outer join client_invoices_paid_at cip
        on ffo.day = cip.date
        -- the ifnull is a quick fix to JOIN when client_id is NULL (e.g. global_payroll contracts where the client has not signed yet)
        and ifnull(ffo.client_id, 0) = ifnull(cip.client_id, 0)
        and ifnull(ffo.organization_id, 0) = ifnull(cip.organization_id, 0)
    left join client_invoices_issued_at cii
        on ffo.day = cii.date
        -- the ifnull is a quick fix to JOIN when client_id is NULL (e.g. global_payroll contracts where the client has not signed yet)
        and ffo.client_id = cii.client_id
        and ffo.organization_id = cii.organization_id
where coalesce(ffo.client_id, cip.client_id) is not null
