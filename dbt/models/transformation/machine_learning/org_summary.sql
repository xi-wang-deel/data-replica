{{ config(
    materialized = "table",
    schema = "machine_learning",
    tags = ["ml"]
) }}

-- Filter to 60 days ago, as we only know churn now from data 60 days ago

with legal_entities as (
    select 
        organization_id, 
        count(*) as total_entities,
        sum(case when legal_type = 'company' then 1 else 0 end) as company_entities,
        sum(case when registration_number is not null then 1 else 0 end) as entities_with_registration
    from {{ ref('public_legal_entities')}}
    where created_at <= current_date() - interval '60 day'
    group by 1
),

-- We use the last day of invoice payment to create a sliding window to account for churned cases
-- The last day of invoice payment is churn day - 60 days, or the day we have data for
-- So we need to use the second last invoice, otherwise this will be 0 for all churned (data leakage)

last_invoice_paid as (
    select
        te.organization_id,
        max(i.paid_at) as last_invoice_paid_at
    from 
        {{ ref('public_invoices') }} i
        left join {{ ref('public_teams') }} te on i.team_id = te.id
    where i.status = 'paid'
    group by 1
),

second_last_invoice_paid as (
    select
        te.organization_id,
        max(i.paid_at) as second_last_invoice_paid_at
    from 
        {{ ref('public_invoices') }} i
        left join {{ ref('public_teams') }} te on i.team_id = te.id
        left join last_invoice_paid lip on te.organization_id = lip.organization_id
    where 
        i.status = 'paid'
        and i.paid_at < lip.last_invoice_paid_at
    group by 1
),

invoice_metrics as (
    select
        te.organization_id,
        max(i.paid_at) as last_invoice_paid_at,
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
                    then i.amount / coalesce(i.rates['rates'][i.currency], 1)::numeric(38,8)
                else 0 
            end) as real_invoices_amount_3_months,
        sum(case 
                when i.paid_at >= date_trunc('month', lip.last_invoice_paid_at - interval '6 months') 
                    and i.contract_id > 0 
                    and i.root_invoice_id is not null
                    then i.amount / coalesce(i.rates['rates'][i.currency], 1)::numeric(38,8)
                else 0 
            end) as real_invoices_amount_6_months,
        sum(case 
                when i.paid_at >= date_trunc('month', lip.last_invoice_paid_at - interval '12 months') 
                    and i.contract_id > 0 
                    and i.root_invoice_id is not null
                    then i.amount / coalesce(i.rates['rates'][i.currency], 1)::numeric(38,8)
                else 0 
            end) as real_invoices_amount_12_months,
        sum(case 
                when i.paid_at >= date_trunc('month', lip.last_invoice_paid_at - interval '3 months') 
                    and i.contract_id < 0 
                    and i.root_invoice_id is not null
                    then i.amount / coalesce(i.rates['rates'][i.currency], 1)::numeric(38,8)
                else 0 
            end) as deel_invoices_amount_3_months,
        sum(case 
                when i.paid_at >= date_trunc('month', lip.last_invoice_paid_at - interval '6 months') 
                    and i.contract_id < 0 
                    and i.root_invoice_id is not null
                    then i.amount / coalesce(i.rates['rates'][i.currency], 1)::numeric(38,8)
                else 0 
            end) as deel_invoices_amount_6_months,
        sum(case 
                when i.paid_at >= date_trunc('month', lip.last_invoice_paid_at - interval '12 months') 
                    and i.contract_id < 0 
                    and i.root_invoice_id is not null
                    then i.amount / coalesce(i.rates['rates'][i.currency], 1)::numeric(38,8)
                else 0 
            end) as deel_invoices_amount_12_months
    from 
        {{ ref('public_invoices') }} i
        left join {{ ref('public_teams') }} te on i.team_id = te.id
        left join last_invoice_paid lip on te.organization_id = lip.organization_id
    where 
        i.status = 'paid'
        and i.paid_at <= current_date() - interval '60 day'
    group by 1
),

last_contract_created as (
    select
        te.organization_id,
        max(c.created_at) as last_contract_created_at,
        sum(case when c.created_at >= date_trunc('month', lip.last_invoice_paid_at - interval '3 months') then 1 else 0 end) as contracts_created_3_months,
        sum(case when c.created_at >= date_trunc('month', lip.last_invoice_paid_at - interval '6 months') then 1 else 0 end) as contracts_created_6_months,
        sum(case when c.created_at >= date_trunc('month', lip.last_invoice_paid_at - interval '12 months') then 1 else 0 end) as contracts_created_12_months
    from 
        {{ ref('public_contracts') }} c
        left join {{ ref('public_teams') }} te on c.team_id = te.id
        left join last_invoice_paid lip on te.organization_id = lip.organization_id
    where c.created_at <= current_date() - interval '60 day'
    group by 1
),

last_team_created as (
    select
        organization_id,
        max(created_at) as last_team_created_at
    from {{ ref('public_teams') }}
    where created_at <= current_date() - interval '60 day'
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
        {{ ref('public_team_profiles') }} tp
        left join {{ ref('public_teams') }} te on tp.team_id = te.id
        left join {{ ref('public_profiles') }} p on tp.profile_id = p.id
        left join {{ ref('public_users') }} u on p.email = u.email
    where p.created_at <= current_date() - interval '60 day'
    group by 1
),

accounting_integrations_synced as (
    select 
        te.organization_id,
        count(distinct acci.type) as total_synced_integrations, 
        count(*) as total_synced_contractors
    from 
        {{ ref('public_teams') }} te
        left join {{ ref('accounting_vendors') }} accv
            on accv.team_id = te.id::varchar
        left join {{ ref('accounting_integrations') }} acci
            on acci.id = accv.accounting_integration_id
            and acci.status <> 'failed'
    where acci.created_at <= current_date() - interval '60 day'
    group by 1
),

hr_integrations_synced as (
    select 
        te.organization_id,
        count(distinct hri.type) as total_synced_integrations, 
        count(*) as total_synced_contractors
    from 
        {{ ref('public_teams') }} te
        left join {{ ref('hr_employee_mappings') }} hrem
            on hrem.team_id = te.id::varchar
        left join {{ ref('hr_integrations') }} hri
            on hri.id = hrem.hr_integration_id
            and hri.status <> 'failed'
    where hri.created_at <= current_date() - interval '60 day'
    group by 1
)

select 
    org.id as org_id,
    org.name as org_name,
    org.domain as org_domain,
    org.type as org_type,
    org.created_at as org_deel_created_at,
    sfacc.company_size_segment,
    sfacc.industry,
    sfacc.billing_country_code,
    sfacc.specialities,
    case when sfacc.deel_organization_id is not null then 1 else 0 end as has_sf_data,
    le.total_entities,
    le.company_entities,
    le.entities_with_registration,
    case 
        when lip.last_invoice_paid_at < current_date() - interval '60 day' then datediff('day', slip.second_last_invoice_paid_at, lip.last_invoice_paid_at)
        else datediff('day', invm.last_invoice_paid_at, current_date() - interval '60 day')
    end as days_since_last_invoice_paid,
    invm.invoices_paid_3_months,
    invm.invoices_paid_6_months,
    invm.invoices_paid_12_months,
    invm.real_invoices_amount_3_months,
    invm.real_invoices_amount_6_months,
    invm.real_invoices_amount_12_months,
    invm.deel_invoices_amount_3_months,
    invm.deel_invoices_amount_6_months,
    invm.deel_invoices_amount_12_months,
    datediff('day',lcc.last_contract_created_at, least(lip.last_invoice_paid_at, current_date() - interval '60 day')) as days_since_last_contract_created,
    lcc.contracts_created_3_months,
    lcc.contracts_created_6_months,
    lcc.contracts_created_12_months,
    datediff('day',ltc.last_team_created_at, least(lip.last_invoice_paid_at, current_date() - interval '60 day')) as days_since_last_team_created,
    datediff('day',lpc.last_profile_created_at, least(lip.last_invoice_paid_at, current_date() - interval '60 day')) as days_since_last_profile_created,
    lpc.total_profiles,
    lpc.total_kyc_profiles,
    lpc.total_blocked_profiles,
    ais.total_synced_integrations as total_synced_accounting_integrations, 
    ais.total_synced_contractors as total_synced_accounting_contractors, 
    his.total_synced_integrations as total_synced_hr_integrations, 
    his.total_synced_contractors as total_synced_hr_contractors,
    case 
        when lip.last_invoice_paid_at >= current_date() - interval '60 day' then 0
        else 1
    end as churned
from 
    {{ ref('public_organizations') }} org
    left join"ANALYTICS"."REV_OPS"."SFDC_ORG_MAP" sfaccmap
        on sfaccmap.org_id = org.id
    left join {{ ref('stg_salesforce_accounts') }} sfacc 
        on sfacc.account_id = sfaccmap.sfdc_id
        -- on sfacc.deel_organization_id = org.id
    left join legal_entities le 
        on le.organization_id = org.id
    left join last_invoice_paid lip
        on lip.organization_id = org.id
    left join second_last_invoice_paid slip
        on slip.organization_id = org.id
    left join invoice_metrics invm
        on invm.organization_id = org.id
    left join last_contract_created lcc
        on lcc.organization_id = org.id
    left join last_team_created ltc
        on ltc.organization_id = org.id
    left join last_profile_created lpc
        on lpc.organization_id = org.id
    left join accounting_integrations_synced ais
        on ais.organization_id = org.id
    left join hr_integrations_synced his
        on his.organization_id = org.id
