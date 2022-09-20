{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "success",
    tags = ["hourly", "success"]
) }}

--Customers who completed profile set up
with account_steps as (
select
    profile_id as client_profile_id,
    case when current_onboarding_step = 'USER_REGISTERED' then 'user_registered'
         when current_onboarding_step = 'FIRST_TEAM_CREATED' then 'first_team_created'
         when current_onboarding_step = 'USER_VERIFIED' then 'user_verified'
         when current_onboarding_step in ('FIRST_LEGAL_ENTITY_CREATED', 'FIRST_LEGAL_ENTITY_ADDRESS_UPDATED') then 'first_legal_entity_created'
         when current_onboarding_step = 'PROFILE_COMPLETED' then 'profile_completed'
        end as status,
    min(current_onboarding_step_date) as created_at
from --analytics.dbt_product.signup_and_onboarding
     {{ ref('signup_and_onboarding') }}
where profile_type = 'client'
group by 1,2
),

--Customers who requested an eor quote
clients_requested_eor_quote as (
select
    c.creator_id as client_profile_id,
    'requested_eor_quote' as status,
    min(ec.createdat) as created_at
from --raw.deel_public.eorcontracts ec
     {{ source('deel_public', 'eorcontracts') }} ec
join --raw.deel_public.contract c
     {{ source('deel_public', 'contract') }} c
    on ec.contractid = c.id
where c.id is not null
    and ec.createdat is not null
group by 1
),

--Customers who signed SOW if hiring FTEs via EOR
clients_signed_sow as (
select
    fc.client_profile_id,
    'signed_sow' as status,
    min(fc.client_signed_at) as created_at
from --analytics.dbt_postgres_rds.fact_contracts fc
     {{ ref('fact_contracts') }} fc
where fc.client_profile_id is not null
    and fc.contract_type = 'eor'
group by 1
),

--Customers who paid deposit if hiring FTEs via EOR
clients_paid_eor_deposit as (
select
    i.client_profile_id,
    'paid_eor_deposit' as status,
    min(i.paid_at) as created_at
from --analytics.dbt_postgres_rds.fact_invoices i
     {{ ref('fact_invoices') }} i
where i.client_profile_id is not null
    and i.type = 'EOR_DEPOSIT'
    and i.created_at is not null
group by 1
),

--Customers who created contract if hiring ICs
clients_created_ic_contract as (
select
    client_profile_id,
    'created_ic_contract' as status,
    min(created_at) as created_at
from --analytics.dbt_postgres_rds.fact_contracts fc
     {{ ref('fact_contracts') }}
where contract_type not in ('eor', 'employee')
group by 1
),

--Customers who added payment method if hiring ICs
client_added_payment_method as (
select
    profile_id as client_profile_id,
    'added_payment_method' as status,
    min(created_at) as created_at
from --analytics.dbt_postgres_rds.fact_payment_methods pm
     {{ ref('fact_payment_methods') }}
group by 1
),

--Customers who approved contractor invoices if hiring ICs
client_paid_ic_invoice as (
select
    c.client_profile_id,
    'paid_ic_invoice' as status,
    min(c.created_at) as created_at
from --analytics.dbt_postgres_rds.fact_invoices i
     {{ ref('fact_invoices') }} i
inner join --analytics.dbt_postgres_rds.fact_contracts c
           {{ ref('fact_contracts') }} c
    on i.contract_id = c.contract_id
    and c.contract_type not in ('eor', 'employee')
    and c.client_signed_at is not null
    and c.contractor_signed_at is not null
where i.is_paid = true
group by 1
),

--Customers who used mass pay to release payments if hiring ICs
client_used_mass_pay as (
select
    c.client_profile_id,
    'used_mass_pay' as status,
    min(c.created_at) as created_at
from --analytics.dbt_postgres_rds.fact_invoices i
     {{ ref('fact_invoices') }} i
left join --analytics.dbt_postgres_rds.fact_invoices ci
          {{ ref('fact_invoices') }} ci
    on i.invoice_id = ci.parent_invoice_id
inner join --analytics.dbt_postgres_rds.fact_contracts c
           {{ ref('fact_contracts') }} c
    on ci.contract_id = c.contract_id
    and c.contract_type not in ('eor', 'employee')
    and c.client_signed_at is not null
    and c.contractor_signed_at is not null
where i.is_parent_invoice = true
    and i.is_paid = true
group by 1
),

csm_user as (
select
    user_id,
    user_name
from --analytics.dbt_sales.dim_salesforce_user
     {{ ref('dim_salesforce_user') }}
where team ilike '%success%' or department ilike '%success%'
),

final_table as (
select
    d.profile_id,
    d.created_at::date as profile_create_date,
    o.legal_entity_country_code,
    o.cs_customer_tier,
    o.company_size_segment,
    o.billing_country_code,
    o.industry,
    c.deel_region,
    o.company_segment,
    csm.user_name as csm_username,
    case when a.status = 'user_registered' then a.created_at end as time_user_registered,
    case when a.status = 'first_team_created' then a.created_at end as time_team_created,
    case when a.status = 'user_verified' then a.created_at end as time_user_verified,
    case when a.status = 'first_legal_entity_created' then a.created_at end as time_legal_entity_created,
    case when a.status = 'profile_completed' then a.created_at end as time_profile_created,
    --if hiring FTEs via EOR
    req.created_at as time_requested_eor_quote,
    ss.created_at as time_signed_sow_eor,
    case when datediff(minute, req.created_at, ss.created_at) > 0 then datediff(minute, req.created_at, ss.created_at) end as requested_quote_to_sow_diff,
    ped.created_at as time_paid_deposit_eor,
    case when datediff(minute, ss.created_at, ped.created_at) > 0 then datediff(minute, ss.created_at, ped.created_at) end as sow_to_paid_deposit_diff,
    --if hiring ICs
    cic.created_at as time_created_contract_ic,
    pm.created_at as time_added_payment_method_ic,
    case when datediff(minute, cic.created_at, pm.created_at) > 0 then datediff(minute, cic.created_at, pm.created_at) end as contract_to_payment_method_diff,
    pii.created_at as time_paid_invoice_ic,
    case when datediff(minute, pm.created_at, pii.created_at) > 0 then datediff(minute, pm.created_at, pii.created_at) end as payment_method_to_invoice_diff,
    mp.created_at as time_used_mass_pay_ic,
    case when datediff(minute, pii.created_at, mp.created_at) > 0 then datediff(minute, pii.created_at, mp.created_at) end as invoice_to_mass_pay_diff
from --analytics.dbt_postgres_rds.dim_profile d
     {{ ref('dim_profile') }} d
left join account_steps a
    on d.profile_id = a.client_profile_id
left join clients_requested_eor_quote req
    on d.profile_id = req.client_profile_id
left join clients_signed_sow ss
    on d.profile_id = ss.client_profile_id
left join clients_paid_eor_deposit ped
    on d.profile_id = ped.client_profile_id
left join clients_created_ic_contract cic
    on d.profile_id = cic.client_profile_id
left join client_added_payment_method pm
    on d.profile_id = pm.client_profile_id
left join client_paid_ic_invoice pii
    on d.profile_id = pii.client_profile_id
left join client_used_mass_pay mp
    on d.profile_id = mp.client_profile_id
left join --analytics.dbt_postgres_rds.dim_organization o
          {{ ref('dim_organization') }} o
    on d.last_organization_id = o.organization_id
left join csm_user csm
    on csm.user_id = o.csm_id
left join --analytics.dbt.dim_country c
          {{ ref('dim_country') }} c
    on c.alpha_2 = o.legal_entity_country_code
where d.profile_type = 'client'
    and d.created_at >= '2022-04-01'
)

select
    profile_id,
    profile_create_date,
    deel_region,
    legal_entity_country_code,
    billing_country_code,
    industry,
    company_size_segment,
    company_segment,
    cs_customer_tier,
    csm_username,
    time_user_registered,
    time_team_created,
    time_user_verified,
    time_legal_entity_created,
    time_profile_created,
    --if hiring FTEs via EOR
    time_requested_eor_quote,
    time_signed_sow_eor,
    requested_quote_to_sow_diff / 60 as requested_quote_to_sow_diff,
    (percentile_cont(0.90) within group(order by requested_quote_to_sow_diff) over ()) / 60 as requested_quote_to_sow_diff_p90,
    time_paid_deposit_eor,
    sow_to_paid_deposit_diff / 60 as sow_to_paid_deposit_diff,
    (percentile_cont(0.90) within group(order by sow_to_paid_deposit_diff) over ()) / 60 as sow_to_paid_deposit_diff_p90,
    --if hiring ICs
    time_created_contract_ic,
    time_added_payment_method_ic,
    contract_to_payment_method_diff / 60 as contract_to_payment_method_diff,
    (percentile_cont(0.90) within group(order by contract_to_payment_method_diff) over ()) / 60 as contract_to_payment_method_diff_p90,
    time_paid_invoice_ic,
    payment_method_to_invoice_diff / 60 as payment_method_to_invoice_diff,
    (percentile_cont(0.90) within group(order by payment_method_to_invoice_diff) over ()) / 60 as payment_method_to_invoice_diff_p90,
    time_used_mass_pay_ic,
    invoice_to_mass_pay_diff / 60 as invoice_to_mass_pay_diff,
    (percentile_cont(0.90) within group(order by invoice_to_mass_pay_diff) over ()) / 60 as invoice_to_mass_pay_diff_p90
from final_table