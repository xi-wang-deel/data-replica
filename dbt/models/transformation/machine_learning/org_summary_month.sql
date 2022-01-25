{{ config(
    materialized = "table",
    schema = "machine_learning",
    tags = ["ml"]
) }}

-- For each month they have a paid invoice

with last_invoice_paid as (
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

invoices_paid as (
    select distinct
        lip.organization_id,
        date_trunc('month', d.date) as month,
        lip.first_invoice_paid_at,
        lip.last_invoice_paid_at
    from 
        last_invoice_paid lip
        inner join {{ ref('dim_date') }} d
            on d.date >= lip.first_invoice_paid_at
            and d.date <= lip.last_invoice_paid_at
    order by 1,2
),

legal_entity_metrics as (
    select 
        ip.organization_id,
        ip.month,
        count(*) as total_entities,
        sum(case when le.legal_type = 'company' then 1 else 0 end) as total_company_entities,
        sum(case when le.registration_number is not null then 1 else 0 end) as total_entities_with_registration
    from 
        invoices_paid ip
        left join {{ active_snapshot('legal_entities_snapshot') }} le
            on le.organization_id = ip.organization_id
            and date_trunc('month', le.created_at) <= ip.month
    group by 1,2
    order by 1,2
),

invoice_with_organization as (
    select
        te.organization_id,
        i.paid_at,
        i.contract_id,
        i.root_invoice_id,
        i.amount,
        i.currency_rates,
        i.currency
    from 
        {{ active_snapshot('invoices_snapshot') }} i
        left join {{ active_snapshot('teams_snapshot') }} te 
            on te.team_id = i.team_id
    where 
        i.status = 'paid'
),

invoice_metrics as (
    select
        ip.organization_id,
        ip.month,
        max(i.paid_at) as last_invoice_paid_at,
        count(*) as total_invoices,
        sum(case 
                when i.paid_at >= date_trunc('month', ip.month - interval '3 months') 
                    and i.root_invoice_id is not null
                    then 1 
                else 0 
            end) as invoices_paid_3_months,
        sum(case 
                when i.paid_at >= date_trunc('month', ip.month - interval '6 months') 
                    and i.root_invoice_id is not null
                    then 1 
                else 0
            end) as invoices_paid_6_months,
        sum(case 
                when i.paid_at >= date_trunc('month', ip.month - interval '12 months') 
                    and i.root_invoice_id is not null
                    then 1 
                else 0 
            end) as invoices_paid_12_months,
        sum(case 
                when i.paid_at >= date_trunc('month', ip.month - interval '3 months') 
                    and i.contract_id > 0 
                    and i.root_invoice_id is not null
                    then i.amount / coalesce(i.currency_rates['rates'][i.currency], 1)::numeric(38,8)
                else 0 
            end) as real_invoices_amount_3_months,
        sum(case 
                when i.paid_at >= date_trunc('month', ip.month - interval '6 months') 
                    and i.contract_id > 0 
                    and i.root_invoice_id is not null
                    then i.amount / coalesce(i.currency_rates['rates'][i.currency], 1)::numeric(38,8)
                else 0 
            end) as real_invoices_amount_6_months,
        sum(case 
                when i.paid_at >= date_trunc('month', ip.month - interval '12 months') 
                    and i.contract_id > 0 
                    and i.root_invoice_id is not null
                    then i.amount / coalesce(i.currency_rates['rates'][i.currency], 1)::numeric(38,8)
                else 0 
            end) as real_invoices_amount_12_months,
        sum(case 
                when i.paid_at >= date_trunc('month', ip.month - interval '3 months') 
                    and i.contract_id < 0 
                    and i.root_invoice_id is not null
                    then i.amount / coalesce(i.currency_rates['rates'][i.currency], 1)::numeric(38,8)
                else 0 
            end) as deel_invoices_amount_3_months,
        sum(case 
                when i.paid_at >= date_trunc('month', ip.month - interval '6 months') 
                    and i.contract_id < 0 
                    and i.root_invoice_id is not null
                    then i.amount / coalesce(i.currency_rates['rates'][i.currency], 1)::numeric(38,8)
                else 0 
            end) as deel_invoices_amount_6_months,
        sum(case 
                when i.paid_at >= date_trunc('month', ip.month - interval '12 months') 
                    and i.contract_id < 0 
                    and i.root_invoice_id is not null
                    then i.amount / coalesce(i.currency_rates['rates'][i.currency], 1)::numeric(38,8)
                else 0 
            end) as deel_invoices_amount_12_months
    from 
        invoices_paid ip
        left join invoice_with_organization i
            on i.organization_id = ip.organization_id
            and date_trunc('month', i.paid_at) <= ip.month
    group by 1,2
    order by 1,2
),

contract_with_organization as (
    select
        te.organization_id,
        c.created_at
    from 
        {{ active_snapshot('contract_snapshot') }} c
        left join {{ active_snapshot('teams_snapshot') }} te 
            on te.team_id = c.team_id
),

contract_metrics as (
    select
        ip.organization_id,
        ip.month,
        max(c.created_at) as last_contract_created_at,
        count(*) as total_contracts,
        sum(case when c.created_at >= date_trunc('month', c.created_at - interval '3 months') then 1 else 0 end) as contracts_created_3_months,
        sum(case when c.created_at >= date_trunc('month', c.created_at - interval '6 months') then 1 else 0 end) as contracts_created_6_months,
        sum(case when c.created_at >= date_trunc('month', c.created_at - interval '12 months') then 1 else 0 end) as contracts_created_12_months
    from 
        invoices_paid ip
        left join contract_with_organization c
            on c.organization_id = ip.organization_id
            and date_trunc('month', c.created_at) <= ip.month
    group by 1,2
    order by 1,2
),

team_metrics as (
    select
        ip.organization_id,
        ip.month,
        max(te.created_at) as last_team_created_at,
        count(*) as total_teams,
        array_agg(te.company['country']) as team_countries_array
    from 
        invoices_paid ip
        left join {{ active_snapshot('teams_snapshot') }} te
            on te.organization_id = ip.organization_id
            and date_trunc('month', te.created_at) <= ip.month
    group by 1,2
    order by 1,2
),

profile_with_organization as (
    select
        te.organization_id,
        p.created_at,
        p.kyc,
        u.is_blocked
    from 
        {{ active_snapshot('team_profile_snapshot') }} tp
        left join {{ active_snapshot('teams_snapshot') }} te 
            on tp.team_id = te.team_id
        left join {{ active_snapshot('profile_snapshot') }} p 
            on tp.profile_id = p.profile_id
        left join {{ active_snapshot('user_snapshot') }} u 
            on p.user_id = u.user_id
),

profile_metrics as (
    select
        ip.organization_id,
        ip.month,
        max(p.created_at) as last_profile_created_at,
        count(*) as total_profiles,
        sum(case when p.kyc in ('trusted', 'verified') then 1 else 0 end) as total_kyc_profiles,
        sum(case when p.is_blocked = 'true' then 1 else 0 end) as total_blocked_profiles
    from 
        invoices_paid ip
        left join profile_with_organization p
            on p.organization_id = ip.organization_id
            and date_trunc('month', p.created_at) <= ip.month
    group by 1,2
    order by 1,2
),

accounting_integrations_with_organization as (
    select 
        te.organization_id,
        acci.created_at,
        acci.type
    from 
        {{ active_snapshot('teams_snapshot') }} te
        left join {{ active_snapshot('accounting_vendors_snapshot') }} accv
            on accv.team_id = te.team_id::varchar
        left join {{ active_snapshot('accounting_integrations_snapshot') }} acci
            on acci.accounting_integration_id = accv.accounting_integration_id
            and acci.status != 'failed'
),

accounting_integration_metrics as (
    select
        ip.organization_id,
        ip.month,
        count(distinct acci.type) as total_synced_integrations, 
        count(*) as total_synced_contractors
    from 
        invoices_paid ip
        left join accounting_integrations_with_organization acci
            on acci.organization_id = ip.organization_id
            and date_trunc('month', acci.created_at) <= ip.month
    group by 1,2
    order by 1,2
),

hr_integrations_with_organization as (
    select 
        te.organization_id,
        hri.created_at,
        hri.type
    from 
        {{ active_snapshot('teams_snapshot') }} te
        left join {{ active_snapshot('hr_employee_mappings_snapshot') }} hrem
            on hrem.team_id = te.team_id::varchar
        left join {{ active_snapshot('hr_integrations_snapshot') }} hri
            on hri.hr_integration_id = hrem.hr_integration_id
            and hri.status != 'failed'
),

hr_integration_metrics as (
    select
        ip.organization_id,
        ip.month,
        count(distinct hri.type) as total_synced_integrations, 
        count(*) as total_synced_contractors
    from 
        invoices_paid ip
        left join hr_integrations_with_organization hri
            on hri.organization_id = ip.organization_id
            and date_trunc('month', hri.created_at) <= ip.month
    group by 1,2
    order by 1,2
)

select 
    org.organization_id,
    -- Month metrics
    ip.month,
    datediff('month', lip.first_invoice_paid_at, ip.month) as month_tenure,
    -- Org metrics
    org.created_at as org_deel_created_at,
    case 
        when lip.last_invoice_paid_at < date_trunc('month', current_date() - interval '2 month')
            and date_trunc('month', lip.last_invoice_paid_at) = ip.month
            then 1
        else 0
    end as churned,
    coalesce(org.name, '') as org_name,
    coalesce(org.extracted_domain, '') as org_domain,
    coalesce(org.type, '') as org_type,
    coalesce(sfacc.company_size_segment, '') as org_size_segment,
    coalesce(sfacc.industry, '') as org_industry,
    coalesce(sfacc.billing_country_code, '') as billing_country_code,
    coalesce(sfacc.specialities, '') as org_specialties,
    case when sfacc.account_id is not null then 1 else 0 end as has_sf_data,
    -- Legal Entities
    coalesce(le.total_entities, 0) as total_entities,
    coalesce(le.total_company_entities, 0) as total_company_entities,
    coalesce(le.total_entities_with_registration, 0) as total_entities_with_registration,
    -- Invoices
    datediff('day', i.last_invoice_paid_at, ip.month + interval '1 month') as days_since_last_invoice_paid,
    coalesce(i.total_invoices, 0) as total_invoices,
    coalesce(i.invoices_paid_3_months, 0) as invoice_paid_3_months,
    coalesce(i.invoices_paid_6_months, 0) as invoices_paid_6_months,
    coalesce(i.invoices_paid_12_months, 0) as invoices_paid_12_months,
    coalesce(i.real_invoices_amount_3_months, 0) as real_invoices_amount_3_months,
    coalesce(i.real_invoices_amount_6_months, 0) as real_invoices_amount_6_months,
    coalesce(i.real_invoices_amount_12_months, 0) as real_invoices_amount_12_months,
    coalesce(i.deel_invoices_amount_3_months, 0) as deel_invoices_amount_3_months,
    coalesce(i.deel_invoices_amount_6_months, 0) as deel_invoices_amount_6_months,
    coalesce(i.deel_invoices_amount_12_months, 0) as deel_invoices_amount_12_months,
    -- Contracts
    datediff('day', c.last_contract_created_at, ip.month + interval '1 month') as days_since_last_contract_created,
    coalesce(c.total_contracts, 0) as total_contracts,
    coalesce(c.contracts_created_3_months, 0) as contracts_created_3_months,
    coalesce(c.contracts_created_6_months, 0) as contracts_created_6_months,
    coalesce(c.contracts_created_12_months, 0) as contracts_created_12_months,
    -- Teams
    datediff('day', te.last_team_created_at, ip.month + interval '1 month') as days_since_last_team_created,
    coalesce(te.total_teams, 0) as total_teams,
    te.team_countries_array,
    -- Profiles
    datediff('day', p.last_profile_created_at, ip.month + interval '1 month') as days_since_last_profile_created,
    coalesce(p.total_profiles, 0) as total_profiles,
    coalesce(p.total_kyc_profiles, 0) as total_kyc_profiles,
    coalesce(p.total_blocked_profiles, 0) as total_blocked_profiles,
    -- Accounting integrations
    coalesce(acci.total_synced_integrations, 0) as total_synced_accounting_integrations, 
    coalesce(acci.total_synced_contractors, 0) as total_synced_accounting_contractors, 
    -- HR integrations
    coalesce(hri.total_synced_integrations, 0) as total_synced_hr_integrations, 
    coalesce(hri.total_synced_contractors, 0) as total_synced_hr_contractors
from 
    {{ active_snapshot('organizations_snapshot') }} org
    left join {{ ref('dim_organization') }} dimorg
        on dimorg.organization_id = org.organization_id
    left join {{ ref('active_salesforce_accounts') }} sfacc
        on sfacc.account_id = dimorg.account_id
    left join last_invoice_paid lip
        on lip.organization_id = org.organization_id
    left join invoices_paid ip
        on ip.organization_id = org.organization_id
    left join legal_entity_metrics le
        on le.organization_id = ip.organization_id
        and le.month = ip.month
    left join invoice_metrics i
        on i.organization_id = ip.organization_id
        and i.month = ip.month
    left join contract_metrics c
        on c.organization_id = ip.organization_id
        and c.month = ip.month
    left join team_metrics te
        on te.organization_id = ip.organization_id
        and te.month = ip.month
    left join profile_metrics p
        on p.organization_id = ip.organization_id
        and p.month = ip.month
    left join accounting_integration_metrics acci
        on acci.organization_id = ip.organization_id
        and acci.month = ip.month
    left join hr_integration_metrics hri
        on hri.organization_id = ip.organization_id
        and hri.month = ip.month
where 
    ip.month < date_trunc('month', current_date() - interval '2 month')
