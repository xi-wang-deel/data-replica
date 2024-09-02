-- fact_organization_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'business_control',
    tags = ['weekly']
) }}

-- DO NOT EDIT THIS MODEL. THIS IS A STATIC MODEL WE ARE MAINTAINING FOR BIZ CONTROL PURPOSES

with account_owners as (
    select
        partition_date,
        account_id,
        account_owner_id as owner_id,
        organization_id,
        first_account_owner_id
    from {{ ref('int_salesforce_accounts_daily') }}
),

first_account_owners as (
    -- We need a separate CTE that can be joined on organization_id only, for when revenue date comes before the org's
    -- first partition_date
    select
        organization_id,
        max(first_account_owner_id) as owner_id,
        max(account_id) as account_id
    from account_owners
    group by 1
),

one_owner_per_month_base as (
    select
        date_trunc('month', aoh.partition_date) as month,
        aoh.organization_id,
        aoh.owner_id,
        count(*) as days_owning
    from account_owners as aoh
    group by 1, 2, 3
    order by 1 desc, 2, 3
),

one_owner_per_month as (
    select
        month,
        organization_id,
        owner_id
    from one_owner_per_month_base
    qualify row_number() over (partition by month, organization_id order by days_owning desc) = 1
),

base_revenues as (
    select
        date_trunc('month', r.revenue_date) as date,
        r.organization_id,
        coalesce(a.owner_id::string, fao.owner_id, 'no_owner_found') as account_owner_id,
        max(case
            when r.is_new_company_1mth = true then 'New_Company'
            when r.is_new_company_1mth = false then 'Existing_Company'
            else 'No_Rev_this_Period'
        end) as new_or_existing_company,
        sum(r.revenue_in_usd) as total_revenue,
        sum(case when date_part('day', current_date) >= date_part('day', r.revenue_date) then r.revenue_in_usd end) as total_revenue_mtd,
        sum(case when rs.revenue_category ilike '%fintech%' then r.revenue_in_usd end) as fintech_revenue,
        sum(
            case
                when
                    rs.revenue_category ilike '%fintech%'
                    and date_part('day', current_date) >= date_part('day', r.revenue_date)
                    then r.revenue_in_usd
            end
        ) as fintech_revenue_mtd,
        sum(case when rs.revenue_category = 'EOR' then r.revenue_in_usd end) as eor_revenue,
        sum(case
            when
                rs.revenue_category = 'EOR'
                and date_part('day', current_date) >= date_part('day', r.revenue_date)
                then r.revenue_in_usd
        end) as eor_revenue_mtd,
        sum(case when rs.revenue_category = 'Contractor fees' then r.revenue_in_usd end) as contractor_revenue,
        sum(case
            when
                rs.revenue_category = 'Contractor fees'
                and date_part('day', current_date) >= date_part('day', r.revenue_date)
                then r.revenue_in_usd
        end) as contractor_revenue_mtd,
        sum(case when rs.revenue_category = 'Deel shield' then r.revenue_in_usd end) as shield_revenue,
        sum(case
            when
                rs.revenue_category = 'Deel shield'
                and date_part('day', current_date) >= date_part('day', r.revenue_date)
                then r.revenue_in_usd
        end) as shield_revenue_mtd,
        sum(case when rs.revenue_category = 'Equipment' then r.revenue_in_usd end) as equipment_revenue,
        sum(case
            when
                rs.revenue_category = 'Equipment'
                and date_part('day', current_date) >= date_part('day', r.revenue_date)
                then r.revenue_in_usd
        end) as equipment_revenue_mtd,
        sum(case when rs.revenue_category = 'DPA Agreement' then r.revenue_in_usd end) as dpa_revenue,
        sum(case
            when
                rs.revenue_category = 'DPA Agreement'
                and date_part('day', current_date) >= date_part('day', r.revenue_date)
                then r.revenue_in_usd
        end) as dpa_revenue_mtd,
        sum(case when rs.revenue_category = 'Premium' then r.revenue_in_usd end) as premium_revenue,
        sum(case
            when
                rs.revenue_category = 'Premium'
                and date_part('day', current_date) >= date_part('day', r.revenue_date)
                then r.revenue_in_usd
        end) as premium_revenue_mtd,
        sum(case
            when
                rs.revenue_category not ilike '%fintech%'
                and rs.revenue_category != 'EOR'
                and rs.revenue_category != 'Contractor fees'
                and rs.revenue_category != 'Deel shield'
                and rs.revenue_category != 'Equipment'
                and rs.revenue_category != 'DPA Agreement'
                and rs.revenue_category != 'Premium'
                then r.revenue_in_usd
        end) as other_revenue,
        sum(case
            when
                rs.revenue_category not ilike '%fintech%'
                and rs.revenue_category != 'EOR'
                and rs.revenue_category != 'Contractor fees'
                and rs.revenue_category != 'Deel shield'
                and rs.revenue_category != 'Equipment'
                and rs.revenue_category != 'DPA Agreement'
                and rs.revenue_category != 'Premium'
                and date_part('day', current_date) >= date_part('day', r.revenue_date)
                then r.revenue_in_usd
        end) as other_revenue_mtd
    from
        {{ ref('fact_revenues') }} as r --analytics.dbt_revenue.fact_revenues r
        left join {{ ref('dim_revenue_stream') }} as rs --analytics.dbt_revenue.dim_revenue_stream rs
            on r.revenue_stream_id = rs.revenue_stream_id
        left join one_owner_per_month as a
            on
                r.organization_id = a.organization_id
                and date_trunc('month', r.revenue_date) = a.month
        left join first_account_owners as fao
            on r.organization_id = fao.organization_id
    group by 1, 2, 3
    order by 1, 2
),

one_off_setup_fees as (
    select distinct i.invoice_id
    from {{ ref('base_invoices') }} as i
        inner join {{ ref('fact_hourly_report') }} as hr
            on
                i.invoice_id = hr.invoice_id
                and hr.type = 'setup_fee'
                and hr.description = 'Contract duration shorter than 6 months'
),

-- first taking all invoices to mark contracts as new or existing
base_contract_invoices as (
    select
        i.invoice_id,
        i.contract_id,
        coalesce(i.team_id, c.team_id) as team_id,
        i.is_parent_invoice,
        date_trunc(
            'day',
            iff(
                c.contract_type = 'eor' or t.name like '%Deel Shield%' or t.is_deel_shield = true,
                i.issued_at,
                i.issued_at
            )
        ) as combined_paid_at, -- DTSD-87 - EOR revenues are based on the issue date, contracts active also have to be the same
        case
            when
                date_trunc('month', first_value(combined_paid_at) over (partition by i.contract_id order by combined_paid_at))
                = date_trunc('month', combined_paid_at)
                then 'New_Contract'
            when
                date_trunc('month', first_value(combined_paid_at) over (partition by i.contract_id order by combined_paid_at))
                != date_trunc('month', combined_paid_at)
                then 'Existing Contract'
            else 'Error'
        end as new_or_existing_contract
    from {{ ref('base_invoices') }} as i
        left join {{ ref('stg_deel_public__contract') }} as c
            on i.contract_id = c.contract_id
        left join {{ ref('stg_deel_public__teams') }} as t
            on t.team_id = coalesce(i.team_id, c.team_id)
        left join {{ ref('broken_invoices_feb23_dr7510') }} as binv
            on i.invoice_id = binv.invoice_id
        left join one_off_setup_fees as oosf
            on i.invoice_id = oosf.invoice_id
    where
        iff(
            c.contract_type = 'eor' or t.name like '%Deel Shield%' or t.is_deel_shield = true,
            i.status in ('pending', 'preprocessing', 'processing', 'paid', 'open'),
            (
                (i.status = 'processing' and i.paid_at is not null)
                or i.is_paid = true
                or (binv.invoice_id is not null and i.status in ('pending', 'processing', 'paid'))
            )
        ) -- contractors revenue we recognise once invoice goes into processing state, so we have to be consistent here too
        and i.type not in ('EOR_DEPOSIT', 'SHIELD_DEPOSIT', 'REFUND_STATEMENT', 'CREDIT_NOTE')
        and combined_paid_at is not null
        and oosf.invoice_id is null --exclude setup fees for old contracts
),

-- payable contracts based on invoice
base_contracts as (
    select
        date_trunc('month', i.combined_paid_at) as date,
        t.organization_id as organization_id,
        coalesce(a.owner_id::string, fao.owner_id, 'no_owner_found') as account_owner_id,
        count(*) as total_invoices_paid,
        -- TOTAL ACTIVE LOGIC
        count(distinct case when i.contract_id > 0 then i.contract_id end) as total_contracts_payable,

        count(distinct case when c.contract_type = 'eor' and i.contract_id > 0 and scs.contract_id is null then i.contract_id end)
            as total_eor_contracts_payable,
        count(
            distinct case
                when
                    c.contract_type = 'eor'
                    and eor.eor_type = 'deel'
                    and (
                        date_trunc('month', fec.exclusivity_end) <= date_trunc('month', i.combined_paid_at)
                        or fec.exclusivity_end is null
                    )
                    and i.contract_id > 0
                    and scs.contract_id is null
                    then i.contract_id
            end
        ) as deel_eor_contracts_payable,
        count(
            distinct case
                when c.contract_type = 'eor' and eor.eor_type = 'partner' and i.contract_id > 0 and scs.contract_id is null then i.contract_id
            end
        ) as partner_eor_contracts_payable,
        count(
            distinct case
                when c.contract_type = 'eor' and eor.eor_type = 'affiliate' and i.contract_id > 0 and scs.contract_id is null then i.contract_id
            end
        ) as affiliate_eor_contracts_payable,
        count(
            distinct case
                when
                    c.contract_type = 'eor'
                    and date_trunc('month', fec.exclusivity_end) > date_trunc('month', i.combined_paid_at)
                    and i.contract_id > 0
                    and scs.contract_id is null
                    then i.contract_id
            end
        ) as free_eor_contracts_payable,
        count(
            distinct case
                when
                    c.contract_type in ('payg_milestones', 'ongoing_time_based', 'pay_as_you_go_time_based', 'payg_tasks')
                    and i.contract_id > 0
                    and scs.contract_id is null
                    then i.contract_id
            end
        ) as contractor_contracts_payable,
        count(
            distinct case
                when (t.name like '%Deel Shield%' or t.is_deel_shield = true or scs.contract_id is not null) and i.contract_id > 0 then i.contract_id
            end
        ) as shield_contracts_payable,
        -- TOTAL ACTIVE MTD LOGIC
        count(
            distinct case
                when
                    i.contract_id > 0 and i.is_parent_invoice = false and date_part('day', current_date) >= date_part('day', i.combined_paid_at)
                    then i.contract_id
            end
        ) as total_contracts_payable_mtd,

        count(
            distinct case
                when
                    c.contract_type = 'eor'
                    and i.contract_id > 0
                    and i.is_parent_invoice = false
                    and scs.contract_id is null
                    and date_part('day', current_date) >= date_part('day', i.combined_paid_at)
                    then i.contract_id
            end
        ) as total_eor_contracts_payable_mtd,
        count(
            distinct case
                when
                    c.contract_type = 'eor'
                    and eor.eor_type = 'deel'
                    and (
                        date_trunc('month', fec.exclusivity_end) <= date_trunc('month', i.combined_paid_at)
                        or fec.exclusivity_end is null
                    )
                    and i.contract_id > 0
                    and i.is_parent_invoice = false
                    and scs.contract_id is null
                    and date_part('day', current_date) >= date_part('day', i.combined_paid_at)
                    then i.contract_id
            end
        ) as deel_eor_contracts_payable_mtd,
        count(
            distinct case
                when
                    c.contract_type = 'eor'
                    and eor.eor_type = 'partner'
                    and i.contract_id > 0
                    and i.is_parent_invoice = false
                    and scs.contract_id is null
                    and date_part('day', current_date) >= date_part('day', i.combined_paid_at)
                    then i.contract_id
            end
        ) as partner_eor_contracts_payable_mtd,
        count(
            distinct case
                when
                    c.contract_type = 'eor'
                    and eor.eor_type = 'affiliate'
                    and i.contract_id > 0
                    and i.is_parent_invoice = false
                    and scs.contract_id is null
                    and date_part('day', current_date) >= date_part('day', i.combined_paid_at)
                    then i.contract_id
            end
        ) as affiliate_eor_contracts_payable_mtd,
        count(
            distinct case
                when
                    c.contract_type = 'eor'
                    and date_trunc('month', fec.exclusivity_end) > date_trunc('month', i.combined_paid_at)
                    and i.contract_id > 0
                    and i.is_parent_invoice = false
                    and scs.contract_id is null
                    and date_part('day', current_date) >= date_part('day', i.combined_paid_at)
                    then i.contract_id
            end
        ) as free_eor_contracts_payable_mtd,
        count(
            distinct case
                when
                    c.contract_type in ('payg_milestones', 'ongoing_time_based', 'pay_as_you_go_time_based', 'payg_tasks')
                    and i.contract_id > 0
                    and i.is_parent_invoice = false
                    and scs.contract_id is null
                    and date_part('day', current_date) >= date_part('day', i.combined_paid_at)
                    then i.contract_id
            end
        ) as contractor_contracts_payable_mtd,
        count(
            distinct case
                when
                    (t.name like '%Deel Shield%' or t.is_deel_shield = true or scs.contract_id is not null)
                    and i.contract_id > 0
                    and i.is_parent_invoice = false
                    and date_part('day', current_date) >= date_part('day', i.combined_paid_at)
                    then i.contract_id
            end
        ) as shield_contracts_payable_mtd,
        -- NET NEW LOGIC
        count(
            distinct case
                when
                    i.contract_id > 0
                    and i.is_parent_invoice = false
                    and i.new_or_existing_contract = 'New_Contract'
                    then i.contract_id
            end
        ) as new_total_contracts_payable,
        count(
            distinct case
                when
                    c.contract_type = 'eor'
                    and i.contract_id > 0
                    and i.is_parent_invoice = false
                    and scs.contract_id is null
                    and i.new_or_existing_contract = 'New_Contract'
                    then i.contract_id
            end
        ) as new_total_eor_contracts_payable,
        count(
            distinct case
                when
                    c.contract_type = 'eor'
                    and eor.eor_type = 'deel'
                    and (
                        date_trunc('month', fec.exclusivity_end) <= i.combined_paid_at
                        or date_trunc('month', fec.exclusivity_end) is null
                    )
                    and i.contract_id > 0
                    and i.is_parent_invoice = false
                    and scs.contract_id is null
                    and i.new_or_existing_contract = 'New_Contract'
                    then i.contract_id
            end
        ) as new_deel_eor_contracts_payable,
        count(
            distinct case
                when
                    c.contract_type = 'eor'
                    and eor.eor_type = 'partner'
                    and i.contract_id > 0
                    and i.is_parent_invoice = false
                    and scs.contract_id is null
                    and i.new_or_existing_contract = 'New_Contract'
                    then i.contract_id
            end
        ) as new_partner_eor_contracts_payable,
        count(
            distinct case
                when
                    c.contract_type = 'eor'
                    and eor.eor_type = 'affiliate'
                    and i.contract_id > 0
                    and i.is_parent_invoice = false
                    and scs.contract_id is null
                    and i.new_or_existing_contract = 'New_Contract'
                    then i.contract_id
            end
        ) as new_affiliate_eor_contracts_payable,
        count(
            distinct case
                when
                    c.contract_type = 'eor'
                    and date_trunc('month', fec.exclusivity_end) > date_trunc('month', i.combined_paid_at)
                    and i.contract_id > 0
                    and i.is_parent_invoice = false
                    and scs.contract_id is null
                    and i.new_or_existing_contract = 'New_Contract'
                    then i.contract_id
            end
        ) as new_free_eor_contracts_payable,
        count(
            distinct case
                when
                    c.contract_type in ('payg_milestones', 'ongoing_time_based', 'pay_as_you_go_time_based', 'payg_tasks')
                    and i.contract_id > 0
                    and i.is_parent_invoice = false
                    and scs.contract_id is null
                    and i.new_or_existing_contract = 'New_Contract'
                    then i.contract_id
            end
        ) as new_contractor_contracts_payable,
        count(
            distinct case
                when (
                    t.name like '%Deel Shield%'
                    or t.is_deel_shield = true
                    or scs.contract_id is not null
                )
                and i.contract_id > 0
                and i.is_parent_invoice = false
                and i.new_or_existing_contract = 'New_Contract'
                    then i.contract_id
            end
        ) as new_shield_contracts_payable,
        -- NET NEW MTD LOGIC
        count(
            distinct case
                when
                    i.contract_id > 0
                    and i.is_parent_invoice = false
                    and i.new_or_existing_contract = 'New_Contract'
                    and date_part('day', current_date) >= date_part('day', i.combined_paid_at)
                    then i.contract_id
            end
        ) as new_total_contracts_payable_mtd,
        count(
            distinct case
                when
                    c.contract_type = 'eor'
                    and i.contract_id > 0
                    and i.is_parent_invoice = false
                    and scs.contract_id is null
                    and i.new_or_existing_contract = 'New_Contract'
                    and date_part('day', current_date) >= date_part('day', i.combined_paid_at)
                    then i.contract_id
            end
        ) as new_total_eor_contracts_payable_mtd,
        count(
            distinct case
                when
                    c.contract_type = 'eor'
                    and eor.eor_type = 'deel'
                    and (
                        date_trunc('month', fec.exclusivity_end) <= i.combined_paid_at
                        or date_trunc('month', fec.exclusivity_end) is null
                    )
                    and i.contract_id > 0
                    and i.is_parent_invoice = false
                    and scs.contract_id is null
                    and i.new_or_existing_contract = 'New_Contract'
                    and date_part('day', current_date) >= date_part('day', i.combined_paid_at)
                    then i.contract_id
            end
        ) as new_deel_eor_contracts_payable_mtd,
        count(
            distinct case
                when
                    c.contract_type = 'eor'
                    and eor.eor_type = 'partner'
                    and i.contract_id > 0
                    and i.is_parent_invoice = false
                    and scs.contract_id is null
                    and i.new_or_existing_contract = 'New_Contract'
                    and date_part('day', current_date) >= date_part('day', i.combined_paid_at)
                    then i.contract_id
            end
        ) as new_partner_eor_contracts_payable_mtd,
        count(
            distinct case
                when
                    c.contract_type = 'eor'
                    and eor.eor_type = 'affiliate'
                    and i.contract_id > 0
                    and i.is_parent_invoice = false
                    and scs.contract_id is null
                    and i.new_or_existing_contract = 'New_Contract'
                    and date_part('day', current_date) >= date_part('day', i.combined_paid_at)
                    then i.contract_id
            end
        ) as new_affiliate_eor_contracts_payable_mtd,
        count(
            distinct case
                when
                    c.contract_type = 'eor'
                    and date_trunc('month', fec.exclusivity_end) > date_trunc('month', i.combined_paid_at)
                    and i.contract_id > 0
                    and i.is_parent_invoice = false
                    and scs.contract_id is null
                    and i.new_or_existing_contract = 'New_Contract'
                    and date_part('day', current_date) >= date_part('day', i.combined_paid_at)
                    then i.contract_id
            end
        ) as new_free_eor_contracts_payable_mtd,
        count(
            distinct case
                when
                    c.contract_type in ('payg_milestones', 'ongoing_time_based', 'pay_as_you_go_time_based', 'payg_tasks')
                    and i.contract_id > 0
                    and i.is_parent_invoice = false
                    and scs.contract_id is null
                    and i.new_or_existing_contract = 'New_Contract'
                    and date_part('day', current_date) >= date_part('day', i.combined_paid_at)
                    then i.contract_id
            end
        ) as new_contractor_contracts_payable_mtd,
        count(
            distinct case
                when (
                    t.name like '%Deel Shield%'
                    or t.is_deel_shield = true
                    or scs.contract_id is not null
                )
                and i.contract_id > 0
                and i.is_parent_invoice = false
                and i.new_or_existing_contract = 'New_Contract'
                and date_part('day', current_date) >= date_part('day', i.combined_paid_at)
                    then i.contract_id
            end
        ) as new_shield_contracts_payable_mtd
    from base_contract_invoices as i
        left join {{ ref('stg_deel_public__contract') }} as c
            on i.contract_id = c.contract_id
        left join {{ ref('int_eor_contracts') }} as fec
            on i.contract_id = fec.contract_id
        left join {{ ref('dim_eors') }} as eor
            on fec.eor_id = eor.eor_id
        left join {{ ref('stg_deel_public__teams') }} as t
            on i.team_id = t.team_id
        left join {{ ref('stg_deel_public__shield_contracts') }} as scs
            on c.contract_id = scs.contract_id
        left join one_owner_per_month as a
            on
                t.organization_id = a.organization_id
                and a.month = date_trunc('month', i.combined_paid_at)
        left join first_account_owners as fao
            on t.organization_id = fao.organization_id
    group by 1, 2, 3
    order by 1, 2
),

base_invoices_paid_at as (
    select
        date_trunc('month', i.paid_at) as date,
        te.organization_id,
        coalesce(a.owner_id::string, fao.owner_id, 'no_owner_found') as account_owner_id,
        count(*) as count_total_invoices_paid_at,
        sum(case
            when i.contract_id > 0 and i.is_parent_invoice = false then 1
            else 0
        end) as count_contractor_invoices_paid_at,
        sum(case
            when i.contract_id > 0 and i.is_parent_invoice = false then i.amount_usd
            else 0
        end) as sum_contractor_invoices_paid_at_usd,
        sum(case
            when i.contract_id > 0 and i.is_parent_invoice = false and i.currency != i.payment_currency then 1
            else 0
        end) as count_contractor_fx_invoices_paid_at,
        sum(case
            when i.contract_id > 0 and i.is_parent_invoice = false and i.currency != i.payment_currency then i.amount_usd
            else 0
        end) as sum_contractor_fx_invoices_paid_at_usd,
        sum(case
            when i.contract_id < 0 and i.is_parent_invoice = false then 1
            else 0
        end) as count_deel_invoices_paid_at,
        sum(case
            when i.contract_id < 0 and i.is_parent_invoice = false then i.amount_usd
            else 0
        end) as sum_deel_invoices_paid_at_usd,
        sum(case
            when i.contract_id < 0 and i.is_parent_invoice = false and i.currency != i.payment_currency then 1
            else 0
        end) as count_deel_fx_invoices_paid_at,
        sum(case
            when i.contract_id < 0 and i.is_parent_invoice = false and i.currency != i.payment_currency then i.amount_usd
            else 0
        end) as sum_deel_fx_invoices_paid_at_usd,
        sum(case
            when i.is_parent_invoice = true then 1
            else 0
        end) as count_mass_pay_invoices_paid_at,
        sum(case
            when i.is_parent_invoice = true then i.amount_usd
            else 0
        end) as sum_mass_pay_invoices_paid_at_usd,
        sum(case
            when i.is_parent_invoice = true and i.currency != i.payment_currency then 1
            else 0
        end) as count_mass_pay_fx_invoices_paid_at,
        sum(case
            when i.is_parent_invoice = true and i.currency != i.payment_currency then i.amount_usd
            else 0
        end) as sum_mass_pay_fx_invoices_paid_at_usd
    from
        {{ ref('base_invoices') }} as i
        left join {{ ref('stg_deel_public__teams') }} as te
            on i.team_id = te.team_id
        left join one_owner_per_month as a
            on
                te.organization_id = a.organization_id
                and a.month = date_trunc('month', i.paid_at)
        left join first_account_owners as fao
            on te.organization_id = fao.organization_id
    where
        i.is_paid = true
        and i.type not in ('REFUND_STATEMENT', 'CREDIT_NOTE')
    group by 1, 2, 3
    order by 1, 2
),

first_full_outer as (
    select
        -- Groupings, should only duplicate columns here
        coalesce(bc.date, br.date) as date,
        coalesce(bc.organization_id, br.organization_id) as organization_id,
        coalesce(bc.account_owner_id, br.account_owner_id) as account_owner_id,
        -- Contracts
        coalesce(br.new_or_existing_company, 'No_Rev_this_Period') as new_or_existing_company,
        coalesce(bc.total_invoices_paid, 0) as total_invoices_paid,
        -- payable contracts
        coalesce(bc.total_contracts_payable, 0) as total_contracts_payable,
        coalesce(bc.total_eor_contracts_payable, 0) as total_eor_contracts_payable,
        coalesce(bc.deel_eor_contracts_payable, 0) as deel_eor_contracts_payable,
        coalesce(bc.partner_eor_contracts_payable, 0) as partner_eor_contracts_payable,
        coalesce(bc.affiliate_eor_contracts_payable, 0) as affiliate_eor_contracts_payable,
        coalesce(bc.free_eor_contracts_payable, 0) as free_eor_contracts_payable,
        coalesce(bc.contractor_contracts_payable, 0) as contractor_contracts_payable,
        coalesce(bc.shield_contracts_payable, 0) as shield_contracts_payable,
        -- all active mtd
        coalesce(bc.total_contracts_payable_mtd, 0) as total_contracts_payable_mtd,
        coalesce(bc.total_eor_contracts_payable_mtd, 0) as total_eor_contracts_payable_mtd,
        coalesce(bc.deel_eor_contracts_payable_mtd, 0) as deel_eor_contracts_payable_mtd,
        coalesce(bc.partner_eor_contracts_payable_mtd, 0) as partner_eor_contracts_payable_mtd,
        coalesce(bc.affiliate_eor_contracts_payable_mtd, 0) as affiliate_eor_contracts_payable_mtd,
        coalesce(bc.free_eor_contracts_payable_mtd, 0) as free_eor_contracts_payable_mtd,
        coalesce(bc.contractor_contracts_payable_mtd, 0) as contractor_contracts_payable_mtd,
        coalesce(bc.shield_contracts_payable_mtd, 0) as shield_contracts_payable_mtd,
        -- new active
        coalesce(bc.new_total_contracts_payable, 0) as new_total_contracts_payable,
        coalesce(bc.new_total_eor_contracts_payable, 0) as new_total_eor_contracts_payable,
        coalesce(bc.new_deel_eor_contracts_payable, 0) as new_deel_eor_contracts_payable,
        coalesce(bc.new_partner_eor_contracts_payable, 0) as new_partner_eor_contracts_payable,
        coalesce(bc.new_affiliate_eor_contracts_payable, 0) as new_affiliate_eor_contracts_payable,
        coalesce(bc.new_free_eor_contracts_payable, 0) as new_free_eor_contracts_payable,
        coalesce(bc.new_contractor_contracts_payable, 0) as new_contractor_contracts_payable,
        coalesce(bc.new_shield_contracts_payable, 0) as new_shield_contracts_payable,
        -- new active mtd
        coalesce(bc.new_total_contracts_payable_mtd, 0) as new_total_contracts_payable_mtd,
        coalesce(bc.new_total_eor_contracts_payable_mtd, 0) as new_total_eor_contracts_payable_mtd,
        coalesce(bc.new_deel_eor_contracts_payable_mtd, 0) as new_deel_eor_contracts_payable_mtd,
        coalesce(bc.new_partner_eor_contracts_payable_mtd, 0) as new_partner_eor_contracts_payable_mtd,
        coalesce(bc.new_affiliate_eor_contracts_payable_mtd, 0) as new_affiliate_eor_contracts_payable_mtd,
        coalesce(bc.new_free_eor_contracts_payable_mtd, 0) as new_free_eor_contracts_payable_mtd,
        coalesce(bc.new_contractor_contracts_payable_mtd, 0) as new_contractor_contracts_payable_mtd,
        coalesce(bc.new_shield_contracts_payable_mtd, 0) as new_shield_contracts_payable_mtd,
        -- Revenues
        coalesce(round(br.total_revenue, 2), 0) as total_revenue,
        coalesce(round(br.total_revenue_mtd, 2), 0) as total_revenue_mtd,
        coalesce(round(br.fintech_revenue, 2), 0) as fintech_revenue,
        coalesce(round(br.fintech_revenue_mtd, 2), 0) as fintech_revenue_mtd,
        coalesce(round(br.eor_revenue, 2), 0) as eor_revenue,
        coalesce(round(br.eor_revenue_mtd, 2), 0) as eor_revenue_mtd,
        coalesce(round(br.contractor_revenue, 2), 0) as contractor_revenue,
        coalesce(round(br.contractor_revenue_mtd, 2), 0) as contractor_revenue_mtd,
        coalesce(round(br.shield_revenue, 2), 0) as shield_revenue,
        coalesce(round(br.shield_revenue_mtd, 2), 0) as shield_revenue_mtd,
        coalesce(round(br.equipment_revenue, 2), 0) as equipment_revenue,
        coalesce(round(br.equipment_revenue_mtd, 2), 0) as equipment_revenue_mtd,
        coalesce(round(br.dpa_revenue, 2), 0) as dpa_revenue,
        coalesce(round(br.dpa_revenue_mtd, 2), 0) as dpa_revenue_mtd,
        coalesce(round(br.premium_revenue, 2), 0) as premium_revenue,
        coalesce(round(br.premium_revenue_mtd, 2), 0) as premium_revenue_mtd,
        coalesce(round(br.other_revenue, 2), 0) as other_revenue,
        coalesce(round(br.other_revenue_mtd, 2), 0) as other_revenue_mtd
    from
        base_contracts as bc
        full outer join base_revenues as br
            on
                bc.date = br.date
                and bc.organization_id = br.organization_id
                and bc.account_owner_id = br.account_owner_id
),

active_contracts_input as (
    select
        ca.organization_id,
        date_trunc('month', ca.date) as date,
        coalesce(a.owner_id::string, fao.owner_id, 'no_owner_found') as account_owner_id,
        count(ca.contract_oid) as total_contracts_active,
        count(case when ca.contract_type_main = 'ic' then ca.contract_oid end) as contractor_contracts_active,
        count(case when ca.contract_type_main = 'eor' then ca.contract_oid end) as total_eor_contracts_active,
        count(case when ca.contract_type_main = 'eor' and ca.eor_type = 'deel' then ca.contract_oid end) as deel_eor_contracts_active,
        count(case when ca.contract_type_main = 'eor' and ca.eor_type = 'affiliate' then ca.contract_oid end) as affiliate_eor_contracts_active,
        count(case when ca.contract_type_main = 'eor' and ca.eor_type = 'partner' then ca.contract_oid end) as partner_eor_contracts_active,
        count(case when ca.contract_type_main = 'eor' and ca.exclusivity_end > date then ca.contract_oid end) as free_eor_contracts_active,
        count(case when ca.contract_type_main = 'ic' and ca.is_shielded then ca.contract_oid end) as shield_contracts_active,
        count(case when ca.eor_has_work_visa = true then ca.contract_oid end) as total_contracts_w_work_visa_active,
        count(case when ca.has_mobility_management_fee_subscription = true then ca.contract_oid end)
            as total_contracts_w_mob_mgmt_fee_subscription_active,
        count(case when ca.contract_type_main = 'eor' and ca.eor_has_work_visa = true then ca.contract_oid end) as eor_contracts_w_work_visa_active,
        count(
            case when ca.contract_type_main = 'eor' and ca.has_mobility_management_fee_subscription = true then ca.contract_oid end
        ) as eor_contracts_w_mob_mgmt_fee_subscription_active

    from
        {{ ref('int_all_contracts_activity') }} as ca
        left join one_owner_per_month as a
            on
                ca.organization_id = a.organization_id
                and date_trunc('month', ca.date) = a.month
        left join first_account_owners as fao
            on ca.organization_id = fao.organization_id
    where
        ca.is_month_last_day_or_now = 1
        and ca.is_active_on_date
    group by 1, 2, 3
    order by 1, 2
),


final as (
-- second full outer
    select
        coalesce(ffo.date, bipa.date, aci.date) as date,
        coalesce(ffo.organization_id, bipa.organization_id, aci.organization_id) as organization_id,
        coalesce(ffo.account_owner_id, bipa.account_owner_id, aci.account_owner_id) as account_owner_id,
        iff(sum(ffo.total_eor_contracts_payable) over (
            partition by coalesce(ffo.organization_id, bipa.organization_id, aci.organization_id)
        ) > 0, true, false)
            as ever_had_eor_contracts_payable,
        iff(sum(ffo.contractor_contracts_payable) over (
            partition by coalesce(ffo.organization_id, bipa.organization_id, aci.organization_id)
        ) > 0, true, false)
            as ever_had_contractor_contracts_payable,
        ffo.new_or_existing_company,
        ffo.total_invoices_paid,
        -- Contracts payable
        ffo.total_contracts_payable,
        ffo.total_eor_contracts_payable,
        ffo.deel_eor_contracts_payable,
        ffo.partner_eor_contracts_payable,
        ffo.affiliate_eor_contracts_payable,
        ffo.free_eor_contracts_payable,
        ffo.contractor_contracts_payable,
        ffo.shield_contracts_payable,
        -- Contracts payable MTD
        ffo.total_contracts_payable_mtd,
        ffo.total_eor_contracts_payable_mtd,
        ffo.deel_eor_contracts_payable_mtd,
        ffo.partner_eor_contracts_payable_mtd,
        ffo.affiliate_eor_contracts_payable_mtd,
        ffo.free_eor_contracts_payable_mtd,
        ffo.contractor_contracts_payable_mtd,
        ffo.shield_contracts_payable_mtd,
        -- New contracts payable
        ffo.new_total_contracts_payable,
        ffo.new_total_eor_contracts_payable,
        ffo.new_deel_eor_contracts_payable,
        ffo.new_partner_eor_contracts_payable,
        ffo.new_affiliate_eor_contracts_payable,
        ffo.new_free_eor_contracts_payable,
        ffo.new_contractor_contracts_payable,
        ffo.new_shield_contracts_payable,
        -- New contracts payable MTD
        ffo.new_total_contracts_payable_mtd,
        ffo.new_total_eor_contracts_payable_mtd,
        ffo.new_deel_eor_contracts_payable_mtd,
        ffo.new_partner_eor_contracts_payable_mtd,
        ffo.new_affiliate_eor_contracts_payable_mtd,
        ffo.new_free_eor_contracts_payable_mtd,
        ffo.new_contractor_contracts_payable_mtd,
        ffo.new_shield_contracts_payable_mtd,
        -- Contracts active
        aci.total_contracts_active,
        aci.total_eor_contracts_active,
        aci.deel_eor_contracts_active,
        aci.partner_eor_contracts_active,
        aci.affiliate_eor_contracts_active,
        aci.free_eor_contracts_active,
        aci.contractor_contracts_active,
        aci.shield_contracts_active,
        aci.total_contracts_w_work_visa_active,
        aci.total_contracts_w_mob_mgmt_fee_subscription_active,
        aci.eor_contracts_w_work_visa_active,
        aci.eor_contracts_w_mob_mgmt_fee_subscription_active,
        -- Revenues
        ffo.total_revenue,
        ffo.total_revenue_mtd,
        ffo.fintech_revenue,
        ffo.fintech_revenue_mtd,
        ffo.eor_revenue,
        ffo.eor_revenue_mtd,
        ffo.contractor_revenue,
        ffo.contractor_revenue_mtd,
        ffo.shield_revenue,
        ffo.shield_revenue_mtd,
        ffo.equipment_revenue,
        ffo.equipment_revenue_mtd,
        ffo.dpa_revenue,
        ffo.dpa_revenue_mtd,
        ffo.premium_revenue,
        ffo.premium_revenue_mtd,
        ffo.other_revenue,
        ffo.other_revenue_mtd,
        -- Invoices
        coalesce(bipa.count_total_invoices_paid_at, 0) as count_total_invoices_paid_at,
        coalesce(bipa.count_contractor_invoices_paid_at, 0) as count_contractor_invoices_paid_at,
        coalesce(bipa.sum_contractor_invoices_paid_at_usd, 0) as sum_contractor_invoices_paid_at_usd,
        coalesce(bipa.count_contractor_fx_invoices_paid_at, 0) as count_contractor_fx_invoices_paid_at,
        coalesce(bipa.sum_contractor_fx_invoices_paid_at_usd, 0) as sum_contractor_fx_invoices_paid_at_usd,
        coalesce(bipa.count_deel_invoices_paid_at, 0) as count_deel_invoices_paid_at,
        coalesce(bipa.sum_deel_invoices_paid_at_usd, 0) as sum_deel_invoices_paid_at_usd,
        coalesce(bipa.count_deel_fx_invoices_paid_at, 0) as count_deel_fx_invoices_paid_at,
        coalesce(bipa.sum_deel_fx_invoices_paid_at_usd, 0) as sum_deel_fx_invoices_paid_at_usd,
        coalesce(bipa.count_mass_pay_invoices_paid_at, 0) as count_mass_pay_invoices_paid_at,
        coalesce(bipa.sum_mass_pay_invoices_paid_at_usd, 0) as sum_mass_pay_invoices_paid_at_usd,
        coalesce(bipa.count_mass_pay_fx_invoices_paid_at, 0) as count_mass_pay_fx_invoices_paid_at,
        coalesce(bipa.sum_mass_pay_fx_invoices_paid_at_usd, 0) as sum_mass_pay_fx_invoices_paid_at_usd

    from
        first_full_outer as ffo
        full outer join base_invoices_paid_at as bipa
            on
                ffo.date = bipa.date
                and ffo.organization_id = bipa.organization_id
                and ffo.account_owner_id = bipa.account_owner_id
        full outer join active_contracts_input as aci
            on
                coalesce(ffo.date, bipa.date) = aci.date
                and coalesce(ffo.organization_id, bipa.organization_id) = aci.organization_id
                and coalesce(ffo.account_owner_id, bipa.account_owner_id) = aci.account_owner_id
)

select
    {{ dbt_utils.generate_surrogate_key(['date', 'organization_id']) }} as unique_key,
    *
from final
