--fact_client_activity.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"],
    enabled = False
) }}
with contract_flags as (
    select
        contract_oid,
        has_benefits,
        eor_has_work_visa as has_work_visa,
        has_mobility_management_fee_subscription,
        ic_is_premium_active
    from {{ ref('int_contracts') }}
),

active_client_contracts as (
    select
        aca.date,
        --gp contracts don't have the client_id filled where the invoices has, so we are adding a 1 here just to make the joins work
        --and we'll be able to bring the info regarding gp contract counts
        case
            when aca.contract_type_main = 'gp'
                then 1
            else aca.client_profile_id
        end as client_id,
        aca.organization_id,
        -- General contracts count
        count(aca.contract_id) as count_total_contracts_active,
        count(aca.contractor_profile_id) as count_unique_contracts_active,
        count(case when contract.has_benefits = true then aca.contract_oid end) as count_active_contracts_with_benefits,
        count(case when contract.has_work_visa = true then aca.contract_oid end) as count_total_contracts_active_w_work_visa,
        count(case when contract.has_mobility_management_fee_subscription = true then aca.contract_oid end)
            as count_total_contracts_active_w_mob_mgmt_fee_subscription,

        -- IC contracts count
        count(case when aca.contract_type_main = 'ic' then aca.contract_oid end) as count_contractor_contracts_active,
        count(case when aca.contract_type_group = 'milestone' then aca.contract_oid end) as count_milestone_contracts_active,
        count(case when aca.contract_type_group = 'fixed' then aca.contract_oid end) as count_fixed_contracts_active,
        count(case when aca.contract_type_group = 'payg' then aca.contract_oid end) as count_payg_contracts_active,
        count(case when aca.is_shielded then aca.contract_oid end) as count_active_shielded_contracts,
        count(case when contract.ic_is_premium_active = true then aca.contract_oid end) as count_active_premium_contracts,
        count(
            case
                when aca.contract_type_main = 'ic' and date_trunc('month', aca.date) = date_trunc('month', aca.activated_at) then aca.contract_oid
            end
        ) as count_contractor_contracts_active_new,
        count(
            case when aca.is_shielded and date_trunc('month', aca.date) = date_trunc('month', aca.activated_at) then aca.contract_oid end
        ) as count_active_shielded_contracts_new,
        count(
            case
                when
                    contract.ic_is_premium_active = true and date_trunc('month', aca.date) = date_trunc('month', aca.activated_at)
                    then aca.contract_oid
            end
        ) as count_active_premium_contracts_new,

        -- EOR contracts count
        count(case when aca.contract_type_main = 'eor' then aca.contract_oid end) as count_eor_contracts_active,
        count(case when aca.contract_type_main = 'eor' and ec.exclusivity_end > current_date() then aca.contract_oid end)
            as count_exclusive_eor_contracts_active,
        count(case
            when
                aca.contract_type_main = 'eor'
                and (ec.exclusivity_end < current_date() or ec.exclusivity_end is null) then aca.contract_oid
        end) as count_nonexclusive_eor_contracts_active,
        count(case when aca.contract_type_main = 'eor' and eor.eor_type = 'deel' then aca.contract_oid end)
            as count_deel_eor_contracts_active,
        count(case when aca.contract_type_main = 'eor' and eor.eor_type = 'partner' then aca.contract_oid end)
            as count_partner_eor_contracts_active,
        count(case when aca.contract_type_main = 'eor' and eor.eor_type = 'affiliate' then aca.contract_oid end)
            as count_affiliate_eor_contracts_active,
        count(case when aca.contract_type_main = 'eor' and ec.exclusivity_end > aca.date then aca.contract_oid end)
            as count_free_eor_contracts_active,
        count(case when aca.contract_type_main = 'eor' and contract.has_work_visa = true then aca.contract_oid end)
            as count_eor_contracts_active_w_work_visa,
        count(
            case when aca.contract_type_main = 'eor' and contract.has_mobility_management_fee_subscription = true then aca.contract_oid end
        ) as count_eor_contracts_active_w_mob_mgmt_fee_subscription,
        count(
            case
                when aca.contract_type_main = 'eor' and date_trunc('month', aca.date) = date_trunc('month', aca.activated_at) then aca.contract_oid
            end
        ) as count_eor_contracts_active_new,
        count(case when aca.contract_type_main = 'eor' and aca.is_effective then aca.contract_oid end) as count_eor_contracts_effective,
        count(case when aca.contract_type_main = 'eor' and ec.exclusivity_end > current_date() and aca.is_effective then aca.contract_oid end
        ) as count_exclusive_eor_contracts_effective,
        count(
            case
                when
                    aca.contract_type_main = 'eor'
                    and (ec.exclusivity_end < current_date() or ec.exclusivity_end is null)
                    and aca.is_effective
                    then aca.contract_oid
            end
        ) as count_nonexclusive_eor_contracts_effective,

        -- Direct employee contracts
        count(case when aca.contract_type_main = 'hris' then aca.contract_oid end) as count_direct_employee_contracts_active,
        count(case when aca.contract_type_main = 'gp' then aca.contract_oid end) as count_gp_contracts_active,
        count(
            case
                when aca.contract_type_main = 'gp' and date_trunc('month', aca.date) = date_trunc('month', aca.activated_at) then aca.contract_oid
            end
        ) as count_gp_contracts_active_new

    from
        {{ ref('int_contract_activity_daily') }} as aca
        left join contract_flags as contract
            on aca.contract_oid = contract.contract_oid
        left join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on aca.contract_id = ec.contract_id
        left join {{ ref('dim_eors') }} as eor
            on ec.eor_id = eor.eor_id
    where aca.is_active = true
    group by 1, 2, 3
    order by 1, 2
),

active_shield_msas as (
    select
        d.date,
        c.client_profile_id as client_id,
        c.organization_id,
        count(distinct case when c.msa_type = 'shield_msa' then c.msa_contract_id end) as count_shield_msas_active
    from
        {{ ref('dim_date') }} as d
        left join {{ ref('int_contracts') }} as c
            on d.date between greatest(c.msa_client_signed_at, c.msa_deel_signed_at) and coalesce(date(c.expected_end_date), current_date())
    where
        d.date <= current_date()
    group by 1, 2, 3
    order by 1, 2
),

client_invoices_issued_at as (
    select
        date_trunc('day', issued_at) as date,
        --gp contracts don't have the client_id filled where the invoices has, so we are adding a 1 here to all gp invoices
        --so we'll be able to bring the info regarding gp contract counts
        case
            when type in ('GLOBAL_PAYROLL_FEES', 'GP_FUNDING_STATEMENT', 'GP_DEPOSIT', 'GP_DEPOSIT_STATEMENT')
                then 1
            else client_profile_id
        end as client_id,
        organization_id,
        count(*) as count_total_invoices_issued_at,
        sum(case when status in ('processing', 'paid') then 1 else 0 end) as count_total_invoices_issued_at_paid_processing,
        sum(case when status in ('processing', 'paid') then amount_usd else 0 end) as sum_total_invoices_issued_at_usd_paid_processing
    from {{ ref('base_invoices') }}
    where type not in ('REFUND_STATEMENT', 'CREDIT_NOTE')
    group by 1, 2, 3
    order by 1, 2
),

client_invoices_paid_at as (
    select
        date_trunc('day', paid_at) as date,
        --gp contracts don't have the client_id filled where the invoices has, so we are adding a 1 here to all gp invoices
        --so we'll be able to bring the info regarding gp contract counts
        case
            when type in ('GLOBAL_PAYROLL_FEES', 'GP_FUNDING_STATEMENT', 'GP_DEPOSIT', 'GP_DEPOSIT_STATEMENT')
                then 1
            else client_profile_id
        end as client_id,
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
    group by 1, 2, 3
    order by 1, 2
),

first_full_outer as (
    select
        -- Groupings, should only duplicate columns here
        coalesce(acc.date, asm.date) as day,
        coalesce(acc.client_id, asm.client_id) as client_id,
        coalesce(acc.organization_id, asm.organization_id) as organization_id,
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
            else '500+'
        end as client_buckets,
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
        coalesce(asm.count_shield_msas_active, 0) as count_shield_msas_active,
        coalesce(acc.count_active_shielded_contracts, 0) as count_active_shielded_contracts,
        coalesce(acc.count_active_premium_contracts, 0) as count_active_premium_contracts,
        coalesce(acc.count_total_contracts_active_w_work_visa, 0) as count_total_contracts_active_w_work_visa,
        coalesce(acc.count_total_contracts_active_w_mob_mgmt_fee_subscription, 0) as count_total_contracts_active_w_mob_mgmt_fee_subscription,
        coalesce(acc.count_eor_contracts_active_w_work_visa, 0) as count_eor_contracts_active_w_work_visa,
        coalesce(acc.count_eor_contracts_active_w_mob_mgmt_fee_subscription, 0) as count_eor_contracts_active_w_mob_mgmt_fee_subscription,
        coalesce(acc.count_active_contracts_with_benefits, 0) as count_active_contracts_with_benefits,

        -- Contracts effective
        coalesce(acc.count_eor_contracts_effective, 0) as count_eor_contracts_effective,
        coalesce(acc.count_exclusive_eor_contracts_effective, 0) as count_exclusive_eor_contracts_effective,
        coalesce(acc.count_nonexclusive_eor_contracts_effective, 0) as count_nonexclusive_eor_contracts_effective,

        -- New contracts
        coalesce(acc.count_eor_contracts_active_new, 0) as count_eor_contracts_active_new,
        coalesce(acc.count_contractor_contracts_active_new, 0) as count_contractor_contracts_active_new,
        coalesce(acc.count_active_shielded_contracts_new, 0) as count_active_shielded_contracts_new,
        coalesce(acc.count_active_premium_contracts_new, 0) as count_active_premium_contracts_new,
        coalesce(acc.count_gp_contracts_active_new, 0) as count_gp_contracts_active_new

    from
        active_client_contracts as acc
        full outer join active_shield_msas as asm
            on
                acc.date = asm.date
                and acc.client_id = asm.client_id
                and coalesce(acc.organization_id, 0) = coalesce(asm.organization_id, 0)
    order by 1 desc, 2
)

select
        -- Primary key
    {{ dbt_utils.generate_surrogate_key(
        ['coalesce(ffo.day, cip.date)',
         'coalesce(ffo.client_id, cip.client_id)',
         'coalesce(ffo.organization_id, cip.organization_id)']) }}
        as key,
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
    ffo.count_gp_contracts_active_new,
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
from first_full_outer as ffo
    full outer join client_invoices_paid_at as cip
        on ffo.day = cip.date
        -- the ifnull is a quick fix to JOIN when client_id is NULL (e.g. global_payroll contracts where the client has not signed yet)
        and coalesce(ffo.client_id, 0) = coalesce(cip.client_id, 0)
        and coalesce(ffo.organization_id, 0) = coalesce(cip.organization_id, 0)
    left join client_invoices_issued_at as cii
        on ffo.day = cii.date
        -- the ifnull is a quick fix to JOIN when client_id is NULL (e.g. global_payroll contracts where the client has not signed yet)
        and ffo.client_id = cii.client_id
        and ffo.organization_id = cii.organization_id
where coalesce(ffo.client_id, cip.client_id) is not null
