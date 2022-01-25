{{ config(
    materialized = "table",
    schema = "machine_learning",
    tags = ["ml"]
) }}


with last_invoice_paid as ( --noqa: PRS
    select
        te.organization_id,
        min(i.paid_at) as first_invoice_paid_at,
        max(i.paid_at) as last_invoice_paid_at
    from 
        {{ active_snapshot('invoices_snapshot') }} i
        left join {{ active_snapshot('teams_snapshot') }} te 
            on i.team_id = te.team_id
    where i.status = 'paid'
    group by 1
),

-- Instead of 60 days ago, check 2 months from the last invoice paid
-- Apply month groupings

-- We use the last day of invoice payment to create a sliding window to account for churned cases

legal_entities as (
    select 
        le.organization_id, 
        count(*) as total_entities,
        sum(case when le.legal_type = 'company' then 1 else 0 end) as total_company_entities,
        sum(case when le.registration_number is not null then 1 else 0 end) as total_entities_with_registration
    from 
        {{ active_snapshot('legal_entities_snapshot') }} le
        left join last_invoice_paid lip 
            on le.organization_id = lip.organization_id
    where le.created_at < least(date_trunc('month', current_date() - interval '2 month'), 
                                coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    group by 1
),

invoice_metrics as (
    select
        te.organization_id,
        max(i.paid_at) as last_invoice_paid_at,
        count(*) as total_invoices,
        sum(case 
                when i.paid_at >= date_trunc('month', lip.last_invoice_paid_at - interval '3 months') 
                    and i.root_invoice_id is not null
                    then 1 
                else 0 
            end) as invoices_paid_3_months,
        sum(case 
                when i.paid_at >= date_trunc('month', lip.last_invoice_paid_at - interval '6 months') 
                    and i.root_invoice_id is not null
                    then 1 
                else 0
            end) as invoices_paid_6_months,
        sum(case 
                when i.paid_at >= date_trunc('month', lip.last_invoice_paid_at - interval '12 months') 
                    and i.root_invoice_id is not null
                    then 1 
                else 0 
            end) as invoices_paid_12_months,
        sum(case 
                when i.paid_at >= date_trunc('month', lip.last_invoice_paid_at - interval '3 months') 
                    and i.contract_id > 0 
                    and i.root_invoice_id is not null
                    then i.amount / coalesce(i.currency_rates['rates'][i.currency], 1)::numeric(38,8)
                else 0 
            end) as real_invoices_amount_3_months,
        sum(case 
                when i.paid_at >= date_trunc('month', lip.last_invoice_paid_at - interval '6 months') 
                    and i.contract_id > 0 
                    and i.root_invoice_id is not null
                    then i.amount / coalesce(i.currency_rates['rates'][i.currency], 1)::numeric(38,8)
                else 0 
            end) as real_invoices_amount_6_months,
        sum(case 
                when i.paid_at >= date_trunc('month', lip.last_invoice_paid_at - interval '12 months') 
                    and i.contract_id > 0 
                    and i.root_invoice_id is not null
                    then i.amount / coalesce(i.currency_rates['rates'][i.currency], 1)::numeric(38,8)
                else 0 
            end) as real_invoices_amount_12_months,
        sum(case 
                when i.paid_at >= date_trunc('month', lip.last_invoice_paid_at - interval '3 months') 
                    and i.contract_id < 0 
                    and i.root_invoice_id is not null
                    then i.amount / coalesce(i.currency_rates['rates'][i.currency], 1)::numeric(38,8)
                else 0 
            end) as deel_invoices_amount_3_months,
        sum(case 
                when i.paid_at >= date_trunc('month', lip.last_invoice_paid_at - interval '6 months') 
                    and i.contract_id < 0 
                    and i.root_invoice_id is not null
                    then i.amount / coalesce(i.currency_rates['rates'][i.currency], 1)::numeric(38,8)
                else 0 
            end) as deel_invoices_amount_6_months,
        sum(case 
                when i.paid_at >= date_trunc('month', lip.last_invoice_paid_at - interval '12 months') 
                    and i.contract_id < 0 
                    and i.root_invoice_id is not null
                    then i.amount / coalesce(i.currency_rates['rates'][i.currency], 1)::numeric(38,8)
                else 0 
            end) as deel_invoices_amount_12_months
    from 
        {{ active_snapshot('invoices_snapshot') }} i
        left join {{ active_snapshot('teams_snapshot') }} te 
            on i.team_id = te.team_id
        left join last_invoice_paid lip 
            on te.organization_id = lip.organization_id
    where 
        i.status = 'paid'
        and i.paid_at < least(date_trunc('month', current_date() - interval '2 month'), 
                              coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    group by 1
),

last_contract_created as (
    select
        te.organization_id,
        max(c.created_at) as last_contract_created_at,
        count(*) as total_contracts,
        sum(case when c.created_at >= date_trunc('month', lip.last_invoice_paid_at - interval '3 months') then 1 else 0 end) as contracts_created_3_months,
        sum(case when c.created_at >= date_trunc('month', lip.last_invoice_paid_at - interval '6 months') then 1 else 0 end) as contracts_created_6_months,
        sum(case when c.created_at >= date_trunc('month', lip.last_invoice_paid_at - interval '12 months') then 1 else 0 end) as contracts_created_12_months
    from 
        {{ active_snapshot('contract_snapshot') }} c
        left join {{ active_snapshot('teams_snapshot') }}te 
            on c.team_id = te.team_id
        left join last_invoice_paid lip 
            on te.organization_id = lip.organization_id
    where c.created_at < least(date_trunc('month', current_date() - interval '2 month'), 
                               coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    group by 1
),

last_team_created as (
    select
        te.organization_id,
        max(te.created_at) as last_team_created_at,
        count(*) as total_teams,
        array_agg(te.company['country']) as team_countries_array
    from 
        {{ active_snapshot('teams_snapshot') }} te
        left join last_invoice_paid lip 
            on te.organization_id = lip.organization_id
    where te.created_at < least(date_trunc('month', current_date() - interval '2 month'), 
                                coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    group by 1
),

last_profile_created as (
    select
        te.organization_id,
        max(p.created_at) as last_profile_created_at,
        count(*) as total_profiles,
        sum(case when p.kyc in ('trusted', 'verified') then 1 else 0 end) as total_kyc_profiles,
        sum(case when u.is_blocked = 'true' then 1 else 0 end) as total_blocked_profiles
    from 
        {{ active_snapshot('team_profile_snapshot') }} tp
        left join {{ active_snapshot('teams_snapshot') }} te 
            on tp.team_id = te.team_id
        left join {{ active_snapshot('profile_snapshot') }} p 
            on tp.profile_id = p.profile_id
        left join {{ active_snapshot('user_snapshot') }} u 
            on p.user_id = u.user_id
        left join last_invoice_paid lip 
            on te.organization_id = lip.organization_id
    where p.created_at < least(date_trunc('month', current_date() - interval '2 month'), 
                               coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    group by 1
),

accounting_integrations_synced as (
    select 
        te.organization_id,
        count(distinct acci.type) as total_synced_integrations, 
        count(*) as total_synced_contractors
    from 
        {{ active_snapshot('teams_snapshot') }} te
        left join {{ active_snapshot('accounting_vendors_snapshot') }} accv
            on accv.team_id = te.team_id::varchar
        left join {{ active_snapshot('accounting_integrations_snapshot') }} acci
            on acci.accounting_integration_id = accv.accounting_integration_id
            and acci.status <> 'failed'
        left join last_invoice_paid lip 
            on te.organization_id = lip.organization_id
    where acci.created_at < least(date_trunc('month', current_date() - interval '2 month'), 
                                  coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    group by 1
),

hr_integrations_synced as (
    select 
        te.organization_id,
        count(distinct hri.type) as total_synced_integrations, 
        count(*) as total_synced_contractors
    from 
        {{ active_snapshot('teams_snapshot') }} te
        left join {{ active_snapshot('hr_employee_mappings_snapshot') }} hrem
            on hrem.team_id = te.team_id::varchar
        left join {{ active_snapshot('hr_integrations_snapshot') }} hri
            on hri.hr_integration_id = hrem.hr_integration_id
            and hri.status <> 'failed'
        left join last_invoice_paid lip 
            on te.organization_id = lip.organization_id
    where hri.created_at < least(date_trunc('month', current_date() - interval '2 month'), 
                                 coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    group by 1
)

select 
    org.organization_id,
    org.created_at as org_deel_created_at,
    case 
        when lip.last_invoice_paid_at >= date_trunc('month', current_date() - interval '2 month') then 0
        else 1
    end as churned,
    coalesce(org.name, '') as org_name,
    coalesce(org.extracted_domain, '') as org_domain,
    coalesce(org.type, '') as org_type,
    coalesce(sfacc.company_size_segment, '') as org_size_segment,
    coalesce(sfacc.industry, '') as org_industry,
    coalesce(sfacc.billing_country_code, '') as billing_country_code,
    coalesce(sfacc.specialities, '') as org_specialties,
    case when sfacc.account_id is not null then 1 else 0 end as has_sf_data,
    datediff('month', 
            lip.first_invoice_paid_at, 
            least(date_trunc('month', current_date() - interval '2 month'), 
                 coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    ) as month_tenure,
    ltc.team_countries_array,
    lip.last_invoice_paid_at,
    invm.last_invoice_paid_at as window_last_invoice_paid_at,
    coalesce(le.total_entities, 0) as total_entities,
    coalesce(le.total_company_entities, 0) as total_company_entities,
    coalesce(le.total_entities_with_registration, 0) as total_entities_with_registration,
    datediff('day', 
            invm.last_invoice_paid_at, 
            least(date_trunc('month', current_date() - interval '2 month'), 
                 coalesce(last_day(lip.last_invoice_paid_at) + interval '1 day', current_date()))
    ) as days_since_last_invoice_paid,
    coalesce(invm.total_invoices, 0) as total_invoices,
    coalesce(invm.invoices_paid_3_months, 0) as invoice_paid_3_months,
    coalesce(invm.invoices_paid_6_months, 0) as invoices_paid_6_months,
    coalesce(invm.invoices_paid_12_months, 0) as invoices_paid_12_months,
    coalesce(invm.real_invoices_amount_3_months, 0) as real_invoices_amount_3_months,
    coalesce(invm.real_invoices_amount_6_months, 0) as real_invoices_amount_6_months,
    coalesce(invm.real_invoices_amount_12_months, 0) as real_invoices_amount_12_months,
    coalesce(invm.deel_invoices_amount_3_months, 0) as deel_invoices_amount_3_months,
    coalesce(invm.deel_invoices_amount_6_months, 0) as deel_invoices_amount_6_months,
    coalesce(invm.deel_invoices_amount_12_months, 0) as deel_invoices_amount_12_months,
    datediff('day', 
            lcc.last_contract_created_at, 
            least(date_trunc('month', current_date() - interval '2 month'), 
                 coalesce(last_day(lcc.last_contract_created_at) + interval '1 day', current_date()))
    ) as days_since_last_contract_created,
    coalesce(lcc.total_contracts, 0) as total_contracts,
    coalesce(lcc.contracts_created_3_months, 0) as contracts_created_3_months,
    coalesce(lcc.contracts_created_6_months, 0) as contracts_created_6_months,
    coalesce(lcc.contracts_created_12_months, 0) as contracts_created_12_months,
    datediff('day', 
            ltc.last_team_created_at, 
            least(date_trunc('month', current_date() - interval '2 month'), 
                 coalesce(last_day(ltc.last_team_created_at) + interval '1 day', current_date()))
    ) as days_since_last_team_created,
    coalesce(ltc.total_teams, 0) as total_teams,
    datediff('day', 
            lpc.last_profile_created_at, 
            least(date_trunc('month', current_date() - interval '2 month'), 
                 coalesce(last_day(lpc.last_profile_created_at) + interval '1 day', current_date()))
    ) as days_since_last_profile_created,
    coalesce(lpc.total_profiles, 0) as total_profiles,
    coalesce(lpc.total_kyc_profiles, 0) as total_kyc_profiles,
    coalesce(lpc.total_blocked_profiles, 0) as total_blocked_profiles,
    coalesce(ais.total_synced_integrations, 0) as total_synced_accounting_integrations, 
    coalesce(ais.total_synced_contractors, 0) as total_synced_accounting_contractors, 
    coalesce(his.total_synced_integrations, 0) as total_synced_hr_integrations, 
    coalesce(his.total_synced_contractors, 0) as total_synced_hr_contractors

from 
    {{ active_snapshot('organizations_snapshot') }} org
    left join {{ ref('dim_organization') }} dimorg
        on dimorg.organization_id = org.organization_id
    left join {{ ref('active_salesforce_accounts') }} sfacc
        on sfacc.account_id = dimorg.account_id
    left join last_invoice_paid lip
        on lip.organization_id = org.organization_id
    left join legal_entities le 
        on le.organization_id = org.organization_id
    left join invoice_metrics invm
        on invm.organization_id = org.organization_id
    left join last_contract_created lcc
        on lcc.organization_id = org.organization_id
    left join last_team_created ltc
        on ltc.organization_id = org.organization_id
    left join last_profile_created lpc
        on lpc.organization_id = org.organization_id
    left join accounting_integrations_synced ais
        on ais.organization_id = org.organization_id
    left join hr_integrations_synced his
        on his.organization_id = org.organization_id

where 
    lip.last_invoice_paid_at is not null  -- has paid at least 1 invoice
    and invm.last_invoice_paid_at is not null  -- has paid at least 1 invoice in the churn prediction data timeframe


-- QA
-- Fails if window not correctly formed

-- select count(*)
-- from "DEV_TRANSFORMATION"."DBT_MACHINE_LEARNING"."ORG_SUMMARY" 
-- where 
--     days_since_last_invoice_paid < 0
--     or days_since_last_contract_created < 0
--     or days_since_last_team_created < 0
--     or days_since_last_profile_created < 0
