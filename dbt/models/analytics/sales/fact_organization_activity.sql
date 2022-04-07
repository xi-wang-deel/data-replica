{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "sales",
    tags = ["hourly", "revenue"]
) }}

with one_owner_per_month_base as (
    select
        date_trunc('month', aoh.date) as month,
        aoh.organization_id,
        aoh.owner_id,
        count(*) as days_owning
    from {{ ref('sf_account_owner_history') }} aoh
    group by 1, 2, 3
    order by 1 desc, 2, 3
),

one_owner_per_month as (
    select
        aoh.month,
        aoh.organization_id,
        aoh.owner_id
    from one_owner_per_month_base aoh
    qualify row_number() over (partition by aoh.month,aoh.organization_id order by aoh.days_owning desc) = 1
),

base_revenues as (
    select
        date_trunc('month', r.sales_revenue_date) as date,
        r.organization_id,
        coalesce(a.owner_id::string,'no_owner_found') as account_owner_id,
        case
            when r.is_new_company_1mth = true then 'New_Company'
            when r.is_new_company_1mth = false then 'Existing_Company'
            else 'No_Rev_this_Period'
        end as new_or_existing_company,
        sum(r.revenue_in_usd) as total_revenue,
        sum(case when date_part('day', current_date) >= date_part('day', r.sales_revenue_date) then r.revenue_in_usd end) as total_revenue_mtd,
        sum(case when rs.revenue_category ilike '%fintech%' then r.revenue_in_usd end) as fintech_revenue,
        sum(case
                when
                    rs.revenue_category ilike '%fintech%'
                    and date_part('day', current_date) >= date_part('day', r.sales_revenue_date)
                then r.revenue_in_usd 
            end
        ) as fintech_revenue_mtd,
        sum(case when rs.revenue_category = 'EOR' then r.revenue_in_usd end) as eor_revenue,
        sum(case
                when
                    rs.revenue_category = 'EOR'
                    and date_part('day', current_date) >= date_part('day', r.sales_revenue_date)
                then r.revenue_in_usd end) as eor_revenue_mtd,
        sum(case when rs.revenue_category = 'Contractor fees' then r.revenue_in_usd end) as contractor_revenue,
        sum(case
                when
                    rs.revenue_category = 'Contractor fees'
                    and date_part('day', current_date) >= date_part('day', r.sales_revenue_date)
                then r.revenue_in_usd end) as contractor_revenue_mtd,
        sum(case when rs.revenue_category = 'Deel shield' then r.revenue_in_usd end) as shield_revenue,
        sum(case
                when
                    rs.revenue_category = 'Deel shield'
                    and date_part('day', current_date) >= date_part('day', r.sales_revenue_date)
                then r.revenue_in_usd end) as shield_revenue_mtd,
        sum(case when rs.revenue_category = 'Equipment' then r.revenue_in_usd end) as equipment_revenue,
        sum(case
                when
                    rs.revenue_category = 'Equipment'
                    and date_part('day', current_date) >= date_part('day', r.sales_revenue_date)
                then r.revenue_in_usd end) as equipment_revenue_mtd,
        sum(case when rs.revenue_category = 'DPA Agreement' then r.revenue_in_usd end) as dpa_revenue,
        sum(case
                when
                    rs.revenue_category = 'DPA Agreement'
                    and date_part('day', current_date) >= date_part('day', r.sales_revenue_date)
                then r.revenue_in_usd end) as dpa_revenue_mtd,
        sum(case when rs.revenue_category = 'Premium' then r.revenue_in_usd end) as premium_revenue,
        sum(case
                when
                    rs.revenue_category = 'Premium'
                    and date_part('day', current_date) >= date_part('day', r.sales_revenue_date)
                then r.revenue_in_usd end) as premium_revenue_mtd,
        sum(case when
                rs.revenue_category not ilike '%fintech%' and
                rs.revenue_category != 'EOR' and
                rs.revenue_category != 'Contractor fees' and
                rs.revenue_category != 'Deel shield' and
                rs.revenue_category != 'Equipment' and
                rs.revenue_category != 'DPA Agreement' and
                rs.revenue_category != 'Premium'
            then r.revenue_in_usd end) as other_revenue,
            sum(case when
                rs.revenue_category not ilike '%fintech%' and
                rs.revenue_category != 'EOR' and
                rs.revenue_category != 'Contractor fees' and
                rs.revenue_category != 'Deel shield' and
                rs.revenue_category != 'Equipment' and
                rs.revenue_category != 'DPA Agreement' and
                rs.revenue_category != 'Premium' and
                date_part('day', current_date) >= date_part('day', r.sales_revenue_date)
            then r.revenue_in_usd end) as other_revenue_mtd
    from 
        {{ ref('fact_revenues') }} as r --analytics.dbt_revenue.fact_revenues r
        left join {{ ref('dim_revenue_stream') }} as rs --analytics.dbt_revenue.dim_revenue_stream rs
            on r.revenue_stream_id = rs.revenue_stream_id
        left join one_owner_per_month a
            on r.organization_id = a.organization_id
            and date_trunc('month', r.sales_revenue_date) = a.month
    where 
        r.organization_id is not null
    group by 1, 2, 3, 4
    order by 1,2
),

/*
dim_date_month as(
    select distinct date_trunc('month',date) as date
    from {{ ref('dim_date') }} as d --ANALYTICS.DBT.DIM_DATE as d
    order by 1 desc
),

--GMV logic
 gmv as (
    select
        date_trunc('day', paid_at) as date,
        team_id,
        sum(case
                when root_invoice_id is null then amount / coalesce(rates['rates'][currency],1)::numeric(38,8)
                else 0
            end) as sum_mass_pay_invoices_paid_at_usd
    from {{ active_snapshot('invoices_snapshot') }}  as i
    where
        status = 'paid'
        and paid_at is not null
        and root_invoice_id is null
        --and contract_id = -200
        and team_id is null
    group by 1,2
    order by 1 desc
),

-- active contracts based on statuses and dates
base_contracts as (
    select
        d.date,
        t.organization_id,
        count(*) total_contracts_active,
        --round(count(*) * 100.0 / sum(count(*)) over(partition by date),2) || '%' as pct,
        sum(case when contract_type = 'eor' then 1 else 0 end) eor_contracts_active,
        sum(case when contract_type in ('payg_milestones','ongoing_time_based','pay_as_you_go_time_based', 'payg_tasks') then 1 else 0 end) contractor_contracts_active,
        sum(case when t.name like '%Deel Shield%' or t.is_deel_shield = true then 1 else 0 end) shield_contracts_active
    from dim_date_month d
            left join {{ active_snapshot('contract_snapshot') }} as c --transformation.dbt_postgres_rds.public_contracts c
            on date_trunc('month', greatest(c.client_signed_at, c.contractor_signed_at)) <= d.date -- 'in_progress' from here onwards
                and (c.client_signed_at is not null and c.contractor_signed_at is not null) -- contract started
                and c.contract_id > 0
                and (
                       (c.status in ('in_progress', 'processing_payment',
                                              'waiting_for_client_payment') -- finished or still 'in_progress'
                           and c.completed_at is null)
                       or (c.status in ('completed', 'cancelled', 'user_cancelled')
                       and date_trunc('month', c.completed_at) >= d.date)
                   )
            left join {{ active_snapshot('teams_snapshot') }} as t --transformation.dbt_postgres_rds.public_teams t
            on c.team_id = t.team_id
    where
        d.date <= current_date()
        and c.contract_id > 0
        and c.contract_type != 'employee'
        and t.organization_id is not null
    group by 1, 2
    order by 1 desc
)
*/

-- first taking all invoices to mark contracts as new or existing
base_contract_invoices as (
    select
        *,
        case
            when date_trunc('month',first_value(i.paid_at) over (partition by i.contract_id order by i.paid_at)) = date_trunc('month',i.paid_at)
                then 'New_Contract'
            when date_trunc('month',first_value(i.paid_at) over (partition by i.contract_id order by i.paid_at)) != date_trunc('month',i.paid_at)
                then 'Existing Contract'
            else 'Error'
        end as new_or_existing_contract
    from {{ active_snapshot('invoices_snapshot') }} as i
    where
        i.status = 'paid'
        and i.paid_at is not null
        and i.team_id is not null
),

-- active contracts based on invoice
base_contracts as (
    select
        date_trunc('month', i.paid_at) as date,
        t.organization_id as organization_id,
        coalesce(a.owner_id::string,'no_owner_found') as account_owner_id,
        count(*) as total_invoices_paid,
        -- TOTAL ACTIVE LOGIC
        count(distinct case when i.contract_id > 0 and i.root_invoice_id is not null then i.contract_id end) as total_contracts_active,

        count(distinct case when c.contract_type = 'eor' and i.contract_id > 0 and i.root_invoice_id is not null then i.contract_id end) as total_eor_contracts_active,
        count(distinct case 
                when c.contract_type = 'eor' 
                    and fec.eor_type = 'deel' 
                    and (date_trunc('month',fec.exclusivity_end) <= date_trunc('month',i.paid_at) 
                        or fec.exclusivity_end is null)
                    and i.contract_id > 0 
                    and i.root_invoice_id is not null 
                    then i.contract_id 
            end
        ) as deel_eor_contracts_active,
        count(distinct case when c.contract_type = 'eor' and fec.eor_type = 'partner' and i.contract_id > 0 and i.root_invoice_id is not null then i.contract_id end) as partner_eor_contracts_active,
        count(distinct case when c.contract_type = 'eor' and fec.eor_type = 'affiliate' and i.contract_id > 0 and i.root_invoice_id is not null then i.contract_id end) as affiliate_eor_contracts_active,
        count(distinct case when c.contract_type = 'eor' and date_trunc('month',fec.exclusivity_end) > date_trunc('month',i.paid_at) and i.contract_id > 0 and i.root_invoice_id is not null then i.contract_id end) as free_eor_contracts_active,
        count(
            distinct case 
                when c.contract_type in ('payg_milestones', 'ongoing_time_based', 'pay_as_you_go_time_based', 'payg_tasks')
                    and i.contract_id > 0 
                    and i.root_invoice_id is not null 
                    then i.contract_id 
            end
        ) as contractor_contracts_active,
        count(distinct case when t.name like '%Deel Shield%' or t.is_deel_shield = true and i.contract_id > 0 and i.root_invoice_id is not null then i.contract_id end) as shield_contracts_active,
        -- TOTAL ACTIVE MTD LOGIC
        count(distinct case when i.contract_id > 0 and i.root_invoice_id is not null and date_part('day', current_date) >= date_part('day', i.paid_at) then i.contract_id end) as total_contracts_active_mtd,

        count(distinct case when c.contract_type = 'eor' and i.contract_id > 0 and i.root_invoice_id is not null and date_part('day', current_date) >= date_part('day', i.paid_at) then i.contract_id end) as total_eor_contracts_active_mtd,
        count(distinct case
                when c.contract_type = 'eor'
                    and fec.eor_type = 'deel'
                    and (date_trunc('month',fec.exclusivity_end) <= date_trunc('month',i.paid_at)
                        or fec.exclusivity_end is null)
                    and i.contract_id > 0
                    and i.root_invoice_id is not null
                    and date_part('day', current_date) >= date_part('day', i.paid_at)
                    then i.contract_id
            end
        ) as deel_eor_contracts_active_mtd,
        count(distinct case when c.contract_type = 'eor' and fec.eor_type = 'partner' and i.contract_id > 0 and i.root_invoice_id is not null and date_part('day', current_date) >= date_part('day', i.paid_at) then i.contract_id end) as partner_eor_contracts_active_mtd,
        count(distinct case when c.contract_type = 'eor' and fec.eor_type = 'affiliate' and i.contract_id > 0 and i.root_invoice_id is not null and date_part('day', current_date) >= date_part('day', i.paid_at) then i.contract_id end) as affiliate_eor_contracts_active_mtd,
        count(distinct case when c.contract_type = 'eor' and date_trunc('month',fec.exclusivity_end) > date_trunc('month',i.paid_at) and i.contract_id > 0 and i.root_invoice_id is not null and date_part('day', current_date) >= date_part('day', i.paid_at) then i.contract_id end) as free_eor_contracts_active_mtd,
        count(
            distinct case
                when c.contract_type in ('payg_milestones', 'ongoing_time_based', 'pay_as_you_go_time_based', 'payg_tasks')
                    and i.contract_id > 0
                    and i.root_invoice_id is not null
                    and date_part('day', current_date) >= date_part('day', i.paid_at)
                    then i.contract_id
            end
        ) as contractor_contracts_active_mtd,
        count(distinct case when t.name like '%Deel Shield%' or t.is_deel_shield = true and i.contract_id > 0 and i.root_invoice_id is not null and date_part('day', current_date) >= date_part('day', i.paid_at) then i.contract_id end) as shield_contracts_active_mtd,
        -- NET NEW LOGIC
        count(distinct case 
                when i.contract_id > 0 
                    and i.root_invoice_id is not null 
                    and i.new_or_existing_contract = 'New_Contract' 
                    then i.contract_id 
                end
        ) as new_total_contracts_active,
        count(distinct case 
                when c.contract_type = 'eor' 
                    and i.contract_id > 0 
                    and i.root_invoice_id is not null 
                    and i.new_or_existing_contract = 'New_Contract' 
                    then i.contract_id 
                end
        ) as new_total_eor_contracts_active,
        count(distinct case 
                when c.contract_type = 'eor' 
                    and fec.eor_type = 'deel' 
                    and (date_trunc('month',fec.exclusivity_end) <= i.paid_at 
                        or date_trunc('month',fec.exclusivity_end) is null) 
                    and i.contract_id > 0 
                    and i.root_invoice_id is not null 
                    and i.new_or_existing_contract = 'New_Contract' 
                    then i.contract_id 
                end
            ) as new_deel_eor_contracts_active,
        count(distinct case 
                when c.contract_type = 'eor' 
                    and fec.eor_type = 'partner' 
                    and i.contract_id > 0 
                    and i.root_invoice_id is not null 
                    and i.new_or_existing_contract = 'New_Contract' 
                    then i.contract_id 
                end
        ) as new_partner_eor_contracts_active,
        count(distinct case 
                when c.contract_type = 'eor' 
                    and fec.eor_type = 'affiliate' 
                    and i.contract_id > 0 
                    and i.root_invoice_id is not null 
                    and i.new_or_existing_contract = 'New_Contract' 
                    then i.contract_id 
                end
        ) as new_affiliate_eor_contracts_active,
        count(distinct case 
                when c.contract_type = 'eor' 
                    and date_trunc('month',fec.exclusivity_end) > date_trunc('month',i.paid_at) 
                    and i.contract_id > 0 
                    and i.root_invoice_id is not null 
                    and i.new_or_existing_contract = 'New_Contract' 
                    then i.contract_id 
            end
        ) as new_free_eor_contracts_active,
        count(
            distinct case 
                when c.contract_type in ('payg_milestones', 'ongoing_time_based', 'pay_as_you_go_time_based', 'payg_tasks') 
                and i.contract_id > 0 
                and i.root_invoice_id is not null 
                and i.new_or_existing_contract = 'New_Contract' 
                then i.contract_id 
            end
        ) as new_contractor_contracts_active,
        count(distinct case 
                when (t.name like '%Deel Shield%' 
                    or t.is_deel_shield = true)
                    and i.contract_id > 0 
                    and i.root_invoice_id is not null 
                    and i.new_or_existing_contract = 'New_Contract' 
                    then i.contract_id 
            end
        ) as new_shield_contracts_active,
        -- NET NEW MTD LOGIC
        count(distinct case
                when i.contract_id > 0
                    and i.root_invoice_id is not null
                    and i.new_or_existing_contract = 'New_Contract'
                    and date_part('day', current_date) >= date_part('day', i.paid_at)
                    then i.contract_id
                end
        ) as new_total_contracts_active_mtd,
        count(distinct case
                when c.contract_type = 'eor'
                    and i.contract_id > 0
                    and i.root_invoice_id is not null
                    and i.new_or_existing_contract = 'New_Contract'
                    and date_part('day', current_date) >= date_part('day', i.paid_at)
                    then i.contract_id
                end
        ) as new_total_eor_contracts_active_mtd,
        count(distinct case
                when c.contract_type = 'eor'
                    and fec.eor_type = 'deel'
                    and (date_trunc('month',fec.exclusivity_end) <= i.paid_at
                        or date_trunc('month',fec.exclusivity_end) is null)
                    and i.contract_id > 0
                    and i.root_invoice_id is not null
                    and i.new_or_existing_contract = 'New_Contract'
                    and date_part('day', current_date) >= date_part('day', i.paid_at)
                    then i.contract_id
                end
            ) as new_deel_eor_contracts_active_mtd,
        count(distinct case
                when c.contract_type = 'eor'
                    and fec.eor_type = 'partner'
                    and i.contract_id > 0
                    and i.root_invoice_id is not null
                    and i.new_or_existing_contract = 'New_Contract'
                    and date_part('day', current_date) >= date_part('day', i.paid_at)
                    then i.contract_id
                end
        ) as new_partner_eor_contracts_active_mtd,
        count(distinct case
                when c.contract_type = 'eor'
                    and fec.eor_type = 'affiliate'
                    and i.contract_id > 0
                    and i.root_invoice_id is not null
                    and i.new_or_existing_contract = 'New_Contract'
                    and date_part('day', current_date) >= date_part('day', i.paid_at)
                    then i.contract_id
                end
        ) as new_affiliate_eor_contracts_active_mtd,
        count(distinct case
                when c.contract_type = 'eor'
                    and date_trunc('month',fec.exclusivity_end) > date_trunc('month',i.paid_at)
                    and i.contract_id > 0
                    and i.root_invoice_id is not null
                    and i.new_or_existing_contract = 'New_Contract'
                    and date_part('day', current_date) >= date_part('day', i.paid_at)
                    then i.contract_id
            end
        ) as new_free_eor_contracts_active_mtd,
        count(
            distinct case
                when c.contract_type in ('payg_milestones', 'ongoing_time_based', 'pay_as_you_go_time_based', 'payg_tasks')
                and i.contract_id > 0
                and i.root_invoice_id is not null
                and i.new_or_existing_contract = 'New_Contract'
                and date_part('day', current_date) >= date_part('day', i.paid_at)
                then i.contract_id
            end
        ) as new_contractor_contracts_active_mtd,
        count(distinct case
                when (t.name like '%Deel Shield%'
                    or t.is_deel_shield = true)
                    and i.contract_id > 0
                    and i.root_invoice_id is not null
                    and i.new_or_existing_contract = 'New_Contract'
                    and date_part('day', current_date) >= date_part('day', i.paid_at)
                    then i.contract_id
            end
        ) as new_shield_contracts_active_mtd
    from base_contract_invoices as i --TRANSFORMATION.DBT_POSTGRES_RDS.PUBLIC_INVOICES as i --
        left join {{ active_snapshot('contract_snapshot') }} as c --TRANSFORMATION.DBT_POSTGRES_RDS.PUBLIC_CONTRACTS as c
            on i.contract_id = c.contract_id
        left join {{ ref('fact_eor_contracts') }} as fec
            on i.contract_id = fec.contract_id
        left join {{ active_snapshot('teams_snapshot') }} as t --transformation.dbt_postgres_rds.public_teams t
            on c.team_id = t.team_id
        left join one_owner_per_month a
            on t.organization_id = a.organization_id
            and date_trunc('month',i.paid_at) = a.month
    where t.organization_id is not null
        --and i.contract_id > 0 and i.root_invoice_id is not null
    group by 1,2,3
    order by 1,2
),

base_invoices_paid_at as (
    select
        date_trunc('month', i.paid_at) as date,
        te.organization_id,
        coalesce(a.owner_id::string,'no_owner_found') as account_owner_id,
        count(*) as count_total_invoices_paid_at,
        sum(case 
                when i.contract_id > 0 and i.root_invoice_id is not null then 1 
                else 0 
            end) as count_contractor_invoices_paid_at,
        sum(case 
                when i.contract_id > 0 and i.root_invoice_id is not null then i.amount / coalesce(i.currency_rates['rates'][i.currency],1)::numeric(38,8)
                else 0 
            end) as sum_contractor_invoices_paid_at_usd,
        sum(case 
                when i.contract_id > 0 and i.root_invoice_id is not null and i.currency != i.payment_currency then 1 
                else 0 
            end) as count_contractor_fx_invoices_paid_at,
        sum(case 
                when i.contract_id > 0 and i.root_invoice_id is not null and i.currency != i.payment_currency then i.amount / coalesce(i.currency_rates['rates'][i.currency],1)::numeric(38,8)
                else 0 
            end) as sum_contractor_fx_invoices_paid_at_usd,
        sum(case 
                when i.contract_id < 0 and i.root_invoice_id is not null then 1 
                else 0 
            end) as count_deel_invoices_paid_at,
        sum(case 
                when i.contract_id < 0 and i.root_invoice_id is not null then i.amount / coalesce(i.currency_rates['rates'][i.currency],1)::numeric(38,8)
                else 0 
            end) as sum_deel_invoices_paid_at_usd,
        sum(case 
                when i.contract_id < 0 and i.root_invoice_id is not null and i.currency != i.payment_currency then 1 
                else 0 
            end) as count_deel_fx_invoices_paid_at,
        sum(case 
                when i.contract_id < 0 and i.root_invoice_id is not null and i.currency != i.payment_currency then i.amount / coalesce(i.currency_rates['rates'][i.currency],1)::numeric(38,8)
                else 0 
            end) as sum_deel_fx_invoices_paid_at_usd,
        sum(case 
                when i.root_invoice_id is null then 1 
                else 0 
            end) as count_mass_pay_invoices_paid_at,
        sum(case 
                when i.root_invoice_id is null then i.amount / coalesce(i.currency_rates['rates'][i.currency],1)::numeric(38,8)
                else 0 
            end) as sum_mass_pay_invoices_paid_at_usd,
        sum(case 
                when i.root_invoice_id is null and i.currency != i.payment_currency then 1 
                else 0 
            end) as count_mass_pay_fx_invoices_paid_at,
        sum(case 
                when i.root_invoice_id is null and i.currency != i.payment_currency then i.amount / coalesce(i.currency_rates['rates'][i.currency],1)::numeric(38,8)
                else 0 
            end) as sum_mass_pay_fx_invoices_paid_at_usd
    from 
        {{ active_snapshot('invoices_snapshot') }} i
        left join {{ active_snapshot('teams_snapshot') }} te
            on te.team_id = i.team_id
        left join one_owner_per_month a
            on te.organization_id = a.organization_id
            and date_trunc('month',i.paid_at) = a.month
    where 
        i.status = 'paid'
        and i.paid_at is not null
        and te.organization_id is not null
    group by 1,2,3
    order by 1,2
),

first_full_outer as (
    select
        -- Groupings, should only duplicate columns here
        coalesce(bc.date, br.date) as date,
        coalesce(bc.organization_id, br.organization_id) as organization_id,
        coalesce(bc.account_owner_id, br.account_owner_id) as account_owner_id,
        -- Contracts
        coalesce(br.new_or_existing_company, 'No_Rev_this_Period') as new_or_existing_company,
        coalesce(bc.total_invoices_paid,0) as total_invoices_paid,
        --all active
        coalesce(bc.total_contracts_active,0) as total_contracts_active,
        coalesce(bc.total_eor_contracts_active,0) as total_eor_contracts_active,
        coalesce(bc.deel_eor_contracts_active,0) as deel_eor_contracts_active,
        coalesce(bc.partner_eor_contracts_active,0) as partner_eor_contracts_active,
        coalesce(bc.affiliate_eor_contracts_active,0) as affiliate_eor_contracts_active,
        coalesce(bc.free_eor_contracts_active,0) as free_eor_contracts_active,
        coalesce(bc.contractor_contracts_active,0) as contractor_contracts_active,
        coalesce(bc.shield_contracts_active,0) as shield_contracts_active,
        -- all active mtd
        coalesce(bc.total_contracts_active_mtd,0) as total_contracts_active_mtd,
        coalesce(bc.total_eor_contracts_active_mtd,0) as total_eor_contracts_active_mtd,
        coalesce(bc.deel_eor_contracts_active_mtd,0) as deel_eor_contracts_active_mtd,
        coalesce(bc.partner_eor_contracts_active_mtd,0) as partner_eor_contracts_active_mtd,
        coalesce(bc.affiliate_eor_contracts_active_mtd,0) as affiliate_eor_contracts_active_mtd,
        coalesce(bc.free_eor_contracts_active_mtd,0) as free_eor_contracts_active_mtd,
        coalesce(bc.contractor_contracts_active_mtd,0) as contractor_contracts_active_mtd,
        coalesce(bc.shield_contracts_active_mtd,0) as shield_contracts_active_mtd,
        -- new active
        coalesce(bc.new_total_contracts_active,0) as new_total_contracts_active,
        coalesce(bc.new_total_eor_contracts_active,0) as new_total_eor_contracts_active,
        coalesce(bc.new_deel_eor_contracts_active,0) as new_deel_eor_contracts_active,
        coalesce(bc.new_partner_eor_contracts_active,0) as new_partner_eor_contracts_active,
        coalesce(bc.new_affiliate_eor_contracts_active,0) as new_affiliate_eor_contracts_active,
        coalesce(bc.new_free_eor_contracts_active,0) as new_free_eor_contracts_active,
        coalesce(bc.new_contractor_contracts_active,0) as new_contractor_contracts_active,
        coalesce(bc.new_shield_contracts_active,0) as new_shield_contracts_active,
        -- new active mtd
        coalesce(bc.new_total_contracts_active_mtd,0) as new_total_contracts_active_mtd,
        coalesce(bc.new_total_eor_contracts_active_mtd,0) as new_total_eor_contracts_active_mtd,
        coalesce(bc.new_deel_eor_contracts_active_mtd,0) as new_deel_eor_contracts_active_mtd,
        coalesce(bc.new_partner_eor_contracts_active_mtd,0) as new_partner_eor_contracts_active_mtd,
        coalesce(bc.new_affiliate_eor_contracts_active_mtd,0) as new_affiliate_eor_contracts_active_mtd,
        coalesce(bc.new_free_eor_contracts_active_mtd,0) as new_free_eor_contracts_active_mtd,
        coalesce(bc.new_contractor_contracts_active_mtd,0) as new_contractor_contracts_active_mtd,
        coalesce(bc.new_shield_contracts_active_mtd,0) as new_shield_contracts_active_mtd,
        -- Revenues
        coalesce(round(br.total_revenue,2),0) as total_revenue,
        coalesce(round(br.total_revenue_mtd,2),0) as total_revenue_mtd,
        coalesce(round(br.fintech_revenue,2),0) as fintech_revenue,
        coalesce(round(br.fintech_revenue_mtd,2),0) as fintech_revenue_mtd,
        coalesce(round(br.eor_revenue,2),0) as eor_revenue,
        coalesce(round(br.eor_revenue_mtd,2),0) as eor_revenue_mtd,
        coalesce(round(br.contractor_revenue,2),0) as contractor_revenue,
        coalesce(round(br.contractor_revenue_mtd,2),0) as contractor_revenue_mtd,
        coalesce(round(br.shield_revenue,2),0) as shield_revenue,
        coalesce(round(br.shield_revenue_mtd,2),0) as shield_revenue_mtd,
        coalesce(round(br.equipment_revenue,2),0) as equipment_revenue,
        coalesce(round(br.equipment_revenue_mtd,2),0) as equipment_revenue_mtd,
        coalesce(round(br.dpa_revenue,2),0) as dpa_revenue,
        coalesce(round(br.dpa_revenue_mtd,2),0) as dpa_revenue_mtd,
        coalesce(round(br.premium_revenue,2),0) as premium_revenue,
        coalesce(round(br.premium_revenue_mtd,2),0) as premium_revenue_mtd,
        coalesce(round(br.other_revenue,2),0) as other_revenue,
        coalesce(round(br.other_revenue_mtd,2),0) as other_revenue_mtd
    from
        base_contracts bc
        full outer join base_revenues br
            on bc.date = br.date
            and bc.organization_id = br.organization_id
            and bc.account_owner_id = br.account_owner_id
)

-- second full outer
select
    coalesce(ffo.date, bipa.date) as date,
    coalesce(ffo.organization_id, bipa.organization_id) as organization_id,
    coalesce(ffo.account_owner_id, bipa.account_owner_id) as account_owner_id,
    iff(sum(ffo.total_eor_contracts_active) over (partition by coalesce(ffo.organization_id, bipa.organization_id)) > 0, true, false) as ever_had_eor_contracts_active,
    iff(sum(ffo.contractor_contracts_active) over (partition by coalesce(ffo.organization_id, bipa.organization_id)) > 0, true, false) as ever_had_contractor_contracts_active,
    -- Contracts
    ffo.new_or_existing_company,
    ffo.total_invoices_paid,
    ffo.total_contracts_active,
    ffo.total_eor_contracts_active,
    ffo.deel_eor_contracts_active,
    ffo.partner_eor_contracts_active,
    ffo.affiliate_eor_contracts_active,
    ffo.free_eor_contracts_active,
    ffo.contractor_contracts_active,
    ffo.shield_contracts_active,
    ffo.total_contracts_active_mtd,
    ffo.total_eor_contracts_active_mtd,
    ffo.deel_eor_contracts_active_mtd,
    ffo.partner_eor_contracts_active_mtd,
    ffo.affiliate_eor_contracts_active_mtd,
    ffo.free_eor_contracts_active_mtd,
    ffo.contractor_contracts_active_mtd,
    ffo.shield_contracts_active_mtd,
    ffo.new_total_contracts_active,
    ffo.new_total_eor_contracts_active,
    ffo.new_deel_eor_contracts_active,
    ffo.new_partner_eor_contracts_active,
    ffo.new_affiliate_eor_contracts_active,
    ffo.new_free_eor_contracts_active,
    ffo.new_contractor_contracts_active,
    ffo.new_shield_contracts_active,
    ffo.new_total_contracts_active_mtd,
    ffo.new_total_eor_contracts_active_mtd,
    ffo.new_deel_eor_contracts_active_mtd,
    ffo.new_partner_eor_contracts_active_mtd,
    ffo.new_affiliate_eor_contracts_active_mtd,
    ffo.new_free_eor_contracts_active_mtd,
    ffo.new_contractor_contracts_active_mtd,
    ffo.new_shield_contracts_active_mtd,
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
    first_full_outer ffo
    full outer join base_invoices_paid_at bipa
        on ffo.date = bipa.date
        and ffo.organization_id = bipa.organization_id
        and ffo.account_owner_id = bipa.account_owner_id
